#pragma once
#include <windows.h>
#include <cstdint>

namespace racefix {

// Installs thread-safety patch on vanilla Stellaris v4.6.2 (9281) CModifierNode::GetModifierDesc (RVA 0x344DF0).
// Prevents concurrent Double-Free & UAF on IModifierSource::m_CachedName across all 17 IModifierSource subclasses.
bool Init(uintptr_t exeBase);

// Logs total call & contention interception stats safely (zero heap alloc).
void LogSummary();

// Disables hook on explicit FreeLibrary (NOT called during process termination when lpvReserved != nullptr).
void Shutdown();

} // namespace racefix
