<div align="center">

# Stellaris v4.6.2 引擎闪退修复与崩溃黑匣子 (`stellaris-crash-diag`)

**简体中文** | [English](README.md)

[![Version](https://img.shields.io/badge/version-v1.2.0-blue.svg)](#)
[![Target](https://img.shields.io/badge/Stellaris-v4.6.2%20(9281)-brightgreen.svg)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> **一句话说明**：大幅降低游戏过程中因《群星》原版引擎底层 Bug 导致的游戏进程莫名崩溃与静默闪退——**纯原版同样会触发**（无论是否开启 TMT / SPA 等多线程加速插件），哪怕玩家在家里种田看海，全银河任意两家 AI 交火或后台 AI 线程与界面刷新撞车都可能触发原版闪退。不改任何游戏文件，不影响铁人成就与联机校验和。

> **Steam 创意工坊**：[3855588338](https://steamcommunity.com/sharedfiles/filedetails/?id=3855588338)

![cover](assets/cover.jpg)

专用于 **Stellaris Corona Borealis v4.6.2 (`9281`)**（Windows x64，`TimeDateStamp=0x6B12A621`, `SizeOfImage=0x03A68000`）的原生 C++ 代理 DLL（`wininet.dll`）：  
集成 **两项原版 C++ 引擎闪退根源热修复** + **三档常驻小块内存 UAF / Double-Free 护盾** + **零堆分配崩溃黑匣子**。  
**不修改任何游戏原版文件 · 不改变校验和与成就 · 随版本变更自动安全降级 · 随时零残留卸载。**

</div>

---

## 目录

- [核心四大模块与底层逆向原理](#核心四大模块与底层逆向原理)
- [快速安装、验证与卸载](#快速安装验证与卸载)
- [配置文件说明 (`crash_diag.ini`)](#配置文件说明-crash_diagini)
- [与其他原生代理 DLL 共存](#与其他原生代理-dll-共存)
- [版本变更与安全透明降级](#版本变更与安全透明降级)
- [从源码编译](#从源码编译)
- [开源协议](#开源协议)

---

## 核心四大模块与底层逆向原理

### 1. 原版多线程并发 Double-Free 热修复（`[RACEFIX]`）

针对中后期高频出现的随机堆损坏闪退（典型崩溃特征为堆分配器空闲链表损坏，如在 `mimalloc` / `version.dll` 释放 24B–32B 小块时崩溃）：

- **底层逆向根因**：
  - `CModifierNode::GetModifierDesc`（RVA `0x344DF0`）调用递归遍历函数 `0x34FE30`，并在 `0x3504CE` 通过虚表 `vtable[+0x20]` 调用 `IModifierSource::GetName()`。
  - 全程序共存在 **17 个 `IModifierSource` 子类虚表**，其中至少 **6 个**（`0x55AEE0`→`0x554E80`、`0x714720`、`0x83DFC0`、`0x9AD300`、`0x9AC710`、`0x9AC830`）在看似只读的 `GetName()` 查询内部，无锁调用 `0x173570`（`CString::operator=(CString&&)`）覆写共享成员 `mutable CString m_CachedName`，并返回指向其堆缓冲区的非拥有 `CStringView` 裸指针。
  - 当 **UI 主线程**（如 `GFX_fleet_action_button_jump_selected`）与 **AI 工作线程**（如 `jump_drive_allowed`）并发遍历同一个共享修正来源时，双线程同时读到并释放 `m_CachedName` 中的同一块 32B 堆指针，引发**并发 Double-Free** 与 `CStringView` **UAF-Read**。
- **Hook 原理与零死锁证明**：
  - 通过 MinHook 挂钩 `CModifierNode::GetModifierDesc`（RVA `0x344DF0`，期望原前 5 字节 `48 89 5C 24 08`），在入口加装全局**递归 `CRITICAL_SECTION`（自旋计数 `4000`）**，单点覆盖全部 17 个子类并保护整个字符串拼接生命周期。
  - 不采用按 `CModifierNode*` 分片锁的原因：不同节点（如两支舰队）可能引用同一共享国家/星区 `IModifierSource*`，分片锁会漏锁且在递归时引入 AB-BA 风险。
  - 深度 6 全调用图审计确认：`0x344DF0` 内部 **0 游戏业务锁、0 调度器等待**，仅最内层存在叶子级 `CString` 分配器短自旋锁（`0x1CEFBC0`）与 MSVC 静态局部初始化锁（`0x21ED268`），严格满足单向锁序 `g_modDescLock -> leaf locks`；递归 `CRITICAL_SECTION` 亦免疫同线程重入。
  - 退出或崩溃摘要输出 `[RACEFIX] SUMMARY ... concurrent_races_serialized=...`，精确统计拦截到的真实并发撞车次数。

### 2. 原版吸血空母舰只读哨兵闪退热修复（`[LIFESTEALFIX]`）

针对大规模舰队交战（尤其含航母舰载机、长飞行弹道、护甲/船体吸取效果）时偶发的访问违例（`EXCEPTION_ACCESS_VIOLATION`）闪退：

- **底层逆向根因**：
  - 当附带吸血（船体/护甲回复）效果的攻击结算命中时，若发射母舰在弹道/舰载机飞行期间已被击毁，传入 `ApplyLifesteal`（RVA `0xBB5800`）的 `attackerShip` 参数会变为 `nullptr` 或指向全局只读空舰哨兵对象 `g_NullShip`（全局指针槽位于 `stellaris.exe+0x33587A8`）。
  - 原版 `ApplyLifesteal` 未检查该空舰哨兵，直接对只读哨兵对象执行回血与状态写操作，瞬间触发访问违例崩溃。
- **Hook 原理**：
  - 通过 MinHook 挂钩 `ApplyLifesteal`（RVA `0xBB5800`，期望原前 5 字节 `48 89 5C 24 10`，签名 `void(__fastcall*)(const void* damageStruct, void* attackerShip, int64_t leechScale)`）。
  - 每次调用动态解引用 `exeBase + 0x33587A8` 获取当前 `g_NullShip`（完全免疫 DLL 初始化与游戏静态构造顺序差异）；一旦发现 `!attackerShip || (nullShip && attackerShip == nullShip)`，原子累加计数并立即安全返回，否则透明放行原函数。
  - 退出或崩溃摘要输出 `[LIFESTEALFIX] SUMMARY ... blocked_null_ship=...`。

### 3. 三档常驻小块内存 UAF / Double-Free 护盾（`[SENTINEL]`）

用于拦截常规 UAF / Double-Free 破坏或协助定位新的未知原版内存 Bug：

- `SENTINEL_MODE=0`：**关闭**（仅运行黑匣子 + 上述两个原版热修复，零堆 Hook 开销）。
- `SENTINEL_MODE=1`（**默认推荐：轻量常驻护盾**）：正常 `free()` 跳过耗时的 `RtlCaptureStackBackTrace`，仅通过单条指令 `_ReturnAddress()` 记录调用点与线程 ID（单次开销约 ~40 ns），照常执行 64 分片 O(1) Double-Free 拦截吞噬、`0x5A` 毒化、淘汰完整性校验与 `_realloc_base` 协同检查；**仅在真正捕获异常告警时**抓取完整 10 帧调用栈并落盘。
- `SENTINEL_MODE=2`（**深度取证模式**）：每次 `free()` 均捕获 10 帧完整原始释放栈，用于深度追踪尚未修复的未知 UAF 释放源头。
- 向下兼容旧键 `ENABLE_HEAP_SENTINEL`（若未配置 `SENTINEL_MODE`，自动映射 `1 → 2`、`0 → 0`）。

### 4. 零堆分配高优先级 VEH 崩溃黑匣子（`[BLACKBOX]`）

当遭遇任何未预料的致命崩溃（`0xC0000005` / `0xC0000374` / `0xC0000409` / `0xC000001D` / `0xC0000094` / `0xC00000FD`）时：

- 初始化阶段即预分配 **128 KB 报告缓冲区**与 **8 KB 日志尾缓冲区**，崩溃瞬间全程 **0 `malloc` / 0 `new` / 0 `snprintf`**，即使堆已彻底损坏也能可靠写出完整报告。
- 原子防重入守卫（防止 `pdx_crashreport.cpp` 二次崩溃覆盖第一现场）。
- 自动记录：`RtlVirtualUnwind` 48 帧调用栈、全寄存器值与 8 字节预览、16 寄存器指向地址的 64 字节 SEH 安全内存预览（自动高亮 `0x5A` 毒化模式）、隔离池无锁反查、以及自动抓取 Stellaris `error.log` 与 `game.log` 尾部最新内容。
- 报告落盘后返回 `EXCEPTION_CONTINUE_SEARCH`，完整保留 Windows WER `.dmp` 与游戏自带崩溃处理流程。

---

## 快速安装、验证与卸载

### 方式一：一键脚本安装（推荐）

1. 从 [GitHub Releases](https://github.com/myfsstar/stellaris-crash-diag/releases) 或 Steam 创意工坊页面下载并解压 `Stellaris-Crash-Fix-Blackbox-v1.2.0-win64.zip`。
2. 确保《群星 (Stellaris)》已完全退出。
3. 双击运行压缩包内的 `install.bat`：
   - 自动解析 Steam 注册表与 `libraryfolders.vdf` 定位 `Stellaris` 安装目录（找不到时支持直接拖入文件夹）；
   - 自动检测游戏进程是否仍在运行；
   - 若目录已有旧版 `crash_diag.ini`，默认保留原配置仅更新 `wininet.dll`。

### 方式二：手动安装

将 `wininet.dll` 与 `crash_diag.ini` 复制到 Stellaris 游戏根目录（与 `stellaris.exe` 同级，例如 `...\steamapps\common\Stellaris\`）。

### 验证安装生效

启动游戏进入主菜单后，打开游戏根目录新生成的 `crash_diag.log`，确认包含以下两行即表示两个原版闪退补丁均已激活：

```text
[RACEFIX] ACTIVE | target=CModifierNode::GetModifierDesc (stellaris.exe+0x344DF0 @ ...)
[LIFESTEALFIX] ACTIVE | target=ApplyLifesteal (stellaris.exe+0xBB5800 @ ...)
```

### 一键卸载（零残留）

退出游戏后双击运行 `uninstall.bat`，或手动删除游戏根目录下的以下 3 个文件（绝不触碰任何游戏原文件）：
- `wininet.dll`
- `crash_diag.ini`
- `crash_diag.log`

---

## 配置文件说明 (`crash_diag.ini`)

| 节 | 配置项 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `[General]` | `LOG_FILE` | `crash_diag.log` | 日志文件名（相对路径写入游戏根目录，也支持绝对路径） |
| `[General]` | `GAME_LOGS_DIR` | *(留空)* | Stellaris 用户日志目录；**留空自动探测** `<Documents>\Paradox Interactive\Stellaris\logs` |
| `[Blackbox]` | `ENABLE_BLACKBOX` | `1` | `1` 启用零堆分配 VEH 崩溃黑匣子，`0` 关闭 |
| `[Blackbox]` | `TAIL_LOG_BYTES` | `1500` | 崩溃瞬间抓取 `error.log` / `game.log` 尾部字节数（最大 `4096`） |
| `[RaceFix]` | `ENABLE_VANILLA_RACE_FIX` | `1` | `1` 启用 `CModifierNode::GetModifierDesc` 并发竞态热修复，`0` 关闭 |
| `[LifestealFix]` | `ENABLE_VANILLA_LIFESTEAL_FIX` | `1` | `1` 启用 `ApplyLifesteal` 空母舰只读哨兵热修复，`0` 关闭 |
| `[HeapSentinel]` | `SENTINEL_MODE` | `1` | `0`=关闭，`1`=轻量常驻护盾（推荐），`2`=深度取证（每次 free 抓 10 帧栈） |
| `[HeapSentinel]` | `MIN_SIZE` / `MAX_SIZE` | `16` / `64` | 隔离哨兵监控的小块堆大小区间（字节） |
| `[HeapSentinel]` | `QUARANTINE_SLOTS` | `32768` | 64 分片隔离池总槽位数（范围 `1024..262144`） |
| `[HeapSentinel]` | `POISON_BYTE` | `0x5A` | 释放后毒化填充字节 |
| `[HeapSentinel]` | `MAX_ALERTS` | `64` | 单局最大详细告警条数（防日志膨胀） |
| `[HeapSentinel]` | `MAX_LEAKED_CORRUPT` | `1024` | 发现 UAF 篡改块时允许隔离泄漏的上限（防二次踩坏分配器链表） |

---

## 与其他原生代理 DLL 共存

本工具占用 `wininet.dll` 代理槽位（由 `PDXSDK.dll` 静态导入），通过纯 x64 汇编 2 指令快速转发真实 `System32\wininet.dll`，并与社区常见原生加速/UI 插件**零冲突共存**：

| 代理 DLL | 常见插件 | 兼容性 |
| :--- | :--- | :--- |
| **`wininet.dll`** | **本工具 (`stellaris-crash-diag` v1.2.0)** | — |
| `version.dll` | TMT v1.1.0（`mimalloc` + 多线程优化） | **完全兼容**：与 TMT 全部 128 处 Hook 地址 0 重叠，延迟初始化严格避开 Loader Lock |
| `winmm.dll` | `stellaris-fleet-sort` v1.0.1（DX11 / Outliner Hook） | **完全兼容**：不同代理 DLL 槽位，零地址重叠 |

---

## 版本变更与安全透明降级

- **严格 PE 指纹校验**：每次启动时校验主程序 `TimeDateStamp == 0x6B12A621` 且 `SizeOfImage == 0x03A68000`（仅匹配 Stellaris v4.6.2 `9281`）。
- **未来版本更新零风险**：当官方推送新补丁（如 v4.6.3 / v4.7.x）导致二进制指纹变化时，`[RACEFIX]`、`[LIFESTEALFIX]` 与 `[SENTINEL]` 会**自动打印 `SKIPPED: binary mismatch` 并安全跳过所有代码 Hook**，仅保留 `wininet.dll` 透明转发与黑匣子，**绝不会因为偏移变化引发闪退或无法启动**。
- **非游戏进程完全静默**：若 `wininet.dll` 被非 `stellaris.exe` 进程加载，直接进入零日志静默透传模式。

---

## 从源码编译

### 环境要求
- Windows 10 / 11 (x64)
- Visual Studio 2022 或更高版本（含 **使用 C++ 的桌面开发** / MSVC x64 工具链与 `ml64.exe`），或 Visual Studio Build Tools

### 编译与自测

```bat
git clone https://github.com/myfsstar/stellaris-crash-diag.git
cd stellaris-crash-diag
build.bat
build\test_proxy.exe
```

`build.bat` 会自动适配两种环境：
1. 若已在 **x64 Native Tools Command Prompt** 或 GitHub Actions（`ilammy/msvc-dev-cmd`）中，`cl.exe` 与 `ml64.exe` 已在 `PATH`，直接开始编译；
2. 否则自动通过 `vswhere.exe` 探测本机已安装的 Visual Studio 并初始化 `vcvars64.bat`（亦可通过环境变量 `VCVARS` 手动指定）。

编译产物位于 `build\wininet.dll` 与 `build\test_proxy.exe`。`test_proxy.exe` 会静态链接 `wininet.lib`，自动验证冷路径加载、热路径 2 指令直跳转发以及非 `stellaris.exe` 进程的零日志静默透传。

---

## 开源协议

- 本项目主体代码基于 [MIT License](LICENSE) 开源。
- 内嵌第三方库 [MinHook](third_party/minhook/LICENSE) 基于 BSD 2-Clause License 分发，详见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。
