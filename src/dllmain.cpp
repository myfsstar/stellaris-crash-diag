#include <windows.h>
#include <cstdint>
#include "wininet_proxy.h"
#include "config.h"
#include "buf_writer.h"
#include "logger.h"
#include "module_resolver.h"
#include "crash_blackbox.h"
#include "vanilla_race_fix.h"
#include "vanilla_lifesteal_fix.h"
#include "heap_sentinel.h"
#include "MinHook.h"

static wchar_t       g_dllDir[MAX_PATH] = {};
static bool          g_isStellaris = false;
static DWORD         g_attachTid = 0;
static uintptr_t     g_exeBase = 0;
static uintptr_t     g_exeEnd = 0;
static volatile LONG g_initState = 0; // 0 = idle, 1 = initializing, 2 = done
static bool          g_minhookUsed = false;

static bool CaseInsensitiveEqW(const wchar_t* a, const wchar_t* b) {
    if (!a || !b) return false;
    while (*a && *b) {
        wchar_t ca = (*a >= L'A' && *a <= L'Z') ? static_cast<wchar_t>(*a + 32) : *a;
        wchar_t cb = (*b >= L'A' && *b <= L'Z') ? static_cast<wchar_t>(*b + 32) : *b;
        if (ca != cb) return false;
        ++a;
        ++b;
    }
    return (*a == L'\0' && *b == L'\0');
}

static void CacheExeRange() {
    if (g_exeBase != 0 && g_exeEnd > g_exeBase) return;
    HMODULE hExe = GetModuleHandleW(nullptr);
    if (!hExe) return;
    uintptr_t base = reinterpret_cast<uintptr_t>(hExe);
    __try {
        const auto* dos = reinterpret_cast<const IMAGE_DOS_HEADER*>(base);
        if (dos->e_magic == IMAGE_DOS_SIGNATURE) {
            const auto* nt = reinterpret_cast<const IMAGE_NT_HEADERS64*>(base + dos->e_lfanew);
            if (nt->Signature == IMAGE_NT_SIGNATURE) {
                g_exeBase = base;
                g_exeEnd = base + nt->OptionalHeader.SizeOfImage;
            }
        }
    } __except (EXCEPTION_EXECUTE_HANDLER) {
    }
}

static bool HasMainExeFrameOnStack() {
    CacheExeRange();
    if (g_exeBase == 0 || g_exeEnd <= g_exeBase) return false;

    void* frames[32] = {};
    USHORT n = RtlCaptureStackBackTrace(0, 32, frames, nullptr);
    for (USHORT i = 0; i < n; ++i) {
        uintptr_t addr = reinterpret_cast<uintptr_t>(frames[i]);
        if (addr >= g_exeBase && addr < g_exeEnd) {
            return true;
        }
    }
    return false;
}

// Guarantees we are strictly past LdrpInitializeProcess (Loader Lock released) and
// all static DLL DllMains (including TMT version.dll) have already executed.
static bool IsPostLoaderInitSafe() {
    CacheExeRange();
    if (g_exeBase == 0) return false;
    if (GetCurrentThreadId() != g_attachTid) {
        return true;
    }
    return HasMainExeFrameOnStack();
}

