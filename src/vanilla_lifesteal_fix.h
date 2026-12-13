#pragma once
#include <windows.h>
#include <cstdint>

namespace lifestealfix {

// Installs null/sentinel-ship guard on vanilla Stellaris v4.6.2 (9281) ApplyLifesteal (RVA 0xBB5800).
// Prevents crash when a projectile/strike-craft/aura with a destroyed or missing attacker ship passes
// nullptr or the read-only g_NullShip sentinel (*[stellaris.exe+0x33587A8]) into ApplyLifesteal.
bool Init(uintptr_t exeBase);

// Logs total call & blocked null/sentinel ship stats safely (zero heap alloc).
void LogSummary();

// Disables hook on explicit FreeLibrary (NOT called during process termination when lpvReserved != nullptr).
void Shutdown();

} // namespace lifestealfix
