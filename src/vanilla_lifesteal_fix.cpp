#include "vanilla_lifesteal_fix.h"
#include "heap_sentinel.h"
#include "buf_writer.h"
#include "logger.h"
#include "MinHook.h"

namespace lifestealfix {

// Stellaris v4.6.2 (9281): ApplyLifesteal
//   RVA 0xBB5800
//   Original prologue: 48 89 5C 24 10 (mov qword ptr [rsp+10h], rbx) - exact 5 bytes.
//   Null ship sentinel pointer slot: RVA 0x33587A8 (g_NullShip, read-only sentinel object).
//   Root cause: When an attacker ship (e.g., carrier of an in-flight projectile/strike craft) is
//   destroyed before impact, attackerShip resolves to nullptr or the global read-only g_NullShip
//   sentinel. ApplyLifesteal then attempts to mutate/heal the sentinel ship object, causing an
//   access violation / memory corruption crash.
static constexpr uintptr_t kApplyLifestealRva = 0xBB5800u;
static constexpr uintptr_t kNullShipPtrRva    = 0x33587A8u;

using ApplyLifestealFn = void(__fastcall*)(const void* damageStruct, void* attackerShip, int64_t leechScale);

static ApplyLifestealFn g_origApplyLifesteal = nullptr;
static void*            g_targetAddr         = nullptr;
static void* const*     g_nullShipSlot       = nullptr;
static volatile LONG    g_active             = 0;
static bool             g_inited             = false;

static volatile LONG64  g_totalCalls         = 0;
static volatile LONG64  g_blockedNullShip    = 0;

static void __fastcall DetourApplyLifesteal(
    const void* damageStruct,
    void*       attackerShip,
    int64_t     leechScale)
{
    if (!g_active) {
        g_origApplyLifesteal(damageStruct, attackerShip, leechScale);
        return;
    }
    InterlockedIncrement64(&g_totalCalls);
    void* nullShip = g_nullShipSlot ? *g_nullShipSlot : nullptr;
    if (!attackerShip || (nullShip && attackerShip == nullShip)) {
        InterlockedIncrement64(&g_blockedNullShip);
        return;
    }
    g_origApplyLifesteal(damageStruct, attackerShip, leechScale);
}

bool Init(uintptr_t exeBase) {
    uint32_t ts = 0, imgSz = 0;
    if (!sentinel::VerifyTargetBinary(exeBase, &ts, &imgSz)) {
        char buf[384];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[LIFESTEALFIX] SKIPPED: binary mismatch TimeDateStamp=");
        w.PutHex32(ts);
        w.PutStr(" SizeOfImage=");
        w.PutHex32(imgSz);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    g_targetAddr   = reinterpret_cast<void*>(exeBase + kApplyLifestealRva);
    g_nullShipSlot = reinterpret_cast<void* const*>(exeBase + kNullShipPtrRva);

    const uint8_t* p = reinterpret_cast<const uint8_t*>(g_targetAddr);
    uint8_t prologueBytes[5] = { p[0], p[1], p[2], p[3], p[4] };
    bool prologueExact = (prologueBytes[0] == 0x48 &&
                          prologueBytes[1] == 0x89 &&
                          prologueBytes[2] == 0x5C &&
                          prologueBytes[3] == 0x24 &&
                          prologueBytes[4] == 0x10);
    bool prologueChained = (!prologueExact && prologueBytes[0] == 0xE9);

    MH_STATUS st = MH_Initialize();
    if (st != MH_OK && st != MH_ERROR_ALREADY_INITIALIZED) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[LIFESTEALFIX] ERROR: MH_Initialize failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    st = MH_CreateHook(
        g_targetAddr,
        reinterpret_cast<LPVOID>(&DetourApplyLifesteal),
        reinterpret_cast<LPVOID*>(&g_origApplyLifesteal)
    );
    if (st != MH_OK) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[LIFESTEALFIX] ERROR: MH_CreateHook(0xBB5800) failed status=");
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
        w.PutStr("[LIFESTEALFIX] ERROR: MH_EnableHook(0xBB5800) failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    g_inited = true;

    char buf[512];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("[LIFESTEALFIX] ACTIVE | target=ApplyLifesteal (stellaris.exe+0xBB5800 @ ");
    w.PutHex64(reinterpret_cast<uint64_t>(g_targetAddr));
    w.PutStr(") | null_ship_slot=stellaris.exe+0x33587A8 | prologue=");
    if (prologueExact) {
        w.PutStr("EXACT");
    } else if (prologueChained) {
        w.PutStr("CHAINED");
    } else {
        w.PutStr("OTHER");
    }
    w.PutStr(" (");
    for (int i = 0; i < 5; ++i) {
        if (i > 0) w.PutChar(' ');
        w.PutHexByte(prologueBytes[i]);
    }
    w.PutStr(")\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());
    return true;
}

void LogSummary() {
    if (!g_inited) return;
    char buf[384];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("[LIFESTEALFIX] SUMMARY time=");
    w.PutLocalTimeMs();
    w.PutStr(" calls=");
    w.PutI64(g_totalCalls);
    w.PutStr(" blocked_null_ship=");
    w.PutI64(g_blockedNullShip);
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
    g_inited = false;
}

} // namespace lifestealfix
