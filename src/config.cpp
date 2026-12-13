#include "config.h"
#include <shlobj.h>

DiagConfig g_cfg = {};

static void JoinPathW(wchar_t* dst, size_t cap, const wchar_t* dir, const wchar_t* name) {
    size_t i = 0;
    if (dir) {
        while (dir[i] && i + 1 < cap) {
            dst[i] = dir[i];
            ++i;
        }
    }
    if (i > 0 && dst[i - 1] != L'\\' && dst[i - 1] != L'/' && i + 1 < cap) {
        dst[i++] = L'\\';
    }
    if (name) {
        size_t j = 0;
        while (name[j] && i + 1 < cap) {
            dst[i++] = name[j++];
        }
    }
    if (cap > 0) dst[i] = L'\0';
}

static bool IsAbsolutePathW(const wchar_t* p) {
    if (!p || !p[0]) return false;
    if (p[0] == L'\\' && p[1] == L'\\') return true;
    if (((p[0] >= L'A' && p[0] <= L'Z') || (p[0] >= L'a' && p[0] <= L'z')) && p[1] == L':') return true;
    return false;
}

static uint32_t ParseUintAuto(const wchar_t* s, uint32_t defVal) {
    if (!s || !s[0]) return defVal;
    while (*s == L' ' || *s == L'\t') ++s;
    if (!*s) return defVal;

    uint32_t base = 10;
    if (s[0] == L'0' && (s[1] == L'x' || s[1] == L'X')) {
        base = 16;
        s += 2;
    }
    uint32_t val = 0;
    bool any = false;
    while (*s) {
        uint32_t d = 0;
        if (*s >= L'0' && *s <= L'9') d = static_cast<uint32_t>(*s - L'0');
        else if (base == 16 && *s >= L'a' && *s <= L'f') d = static_cast<uint32_t>(*s - L'a' + 10);
        else if (base == 16 && *s >= L'A' && *s <= L'F') d = static_cast<uint32_t>(*s - L'A' + 10);
        else break;
        val = val * base + d;
        any = true;
        ++s;
    }
    return any ? val : defVal;
}

