#pragma once
#include <windows.h>
#include <cstdint>

struct DiagConfig {
    wchar_t iniPath[MAX_PATH];
    wchar_t logPath[MAX_PATH];
    wchar_t gameLogsDir[MAX_PATH];

    bool     enableBlackbox;
    uint32_t tailLogBytes;

    bool     enableVanillaRaceFix;
    bool     enableVanillaLifestealFix;

    // 0 = disabled, 1 = lightweight shield (default), 2 = deep forensics (10-frame stack on every free)
    uint32_t sentinelMode;
    bool     sentinelModeFromLegacy;
    uint32_t minSize;
    uint32_t maxSize;
    uint32_t quarantineSlots;
    uint8_t  poisonByte;
    uint32_t maxAlerts;
    uint32_t maxLeakedCorrupt;
};

extern DiagConfig g_cfg;

void Config_Load(const wchar_t* dllDir);
