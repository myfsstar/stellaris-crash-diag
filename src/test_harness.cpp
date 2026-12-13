#include <windows.h>
#include <wininet.h>
#include <cstdio>
#include <cwchar>

int main() {
    // Statically imports WININET.dll (just like PDXSDK.dll inside stellaris.exe)
    HMODULE hMod = GetModuleHandleW(L"wininet.dll");
    if (!hMod) {
        std::printf("[FAIL] GetModuleHandleW(wininet.dll) returned null!\n");
        return 1;
    }

    wchar_t modPath[MAX_PATH] = {};
    GetModuleFileNameW(hMod, modPath, MAX_PATH);
    std::wprintf(L"[OK] Loaded WININET.dll from: %s\n", modPath);

    // Ensure it was NOT loaded from System32
    wchar_t sysDir[MAX_PATH] = {};
    GetSystemDirectoryW(sysDir, MAX_PATH);
    if (_wcsnicmp(modPath, sysDir, wcslen(sysDir)) == 0) {
        std::printf("[FAIL] Loaded System32 wininet.dll instead of local proxy!\n");
        return 2;
    }

    // Call 1: Cold path (lazy loads System32\wininet.dll, checks non-stellaris silent pass-through, switches to fast path)
    HINTERNET h1 = InternetOpenW(L"CrashDiagSelfTest/1.0", INTERNET_OPEN_TYPE_PRECONFIG, nullptr, nullptr, 0);
    if (!h1) {
        std::printf("[FAIL] InternetOpenW (cold path) failed err=%lu\n", GetLastError());
        return 3;
    }
    std::printf("[OK] InternetOpenW (cold path) handle=%p\n", h1);

    // Call 2: Fast path (2-instruction direct jmp)
    HINTERNET h2 = InternetOpenW(L"CrashDiagSelfTest/1.0", INTERNET_OPEN_TYPE_PRECONFIG, nullptr, nullptr, 0);
    if (!h2) {
        std::printf("[FAIL] InternetOpenW (fast path) failed err=%lu\n", GetLastError());
        InternetCloseHandle(h1);
        return 4;
    }
    std::printf("[OK] InternetOpenW (fast path) handle=%p\n", h2);

    if (!InternetCloseHandle(h2) || !InternetCloseHandle(h1)) {
        std::printf("[FAIL] InternetCloseHandle failed err=%lu\n", GetLastError());
        return 5;
    }
    std::printf("[OK] InternetCloseHandle succeeded on both handles.\n");

    // Verify silent pass-through: crash_diag.log must NOT be created for non-stellaris.exe
    DWORD attr = GetFileAttributesW(L"crash_diag.log");
    if (attr != INVALID_FILE_ATTRIBUTES) {
        std::printf("[FAIL] crash_diag.log was unexpectedly created for test_proxy.exe!\n");
        return 6;
    }
    std::printf("[OK] Silent pass-through verified (no crash_diag.log created for test_proxy.exe).\n");
    return 0;
}