void Config_Load(const wchar_t* dllDir) {
    JoinPathW(g_cfg.iniPath, MAX_PATH, dllDir, L"crash_diag.ini");

    wchar_t logFileBuf[MAX_PATH] = {};
    GetPrivateProfileStringW(L"General", L"LOG_FILE", L"crash_diag.log", logFileBuf, MAX_PATH, g_cfg.iniPath);
    if (!logFileBuf[0]) {
        lstrcpynW(logFileBuf, L"crash_diag.log", MAX_PATH);
    }
    if (IsAbsolutePathW(logFileBuf)) {
        lstrcpynW(g_cfg.logPath, logFileBuf, MAX_PATH);
    } else {
        JoinPathW(g_cfg.logPath, MAX_PATH, dllDir, logFileBuf);
    }

    wchar_t logsDirBuf[MAX_PATH] = {};
    GetPrivateProfileStringW(L"General", L"GAME_LOGS_DIR", L"", logsDirBuf, MAX_PATH, g_cfg.iniPath);
    if (logsDirBuf[0]) {
        lstrcpynW(g_cfg.gameLogsDir, logsDirBuf, MAX_PATH);
    } else {
        wchar_t docs[MAX_PATH] = {};
        if (SUCCEEDED(SHGetFolderPathW(nullptr, CSIDL_PERSONAL, nullptr, SHGFP_TYPE_CURRENT, docs)) && docs[0]) {
            JoinPathW(g_cfg.gameLogsDir, MAX_PATH, docs, L"Paradox Interactive\\Stellaris\\logs");
        } else {
            wchar_t userProfile[MAX_PATH] = {};
            DWORD len = GetEnvironmentVariableW(L"USERPROFILE", userProfile, MAX_PATH);
            if (len > 0 && len < MAX_PATH) {
                JoinPathW(g_cfg.gameLogsDir, MAX_PATH, userProfile, L"Documents\\Paradox Interactive\\Stellaris\\logs");
            } else {
                g_cfg.gameLogsDir[0] = L'\0';
            }
        }
    }

    g_cfg.enableBlackbox = (GetPrivateProfileIntW(L"Blackbox", L"ENABLE_BLACKBOX", 1, g_cfg.iniPath) != 0);
    uint32_t tailBytes = GetPrivateProfileIntW(L"Blackbox", L"TAIL_LOG_BYTES", 1500, g_cfg.iniPath);
    if (tailBytes > 4096) tailBytes = 4096;
    g_cfg.tailLogBytes = tailBytes;

    // Vanilla Race Fix: check [RaceFix] first, fallback to [General], default 1
    wchar_t raceBuf[32] = {};
    GetPrivateProfileStringW(L"RaceFix", L"ENABLE_VANILLA_RACE_FIX", L"", raceBuf, 32, g_cfg.iniPath);
    if (!raceBuf[0]) {
        GetPrivateProfileStringW(L"General", L"ENABLE_VANILLA_RACE_FIX", L"1", raceBuf, 32, g_cfg.iniPath);
    }
    g_cfg.enableVanillaRaceFix = (ParseUintAuto(raceBuf, 1) != 0);

    // Vanilla Lifesteal Fix: check [LifestealFix] first, fallback to [General], default 1
    wchar_t lifestealBuf[32] = {};
    GetPrivateProfileStringW(L"LifestealFix", L"ENABLE_VANILLA_LIFESTEAL_FIX", L"", lifestealBuf, 32, g_cfg.iniPath);
    if (!lifestealBuf[0]) {
        GetPrivateProfileStringW(L"General", L"ENABLE_VANILLA_LIFESTEAL_FIX", L"1", lifestealBuf, 32, g_cfg.iniPath);
    }
    g_cfg.enableVanillaLifestealFix = (ParseUintAuto(lifestealBuf, 1) != 0);

    // Sentinel 3-tier mode with backwards compatibility for legacy ENABLE_HEAP_SENTINEL:
    //   If SENTINEL_MODE is present: 0=off, 1=lightweight shield, 2=deep forensics
    //   Else if legacy ENABLE_HEAP_SENTINEL is present: 1->2 (deep forensics), 0->0 (off)
    //   Else (neither present): default to 1 (lightweight shield)
    wchar_t modeBuf[32] = {};
    GetPrivateProfileStringW(L"HeapSentinel", L"SENTINEL_MODE", L"", modeBuf, 32, g_cfg.iniPath);
    g_cfg.sentinelModeFromLegacy = false;
    if (modeBuf[0]) {
        uint32_t m = ParseUintAuto(modeBuf, 1);
        if (m > 2) m = 2;
        g_cfg.sentinelMode = m;
    } else {
        wchar_t legacyBuf[32] = {};
        GetPrivateProfileStringW(L"HeapSentinel", L"ENABLE_HEAP_SENTINEL", L"", legacyBuf, 32, g_cfg.iniPath);
        if (legacyBuf[0]) {
            g_cfg.sentinelModeFromLegacy = true;
            g_cfg.sentinelMode = (ParseUintAuto(legacyBuf, 1) != 0) ? 2u : 0u;
        } else {
            g_cfg.sentinelMode = 1u;
        }
    }

    uint32_t minSz = GetPrivateProfileIntW(L"HeapSentinel", L"MIN_SIZE", 16, g_cfg.iniPath);
    uint32_t maxSz = GetPrivateProfileIntW(L"HeapSentinel", L"MAX_SIZE", 64, g_cfg.iniPath);
    if (minSz < 1) minSz = 1;
    if (maxSz < minSz) maxSz = minSz;
    if (maxSz > 4096) maxSz = 4096;
    g_cfg.minSize = minSz;
    g_cfg.maxSize = maxSz;

    uint32_t slots = GetPrivateProfileIntW(L"HeapSentinel", L"QUARANTINE_SLOTS", 32768, g_cfg.iniPath);
    if (slots < 1024) slots = 1024;
    if (slots > 262144) slots = 262144;
    slots = (slots + 63u) & ~63u;
    g_cfg.quarantineSlots = slots;

    wchar_t poisonBuf[32] = {};
    GetPrivateProfileStringW(L"HeapSentinel", L"POISON_BYTE", L"0x5A", poisonBuf, 32, g_cfg.iniPath);
    g_cfg.poisonByte = static_cast<uint8_t>(ParseUintAuto(poisonBuf, 0x5A) & 0xFFu);

    uint32_t maxAlerts = GetPrivateProfileIntW(L"HeapSentinel", L"MAX_ALERTS", 64, g_cfg.iniPath);
    if (maxAlerts < 1) maxAlerts = 1;
    if (maxAlerts > 4096) maxAlerts = 4096;
    g_cfg.maxAlerts = maxAlerts;

    uint32_t maxLeak = GetPrivateProfileIntW(L"HeapSentinel", L"MAX_LEAKED_CORRUPT", 1024, g_cfg.iniPath);
    if (maxLeak > 65536) maxLeak = 65536;
    g_cfg.maxLeakedCorrupt = maxLeak;
}
