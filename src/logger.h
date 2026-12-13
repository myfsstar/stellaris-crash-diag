#pragma once
#include <windows.h>
#include <cstddef>

namespace diaglog {

// Opens/truncates the log file using native Win32 CreateFileW (zero heap alloc).
bool Init(const wchar_t* logPath);

// Thread-safe raw write + FlushFileBuffers (zero heap alloc).
void WriteRaw(const char* data, size_t len);

// Crash-safe write: tries to acquire log lock briefly, falls back to lockless WriteFile
// so a crashed/deadlocked holder never prevents flushing the crash blackbox.
void WriteRawCrashSafe(const char* data, size_t len);

// Closes handle safely.
void Shutdown();

bool IsReady();

} // namespace diaglog
