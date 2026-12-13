#include "vanilla_race_fix.h"
#include "heap_sentinel.h"
#include "buf_writer.h"
#include "logger.h"
#include "MinHook.h"

namespace racefix {

// Stellaris v4.6.2 (9281): CModifierNode::GetModifierDesc
//   RVA 0x344DF0 [0x0344DF0 .. 0x0344FAA]
//   Original prologue: 48 89 5C 24 08 (mov [rsp+8], rbx) - exact 5 bytes, 0 TMT overlap.
//   Root cause: Calls recursive 0x34FE30 -> IModifierSource::GetName() (vtable[+0x20], 17 subclasses,
//   at least 6 of which move-assign a shared `mutable CString m_CachedName` via 0x173570 without locking
//   and return a non-owning CStringView to its heap buffer).
//   Lock safety: Callgraph audit (depth 6) confirms 0 game/scheduler locks inside 0x344DF0;
//   only short leaf CRT/CString allocator locks exist strictly below g_modDescLock.
//   Recursive CRITICAL_SECTION with spin count 4000 eliminates both AB-BA deadlock and same-thread recursion deadlock.
static constexpr uintptr_t kRvaGetModifierDesc = 0x344DF0u;

using GetModifierDescFn = void* (__fastcall*)(
    void*   thisNode,
    void*   outResult,
    int32_t modifierId,
    int64_t scale,
    int32_t arg5,
    int32_t arg6,
    uint8_t arg7
);

static CRITICAL_SECTION g_modDescLock = {};
static bool             g_lockInited = false;
static GetModifierDescFn g_origGetModifierDesc = nullptr;
static void*            g_targetAddr = nullptr;
static volatile LONG    g_active = 0;

static volatile LONG64  g_totalCalls = 0;
static volatile LONG64  g_contentions = 0;

struct ScopedRecursiveCritSec {
    CRITICAL_SECTION* cs;
    explicit ScopedRecursiveCritSec(CRITICAL_SECTION* c) : cs(c) {
        if (!TryEnterCriticalSection(cs)) {
            InterlockedIncrement64(&g_contentions);
            EnterCriticalSection(cs);
        }
    }
    ~ScopedRecursiveCritSec() {
        LeaveCriticalSection(cs);
    }
};

static void* __fastcall DetourGetModifierDesc(
    void*   thisNode,
    void*   outResult,
    int32_t modifierId,
    int64_t scale,
    int32_t arg5,
    int32_t arg6,
    uint8_t arg7)
{
    if (!g_active) {
        return g_origGetModifierDesc(thisNode, outResult, modifierId, scale, arg5, arg6, arg7);
    }
    InterlockedIncrement64(&g_totalCalls);
    ScopedRecursiveCritSec guard(&g_modDescLock);
    return g_origGetModifierDesc(thisNode, outResult, modifierId, scale, arg5, arg6, arg7);
}

bool Init(uintptr_t exeBase) {
    uint32_t ts = 0, imgSz = 0;
    if (!sentinel::VerifyTargetBinary(exeBase, &ts, &imgSz)) {
        char buf[384];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[RACEFIX] SKIPPED: binary mismatch TimeDateStamp=");
        w.PutHex32(ts);
        w.PutStr(" SizeOfImage=");
        w.PutHex32(imgSz);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    g_targetAddr = reinterpret_cast<void*>(exeBase + kRvaGetModifierDesc);
    const uint8_t* p = reinterpret_cast<const uint8_t*>(g_targetAddr);
    bool prologueExact = (p[0] == 0x48 && p[1] == 0x89 && p[2] == 0x5C && p[3] == 0x24 && p[4] == 0x08);

    if (!g_lockInited) {
        InitializeCriticalSectionAndSpinCount(&g_modDescLock, 4000);
        g_lockInited = true;
    }

    MH_STATUS st = MH_Initialize();
    if (st != MH_OK && st != MH_ERROR_ALREADY_INITIALIZED) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[RACEFIX] ERROR: MH_Initialize failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    st = MH_CreateHook(
        g_targetAddr,
        reinterpret_cast<LPVOID>(&DetourGetModifierDesc),
        reinterpret_cast<LPVOID*>(&g_origGetModifierDesc)
    );
    if (st != MH_OK) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[RACEFIX] ERROR: MH_CreateHook(0x344DF0) failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    InterlockedExchange(&g_active, 1);

    st = MH_EnableHook(g_targetAddr);
    if (st != MH_OK) {
        InterlockedExchange(&g_active, 0);
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[RACEFIX] ERROR: MH_EnableHook(0x344DF0) failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    char buf[512];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("[RACEFIX] ACTIVE | target=CModifierNode::GetModifierDesc (stellaris.exe+0x344DF0 @ ");
    w.PutHex64(reinterpret_cast<uint64_t>(g_targetAddr));
    w.PutStr(") | prologue=");
    w.PutStr(prologueExact ? "EXACT (48 89 5C 24 08)" : "CHAINED");
    w.PutStr(" | lock=RecursiveCS(spin=4000)\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());
    return true;
}

void LogSummary() {
    if (!g_lockInited) return;
    char buf[384];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("[RACEFIX] SUMMARY time=");
    w.PutLocalTimeMs();
    w.PutStr(" calls=");
    w.PutI64(g_totalCalls);
    w.PutStr(" concurrent_races_serialized=");
    w.PutI64(g_contentions);
    w.PutStr("\r\n");
    diaglog::WriteRawCrashSafe(w.Data(), w.Size());
}

void Shutdown() {
    if (InterlockedExchange(&g_active, 0) != 0) {
        if (g_targetAddr) {
            MH_DisableHook(g_targetAddr);
            MH_RemoveHook(g_targetAddr);
        }
    }
    if (g_lockInited) {
        DeleteCriticalSection(&g_modDescLock);
        g_lockInited = false;
    }
}

} // namespace racefix
