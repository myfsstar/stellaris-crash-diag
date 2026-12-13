#pragma once
#include <windows.h>

// Implemented in dllmain.cpp: returns true when initialization is complete (or skipped for non-stellaris.exe)
// so the proxy can switch permanently to the zero-overhead fast path.
extern "C" bool CrashDiag_TryInitOnce();

// Must be called from DllMain(DLL_PROCESS_ATTACH) ONLY to store self module handle (no LoadLibrary!).
void WininetProxy_SetSelfModule(HMODULE selfMod);

// Only called during dynamic FreeLibrary (lpvReserved == nullptr).
void WininetProxy_Shutdown();
