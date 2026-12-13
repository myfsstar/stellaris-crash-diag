<div align="center">

# Stellaris v4.6.2 Crash Fix & Blackbox (`stellaris-crash-diag`)

[简体中文](README_ZH.md) | **English**

[![Version](https://img.shields.io/badge/version-v1.2.0-blue.svg)](#)
[![Target](https://img.shields.io/badge/Stellaris-v4.6.2%20(9281)-brightgreen.svg)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> **TL;DR**: Significantly reduces unexpected crashes and silent CTDs caused by vanilla Stellaris v4.6.2 (9281) engine bugs — affecting **pure vanilla** players as well as TMT/SPA users, even while peacefully idling when AI empires fight elsewhere in the galaxy or background AI threads collide with UI queries. Zero game-file modifications; preserves achievements and checksum.

> **Steam Workshop**: [3855588338](https://steamcommunity.com/sharedfiles/filedetails/?id=3855588338)

![cover](assets/cover.jpg)

A native C++ `wininet.dll` proxy plugin for **Stellaris Corona Borealis v4.6.2 (`9281`)** (Windows x64, `TimeDateStamp=0x6B12A621`, `SizeOfImage=0x03A68000`):  
Combines **two root-cause hotfixes for vanilla C++ engine crashes**, a **3-tier small-block UAF / Double-Free Heap Sentinel**, and a **zero-heap-allocation VEH Crash Blackbox**.  
**Zero game file modifications · Preserves checksum & achievements · Automatic transparent fallback on game updates · Clean zero-residue uninstall.**

</div>

---

## Table of Contents

- [Core Modules & Reverse-Engineering Details](#core-modules--reverse-engineering-details)
- [Installation, Verification & Uninstallation](#installation-verification--uninstallation)
- [Configuration (`crash_diag.ini`)](#configuration-crash_diagini)
- [Coexistence with Other Native Proxy DLLs](#coexistence-with-other-native-proxy-dlls)
- [Game Updates & Transparent Fallback](#game-updates--transparent-fallback)
- [Building from Source](#building-from-source)
- [License](#license)

---

## Core Modules & Reverse-Engineering Details

### 1. Vanilla Multithreaded Double-Free Hotfix (`[RACEFIX]`)

Fixes intermittent late-game heap-corruption CTDs (characteristically crashing inside the allocator free-list such as `mimalloc` / `version.dll` when freeing 24B–32B blocks):

- **Root Cause**:
  - `CModifierNode::GetModifierDesc` (RVA `0x344DF0`) calls recursive traversal `0x34FE30`, which invokes `IModifierSource::GetName()` via `vtable[+0x20]` at `0x3504CE`.
  - Across all **17 `IModifierSource` subclasses**, at least **6** (`0x55AEE0`→`0x554E80`, `0x714720`, `0x83DFC0`, `0x9AD300`, `0x9AC710`, `0x9AC830`) perform an **unlocked** `CString::operator=(CString&&)` (`0x173570`) inside the supposedly read-only `GetName()` query, mutating a shared `mutable CString m_CachedName` and returning a non-owning `CStringView` raw pointer.
  - When the **UI main thread** (e.g. `GFX_fleet_action_button_jump_selected`) and an **AI worker thread** (e.g. `jump_drive_allowed`) traverse the same modifier source concurrently, both threads read and `operator delete` the exact same 32B heap pointer—triggering a **concurrent Double-Free** and `CStringView` **UAF-Read**.
- **Hook Implementation & Deadlock-Freedom Proof**:
  - Hooks `CModifierNode::GetModifierDesc` (RVA `0x344DF0`, expected 5-byte prologue `48 89 5C 24 08`) via MinHook and guards entry with a global **recursive `CRITICAL_SECTION` (spin count `4000`)**, covering all 17 subclasses and the full `CStringView` lifetime in one place.
  - Why not shard locks per `CModifierNode*`: distinct nodes (e.g., two fleets) can reference the same shared empire/sector `IModifierSource*`, so per-node locking still races and risks AB-BA cycles during recursion.
  - A depth-6 callgraph audit confirms **zero game-logic locks and zero scheduler waits** inside `0x344DF0`—only short leaf allocator spinlocks (`0x1CEFBC0`) and MSVC static-init locks (`0x21ED268`), enforcing strict lock ordering `g_modDescLock -> leaf locks`. A recursive `CRITICAL_SECTION` is immune to same-thread re-entrancy.
  - Shutdown/crash summaries print `[RACEFIX] SUMMARY ... concurrent_races_serialized=...` showing how many real races were intercepted.

### 2. Vanilla `ApplyLifesteal` Null/Read-Only Sentinel Crash Hotfix (`[LIFESTEALFIX]`)

Fixes `EXCEPTION_ACCESS_VIOLATION` CTDs during large fleet engagements involving hull/armor lifesteal, strike craft, or in-flight projectiles:

- **Root Cause**:
  - When a lifesteal-enabled hit resolves after its originating attacker ship has already been destroyed, `ApplyLifesteal` (RVA `0xBB5800`) receives `attackerShip` as either `nullptr` or the global read-only sentinel object `g_NullShip` (stored in pointer slot `stellaris.exe+0x33587A8`).
  - Vanilla `ApplyLifesteal` does not check for `g_NullShip` and attempts to heal/mutate the read-only sentinel object, causing an immediate access violation.
- **Hook Implementation**:
  - Hooks `ApplyLifesteal` (RVA `0xBB5800`, expected 5-byte prologue `48 89 5C 24 10`, signature `void(__fastcall*)(const void* damageStruct, void* attackerShip, int64_t leechScale)`).
  - Dynamically dereferences `exeBase + 0x33587A8` on every call (immune to DLL/static initialization ordering). If `!attackerShip || (nullShip && attackerShip == nullShip)`, atomically increments the counter and returns safely; otherwise forwards transparently to the original function.
  - Shutdown/crash summaries print `[LIFESTEALFIX] SUMMARY ... blocked_null_ship=...`.

### 3. 3-Tier Small-Block Heap Sentinel (`[SENTINEL]`)

Protects against general small-block UAF / Double-Free corruption and helps diagnose unknown engine memory bugs:

- `SENTINEL_MODE=0`: **Disabled** (Blackbox + vanilla hotfixes only; zero heap hook overhead).
- `SENTINEL_MODE=1` (**Default — Lightweight Always-On Shield**): Skips costly `RtlCaptureStackBackTrace` on normal `free()` calls and records only `_ReturnAddress()` + thread ID (~40 ns overhead per free), while keeping 64-sharded O(1) Double-Free interception, `0x5A` poisoning, eviction integrity checks, and `_realloc_base` coordination active. Full 10-frame stack traces are captured **only when an alert triggers**.
- `SENTINEL_MODE=2` (**Deep Forensics Mode**): Captures a full 10-frame stack trace on every monitored `free()` to pinpoint the original release site of unknown UAF bugs.
- Backwards compatible with legacy `ENABLE_HEAP_SENTINEL` (`1 → mode 2`, `0 → mode 0` when `SENTINEL_MODE` is absent).

### 4. Zero-Heap-Allocation VEH Crash Blackbox (`[BLACKBOX]`)

On any fatal exception (`0xC0000005`, `0xC0000374`, `0xC0000409`, `0xC000001D`, `0xC0000094`, `0xC00000FD`):

- Uses pre-allocated **128 KB report** and **8 KB log-tail** buffers—**zero `malloc` / `new` / `snprintf`** during crash handling, remaining reliable even when the heap is completely corrupted.
- Atomic re-entrancy guard prevents secondary exceptions (e.g., inside `pdx_crashreport.cpp`) from overwriting the primary crash site.
- Captures up to 48 `RtlVirtualUnwind` stack frames, full CPU registers with 8-byte previews, 64-byte SEH-guarded memory dumps around all 16 registers (highlighting `0x5A` poison patterns), lock-free quarantine lookup, and the tail of Stellaris `error.log` & `game.log`.
- Returns `EXCEPTION_CONTINUE_SEARCH` so Windows WER `.dmp` generation and Paradox crash handling still work normally.

---

## Installation, Verification & Uninstallation

### Option 1: One-Click Script (Recommended)

1. Download and extract `Stellaris-Crash-Fix-Blackbox-v1.2.0-win64.zip` from [GitHub Releases](https://github.com/myfsstar/stellaris-crash-diag/releases) or the Steam Workshop package.
2. Make sure Stellaris is completely closed.
3. Double-click `install.bat`:
   - Automatically detects your Stellaris directory via Steam registry keys and `libraryfolders.vdf` (with manual drag-and-drop fallback);
   - Checks whether `stellaris.exe` is still running;
   - Preserves any existing `crash_diag.ini` by default while updating `wininet.dll`.

### Option 2: Manual Installation

Copy `wininet.dll` and `crash_diag.ini` into your Stellaris root installation directory (next to `stellaris.exe`, e.g. `...\steamapps\common\Stellaris\`).

### Verifying Activation

Launch Stellaris to the main menu, then open `<Stellaris>\crash_diag.log` and confirm both hotfixes are active:

```text
[RACEFIX] ACTIVE | target=CModifierNode::GetModifierDesc (stellaris.exe+0x344DF0 @ ...)
[LIFESTEALFIX] ACTIVE | target=ApplyLifesteal (stellaris.exe+0xBB5800 @ ...)
```

### Clean Uninstallation

Close Stellaris and double-click `uninstall.bat`, or manually delete only these 3 files from the Stellaris game directory:
- `wininet.dll`
- `crash_diag.ini`
- `crash_diag.log`

---

## Configuration (`crash_diag.ini`)

| Section | Key | Default | Description |
| :--- | :--- | :--- | :--- |
| `[General]` | `LOG_FILE` | `crash_diag.log` | Output log filename (relative to DLL dir or absolute path) |
| `[General]` | `GAME_LOGS_DIR` | *(empty)* | Stellaris user logs directory; **leave empty to auto-detect** `<Documents>\Paradox Interactive\Stellaris\logs` |
| `[Blackbox]` | `ENABLE_BLACKBOX` | `1` | `1` = enable zero-heap VEH crash blackbox, `0` = disable |
| `[Blackbox]` | `TAIL_LOG_BYTES` | `1500` | Bytes to capture from the end of `error.log` / `game.log` on crash (max `4096`) |
| `[RaceFix]` | `ENABLE_VANILLA_RACE_FIX` | `1` | `1` = enable `CModifierNode::GetModifierDesc` race hotfix, `0` = disable |
| `[LifestealFix]` | `ENABLE_VANILLA_LIFESTEAL_FIX` | `1` | `1` = enable `ApplyLifesteal` null-ship sentinel hotfix, `0` = disable |
| `[HeapSentinel]` | `SENTINEL_MODE` | `1` | `0` = off, `1` = lightweight shield (recommended), `2` = deep forensics |
| `[HeapSentinel]` | `MIN_SIZE` / `MAX_SIZE` | `16` / `64` | Monitored small-block size range in bytes |
| `[HeapSentinel]` | `QUARANTINE_SLOTS` | `32768` | Total quarantine slots across 64 shards (`1024..262144`) |
| `[HeapSentinel]` | `POISON_BYTE` | `0x5A` | Poison fill byte written on free |
| `[HeapSentinel]` | `MAX_ALERTS` | `64` | Maximum detailed alerts logged per session |
| `[HeapSentinel]` | `MAX_LEAKED_CORRUPT` | `1024` | Max corrupted blocks intentionally quarantined to prevent allocator list corruption |

---

## Coexistence with Other Native Proxy DLLs

This plugin hooks into the `wininet.dll` proxy slot (statically imported by `PDXSDK.dll`) using a 2-instruction x64 assembly fast-path forwarder to `System32\wininet.dll`, coexisting cleanly with other popular native plugins:

| Proxy DLL | Plugin | Compatibility |
| :--- | :--- | :--- |
| **`wininet.dll`** | **This project (`stellaris-crash-diag` v1.2.0)** | — |
| `version.dll` | TMT v1.1.0 (`mimalloc` + multithreading) | **Fully compatible**: 0 overlapping hook addresses across all 128 TMT hooks; post-loader-lock lazy init |
| `winmm.dll` | `stellaris-fleet-sort` v1.0.1 (DX11 / Outliner Hook) | **Fully compatible**: distinct proxy DLL slot, zero overlap |

---

## Game Updates & Transparent Fallback

- **Strict PE Fingerprint Check**: Every hook verifies `TimeDateStamp == 0x6B12A621` and `SizeOfImage == 0x03A68000` (exact match for Stellaris v4.6.2 `9281`).
- **Update-Safe**: When Paradox releases a newer patch (e.g., v4.6.3 / v4.7.x), `[RACEFIX]`, `[LIFESTEALFIX]`, and `[SENTINEL]` automatically log `SKIPPED: binary mismatch` and skip all binary hooks while keeping transparent `wininet.dll` forwarding intact—never breaking game startup.
- **Silent Non-Game Pass-Through**: If loaded by any process other than `stellaris.exe`, it stays completely silent and creates no log files.

---

## Building from Source

### Prerequisites
- Windows 10 / 11 (x64)
- Visual Studio 2022 or newer (with **Desktop development with C++** / MSVC x64 toolchain and `ml64.exe`), or Visual Studio Build Tools

### Build & Self-Test

```bat
git clone https://github.com/myfsstar/stellaris-crash-diag.git
cd stellaris-crash-diag
build.bat
build\test_proxy.exe
```

`build.bat` supports both environments automatically:
1. If `cl.exe` and `ml64.exe` are already on `PATH` (e.g., x64 Native Tools Command Prompt or GitHub Actions `ilammy/msvc-dev-cmd`), it builds immediately;
2. Otherwise it locates Visual Studio automatically via `vswhere.exe` and invokes `vcvars64.bat` (you can also override via the `VCVARS` environment variable).

Outputs are written to `build\wininet.dll` and `build\test_proxy.exe`. Running `test_proxy.exe` verifies static import binding, cold-path loading, fast-path forwarding, and silent non-Stellaris pass-through.

---

## License

- Main project source code: [MIT License](LICENSE)
- Embedded third-party library [MinHook](third_party/minhook/LICENSE): BSD 2-Clause License — see [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)
