@echo off
setlocal EnableExtensions

where cl.exe >nul 2>&1
if errorlevel 1 goto :init_msvc
where ml64.exe >nul 2>&1
if errorlevel 1 goto :init_msvc
echo [ENV] Using existing MSVC x64 toolchain from PATH.
goto :do_build

:init_msvc
if defined VCVARS goto :call_vcvars

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" set "VSWHERE=%ProgramFiles%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto :no_msvc

for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -prerelease -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2^>nul`) do (
    if exist "%%i\VC\Auxiliary\Build\vcvars64.bat" set "VCVARS=%%i\VC\Auxiliary\Build\vcvars64.bat"
)

if defined VCVARS goto :call_vcvars

for /f "usebackq delims=" %%i in (`"%VSWHERE%" -products * -prerelease -property installationPath 2^>nul`) do (
    if exist "%%i\VC\Auxiliary\Build\vcvars64.bat" set "VCVARS=%%i\VC\Auxiliary\Build\vcvars64.bat"
)

if not defined VCVARS goto :no_msvc

:call_vcvars
if not exist "%VCVARS%" (
    echo [ERROR] VCVARS points to a non-existent file: "%VCVARS%"
    exit /b 1
)
echo [ENV] Initializing MSVC x64 toolchain via "%VCVARS%"...
call "%VCVARS%" >nul
if errorlevel 1 (
    echo [ERROR] Failed to initialize MSVC environment via "%VCVARS%".
    exit /b 1
)
goto :do_build

:no_msvc
echo [ERROR] Could not locate Visual Studio x64 C++ Build Tools ^(cl.exe / ml64.exe^).
echo         Please run from a Visual Studio x64 Native Tools Command Prompt,
echo         install Visual Studio Build Tools ^(Desktop development with C++^),
echo         or set the VCVARS environment variable to vcvars64.bat.
exit /b 1

:do_build
set "ROOT=%~dp0"
set "BUILD=%ROOT%build"
if not exist "%BUILD%" mkdir "%BUILD%"

echo [1/4] Assembling wininet_proxy.asm...
ml64 /nologo /c /Fo"%BUILD%\wininet_proxy_asm.obj" "%ROOT%src\wininet_proxy.asm"
if errorlevel 1 exit /b 1

echo [2/4] Compiling MinHook (C)...
cl /nologo /O2 /MT /W3 /c /Fo"%BUILD%\\" ^
    /I"%ROOT%third_party\minhook\include" ^
    "%ROOT%third_party\minhook\src\buffer.c" ^
    "%ROOT%third_party\minhook\src\hook.c" ^
    "%ROOT%third_party\minhook\src\trampoline.c" ^
    "%ROOT%third_party\minhook\src\hde\hde64.c"
if errorlevel 1 exit /b 1

echo [3/4] Compiling stellaris-crash-diag v1.2.0 sources (C++)...
cl /nologo /O2 /MT /EHa /std:c++17 /utf-8 /W3 /D_CRT_SECURE_NO_WARNINGS /c /Fo"%BUILD%\\" ^
    /I"%ROOT%src" ^
    /I"%ROOT%third_party\minhook\include" ^
    "%ROOT%src\wininet_proxy.cpp" ^
    "%ROOT%src\config.cpp" ^
    "%ROOT%src\logger.cpp" ^
    "%ROOT%src\module_resolver.cpp" ^
    "%ROOT%src\vanilla_race_fix.cpp" ^
    "%ROOT%src\vanilla_lifesteal_fix.cpp" ^
    "%ROOT%src\heap_sentinel.cpp" ^
    "%ROOT%src\crash_blackbox.cpp" ^
    "%ROOT%src\dllmain.cpp"
if errorlevel 1 exit /b 1

echo [4/4] Linking wininet.dll...
link /nologo /DLL /OUT:"%BUILD%\wininet.dll" /DEF:"%ROOT%src\wininet_proxy.def" ^
    "%BUILD%\wininet_proxy_asm.obj" ^
    "%BUILD%\buffer.obj" "%BUILD%\hook.obj" "%BUILD%\trampoline.obj" "%BUILD%\hde64.obj" ^
    "%BUILD%\wininet_proxy.obj" "%BUILD%\config.obj" "%BUILD%\logger.obj" ^
    "%BUILD%\module_resolver.obj" "%BUILD%\vanilla_race_fix.obj" "%BUILD%\vanilla_lifesteal_fix.obj" ^
    "%BUILD%\heap_sentinel.obj" "%BUILD%\crash_blackbox.obj" "%BUILD%\dllmain.obj" ^
    kernel32.lib shell32.lib
if errorlevel 1 exit /b 1

echo [SELF-TEST] Building build\test_proxy.exe (static wininet.lib import test)...
cl /nologo /O2 /MT /EHsc /std:c++17 /utf-8 /W3 /Fe:"%BUILD%\test_proxy.exe" /Fo"%BUILD%\test_harness.obj" ^
    "%ROOT%src\test_harness.cpp" wininet.lib
if errorlevel 1 exit /b 1

echo.
echo [SUCCESS] Built: %BUILD%\wininet.dll (v1.2.0)
dir "%BUILD%\wininet.dll"
endlocal
