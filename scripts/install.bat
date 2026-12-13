@echo off
chcp 65001 >nul
setlocal EnableExtensions

title Stellaris v4.6.2 引擎闪退修复与崩溃黑匣子 - 一键安装 / Installer

echo ========================================================================
echo   Stellaris v4.6.2 (9281) 引擎闪退修复与崩溃黑匣子 v1.2.0
echo   Stellaris Crash Fix ^& Blackbox - One-Click Installer
echo ========================================================================
echo.

set "SCRIPT_DIR=%~dp0"
set "SRC_DLL="
set "SRC_INI="

if exist "%SCRIPT_DIR%wininet.dll" (
    set "SRC_DLL=%SCRIPT_DIR%wininet.dll"
) else if exist "%SCRIPT_DIR%..\build\wininet.dll" (
    set "SRC_DLL=%SCRIPT_DIR%..\build\wininet.dll"
)

if exist "%SCRIPT_DIR%crash_diag.ini" (
    set "SRC_INI=%SCRIPT_DIR%crash_diag.ini"
) else if exist "%SCRIPT_DIR%..\crash_diag.ini" (
    set "SRC_INI=%SCRIPT_DIR%..\crash_diag.ini"
)

if not defined SRC_DLL (
    echo [错误 / ERROR] 未找到 wininet.dll！
    echo 请先解压完整压缩包，或先运行 build.bat 编译后再执行本脚本。
    echo Could not find wininet.dll in script directory or ..\build\.
    echo.
    pause
    exit /b 1
)

if not defined SRC_INI (
    echo [错误 / ERROR] 未找到 crash_diag.ini！
    echo Could not find crash_diag.ini in script directory or parent directory.
    echo.
    pause
    exit /b 1
)

echo [1/4] 正在自动探测 Steam Stellaris 安装目录 / Detecting Stellaris directory...
set "GAME_DIR="
for /f "usebackq delims=" %%D in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "$q=[char]34; $cands=New-Object System.Collections.Generic.List[string]; foreach ($rk in @('HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','HKLM:\SOFTWARE\Valve\Steam')) { if (Test-Path $rk) { $p=Get-ItemProperty $rk -ErrorAction SilentlyContinue; foreach ($k in @('SteamPath','InstallPath')) { if ($p.$k) { $v=($p.$k -replace '/','\').TrimEnd('\'); if ($v -and -not $cands.Contains($v)) { $cands.Add($v) } } } } }; $libs=New-Object System.Collections.Generic.List[string]; foreach ($s in $cands) { if (-not $libs.Contains($s)) { $libs.Add($s) }; $vdf=Join-Path $s 'steamapps\libraryfolders.vdf'; if (Test-Path $vdf) { $txt=Get-Content -LiteralPath $vdf -Raw -ErrorAction SilentlyContinue; $pat=$q+'path'+$q+'\s+'+$q+'([^'+$q+']+)'+$q; foreach ($m in [regex]::Matches($txt, $pat)) { $lp=($m.Groups[1].Value -replace '\\\\','\').TrimEnd('\'); if ($lp -and -not $libs.Contains($lp)) { $libs.Add($lp) } } } }; foreach ($l in $libs) { $g=Join-Path $l 'steamapps\common\Stellaris'; if (Test-Path (Join-Path $g 'stellaris.exe')) { Write-Output $g; break } }"`) do (
    if not defined GAME_DIR set "GAME_DIR=%%D"
)

if defined GAME_DIR (
    echo [已找到 / FOUND] "%GAME_DIR%"
    echo.
    set "CUSTOM_DIR="
    set /p "CUSTOM_DIR=直接按回车使用此目录，或粘贴/拖入其他 Stellaris 目录 (Enter to confirm): "
    if defined CUSTOM_DIR set "GAME_DIR=%CUSTOM_DIR%"
) else (
    echo [提示 / INFO] 未能自动定位 Stellaris 安装目录。
    echo Could not auto-detect Stellaris install folder.
)

:check_dir
if not defined GAME_DIR goto :ask_dir
set "GAME_DIR=%GAME_DIR:"=%"
if "%GAME_DIR:~-1%"=="\" set "GAME_DIR=%GAME_DIR:~0,-1%"
if exist "%GAME_DIR%\stellaris.exe" goto :dir_ok

echo [警告 / WARN] 该目录下未找到 stellaris.exe: "%GAME_DIR%"
echo Please make sure you selected the folder containing stellaris.exe.
echo.

:ask_dir
set "GAME_DIR="
set /p "GAME_DIR=请粘贴或拖入 Stellaris 安装目录（含 stellaris.exe）后回车: "
if not defined GAME_DIR goto :ask_dir
goto :check_dir

:dir_ok
echo.
echo [2/4] 检查游戏进程状态 / Checking if stellaris.exe is running...
:check_running
tasklist /FI "IMAGENAME eq stellaris.exe" 2>nul | find /I "stellaris.exe" >nul
if not errorlevel 1 (
    echo [警告 / WARN] 检测到 stellaris.exe 正在运行！
    echo 请先完全退出游戏，然后按任意键重新检测（或直接关闭此窗口取消安装）。
    echo stellaris.exe is currently running. Please close the game first, then press any key to retry.
    pause >nul
    goto :check_running
)
echo [通过 / OK] 未检测到运行中的 stellaris.exe。

echo.
echo [3/4] 准备复制文件到 / Installing into: "%GAME_DIR%"
set "COPY_INI=1"
if exist "%GAME_DIR%\crash_diag.ini" (
    echo [提示 / INFO] 检测到目标目录已存在 crash_diag.ini。
    set "KEEP_INI="
    set /p "KEEP_INI=是否保留您现有的 crash_diag.ini 配置？[Y/n，默认 Y 仅更新 wininet.dll]: "
    if /I "%KEEP_INI%"=="N" (
        set "COPY_INI=1"
    ) else (
        set "COPY_INI=0"
    )
)

copy /Y "%SRC_DLL%" "%GAME_DIR%\wininet.dll" >nul
if errorlevel 1 (
    echo [错误 / ERROR] 复制 wininet.dll 失败！请检查目录写入权限或关闭杀毒软件拦截后重试。
    pause
    exit /b 1
)
echo   [OK] 已更新 wininet.dll

if "%COPY_INI%"=="1" (
    copy /Y "%SRC_INI%" "%GAME_DIR%\crash_diag.ini" >nul
    if errorlevel 1 (
        echo [错误 / ERROR] 复制 crash_diag.ini 失败！
        pause
        exit /b 1
    )
    echo   [OK] 已写入 crash_diag.ini
) else (
    echo   [OK] 已保留您原有的 crash_diag.ini
)

echo.
echo [4/4] 安装完成！/ Installation Complete!
echo ========================================================================
echo 验证方法 / How to verify:
echo   1. 正常启动群星（进入主菜单即可）。
echo   2. 打开游戏根目录下的日志：
echo      %GAME_DIR%\crash_diag.log
echo   3. 确认日志中包含以下两行即表示两个原版闪退补丁均已激活：
echo      [RACEFIX] ACTIVE
echo      [LIFESTEALFIX] ACTIVE
echo.
echo 若日后游戏升级至新版本，本补丁会自动检测 PE 指纹并安全透明跳过，
echo 不会导致游戏无法启动。如需卸载，运行 uninstall.bat 即可。
echo ========================================================================
echo.
pause
endlocal
