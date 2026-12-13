#pragma once
#include <windows.h>

namespace blackbox {

// Pre-allocates static buffers via VirtualAlloc and installs high-priority VEH handler.
bool Init();

// Removes VEH handler (only called on dynamic FreeLibrary, never on process exit).
void Shutdown();

} // namespace blackbox