static void RunInitOnce() {
    Config_Load(g_dllDir);
    diaglog::Init(g_cfg.logPath);
    modres::RefreshSnapshot();

    uint32_t ts = 0, imgSz = 0;
    bool verOk = sentinel::VerifyTargetBinary(g_exeBase, &ts, &imgSz);

    char banner[1024];
    BufWriter w(banner, sizeof(banner));
    w.PutStr("========================================================================\r\n");
    w.PutStr("Stellaris Crash Diag v1.2.0 (wininet.dll proxy | Blackbox + VanillaFixes + 3-Tier Sentinel)\r\n");
    w.PutStr("========================================================================\r\n");
    w.PutStr("Init Time : ");
    w.PutLocalTimeMs();
    w.PutStr("\r\nPID / TID : ");
    w.PutU64(GetCurrentProcessId());
    w.PutStr(" / ");
    w.PutU64(GetCurrentThreadId());
    w.PutStr(" (attach_tid=");
    w.PutU64(g_attachTid);
    w.PutStr(")\r\nEXE Base  : ");
    w.PutHex64(g_exeBase);
    w.PutStr(" | TimeDateStamp=");
    w.PutHex32(ts);
    w.PutStr(" | SizeOfImage=");
    w.PutHex32(imgSz);
    w.PutStr(verOk ? " (MATCH v4.6.2 9281)" : " (MISMATCH)");
    w.PutStr("\r\nINI Path  : ");
    w.PutWStrAsUtf8(g_cfg.iniPath);
    w.PutStr("\r\nLog Path  : ");
    w.PutWStrAsUtf8(g_cfg.logPath);
    w.PutStr("\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());

    if (g_cfg.enableBlackbox) {
        blackbox::Init();
    } else {
        static const char kMsg[] = "[BLACKBOX] DISABLED by crash_diag.ini\r\n";
        diaglog::WriteRaw(kMsg, sizeof(kMsg) - 1);
    }

    if (g_cfg.enableVanillaRaceFix) {
        if (racefix::Init(g_exeBase)) {
            g_minhookUsed = true;
        }
    } else {
        static const char kMsg[] = "[RACEFIX] DISABLED by crash_diag.ini\r\n";
        diaglog::WriteRaw(kMsg, sizeof(kMsg) - 1);
    }

    if (g_cfg.enableVanillaLifestealFix) {
        if (lifestealfix::Init(g_exeBase)) {
            g_minhookUsed = true;
        }
    } else {
        static const char kMsg[] = "[LIFESTEALFIX] DISABLED by crash_diag.ini\r\n";
        diaglog::WriteRaw(kMsg, sizeof(kMsg) - 1);
    }

    if (g_cfg.sentinelMode > 0) {
        if (sentinel::Init(g_exeBase)) {
            g_minhookUsed = true;
        }
    } else {
        static const char kMsg[] = "[SENTINEL] DISABLED (SENTINEL_MODE=0, zero heap hook overhead)\r\n";
        diaglog::WriteRaw(kMsg, sizeof(kMsg) - 1);
    }
}

extern "C" bool CrashDiag_TryInitOnce() {
    if (!g_isStellaris) {
        return true;
    }

    LONG st = InterlockedCompareExchange(&g_initState, 0, 0);
    if (st == 2) return true;
    if (st == 1) return false;

    if (!IsPostLoaderInitSafe()) {
        return false;
    }

    if (InterlockedCompareExchange(&g_initState, 1, 0) == 0) {
        RunInitOnce();
        InterlockedExchange(&g_initState, 2);
        return true;
    }
    return (InterlockedCompareExchange(&g_initState, 0, 0) == 2);
}

BOOL APIENTRY DllMain(HMODULE hModule, DWORD reason, LPVOID lpvReserved) {
    if (reason == DLL_PROCESS_ATTACH) {
        // STRICT DllMain RULES: NO LoadLibrary, NO CreateThread, NO heap alloc, NO file I/O!
        DisableThreadLibraryCalls(hModule);
        WininetProxy_SetSelfModule(hModule);
        g_attachTid = GetCurrentThreadId();

        DWORD len = GetModuleFileNameW(hModule, g_dllDir, MAX_PATH);
        if (len > 0 && len < MAX_PATH) {
            wchar_t* lastSlash = nullptr;
            for (wchar_t* p = g_dllDir; *p; ++p) {
                if (*p == L'\\' || *p == L'/') lastSlash = p;
            }
            if (lastSlash) *lastSlash = L'\0';
        }

        wchar_t exePath[MAX_PATH] = {};
        DWORD exeLen = GetModuleFileNameW(nullptr, exePath, MAX_PATH);
        if (exeLen > 0 && exeLen < MAX_PATH) {
            const wchar_t* exeName = exePath;
            for (const wchar_t* p = exePath; *p; ++p) {
                if (*p == L'\\' || *p == L'/') exeName = p + 1;
            }
            g_isStellaris = CaseInsensitiveEqW(exeName, L"stellaris.exe");
        }
    } else if (reason == DLL_PROCESS_DETACH) {
        if (lpvReserved != nullptr) {
            // Process is terminating: NEVER unhook MinHook or call FreeLibrary.
            // Only flush summaries and close log handle safely.
            if (g_isStellaris && diaglog::IsReady()) {
                racefix::LogSummary();
                lifestealfix::LogSummary();
                sentinel::LogSummary();
                diaglog::Shutdown();
            }
        } else {
            // Explicit dynamic FreeLibrary unload.
            if (InterlockedCompareExchange(&g_initState, 0, 0) == 2) {
                blackbox::Shutdown();
                racefix::Shutdown();
                lifestealfix::Shutdown();
                sentinel::Shutdown();
                if (g_minhookUsed) {
                    MH_Uninitialize();
                    g_minhookUsed = false;
                }
                diaglog::Shutdown();
            }
            WininetProxy_Shutdown();
        }
    }
    return TRUE;
}
