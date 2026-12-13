@echo off
chcp 65001 >nul
setlocal EnableExtensions

title Stellaris 引擎闪退修复与崩溃黑匣子 - 一键卸载 / Uninstaller

echo ========================================================================
echo   Stellaris v4.6.2 (9281) 引擎闪退修复与崩溃黑匣子 - 一键卸载
echo   Stellaris Crash Fix ^& Blackbox - One-Click Uninstaller
echo ========================================================================
echo.

echo [1/3] 正在自动探测 Steam Stellaris 安装目录 / Detecting Stellaris directory...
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
echo.

:ask_dir
set "GAME_DIR="
set /p "GAME_DIR=请粘贴或拖入 Stellaris 安装目录（含 stellaris.exe）后回车: "
if not defined GAME_DIR goto :ask_dir
goto :check_dir

:dir_ok
echo.
echo [2/3] 检查游戏进程状态 / Checking if stellaris.exe is running...
:check_running
tasklist /FI "IMAGENAME eq stellaris.exe" 2>nul | find /I "stellaris.exe" >nul
if not errorlevel 1 (
    echo [警告 / WARN] 检测到 stellaris.exe 正在运行，wininet.dll 可能被占用。
    echo 请先完全退出游戏，然后按任意键重新检测（或直接关闭此窗口取消）。
    pause >nul
    goto :check_running
)

echo.
echo [3/3] 仅清理本补丁相关的 3 个文件（绝不触碰任何其他游戏文件）：
echo       - %GAME_DIR%\wininet.dll
echo       - %GAME_DIR%\crash_diag.ini
echo       - %GAME_DIR%\crash_diag.log
echo.

set "REMOVED_ANY=0"
if exist "%GAME_DIR%\wininet.dll" (
    del /F /Q "%GAME_DIR%\wininet.dll"
    if exist "%GAME_DIR%\wininet.dll" (
        echo   [错误 / ERROR] 无法删除 wininet.dll，请确认游戏已退出且具有写入权限。
        pause
        exit /b 1
    )
    echo   [OK] 已删除 wininet.dll
    set "REMOVED_ANY=1"
) else (
    echo   [--] 未找到 wininet.dll（无需删除）
)

if exist "%GAME_DIR%\crash_diag.ini" (
    del /F /Q "%GAME_DIR%\crash_diag.ini"
    echo   [OK] 已删除 crash_diag.ini
    set "REMOVED_ANY=1"
) else (
    echo   [--] 未找到 crash_diag.ini（无需删除）
)

if exist "%GAME_DIR%\crash_diag.log" (
    del /F /Q "%GAME_DIR%\crash_diag.log"
    echo   [OK] 已删除 crash_diag.log
    set "REMOVED_ANY=1"
) else (
    echo   [--] 未找到 crash_diag.log（无需删除）
)

echo.
if "%REMOVED_ANY%"=="1" (
    echo [完成 / DONE] 补丁已彻底卸载，零残留！
) else (
    echo [完成 / DONE] 游戏目录中未发现本补丁文件。
)
echo.
pause
endlocal
