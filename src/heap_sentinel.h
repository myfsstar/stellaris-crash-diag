#pragma once
#include <windows.h>
#include <cstdint>

namespace sentinel {

static constexpr uint32_t kMaxStackFrames = 10;

struct QuarantineMatch {
    void*    blockPtr;
    uint32_t blockSize;
    uint32_t freeTid;
    uint16_t frameCount;
    void*    frames[kMaxStackFrames];
};

// Verifies stellaris.exe PE header matches v4.6.2 (9281) (TimeDateStamp=0x6b12a621, SizeOfImage=0x03a68000).
bool VerifyTargetBinary(uintptr_t exeBase, uint32_t* outTimestamp = nullptr, uint32_t* outSizeOfImage = nullptr);

// Allocates quarantine pool via VirtualAlloc and installs MinHook detours on _free_base_nonnull and _realloc_base.
bool Init(uintptr_t exeBase);

// Logs summary stats safely (zero heap alloc).
void LogSummary();

// Teardown for dynamic FreeLibrary (NOT called during process termination when lpvReserved != nullptr).
void Shutdown();

// Lockless read-only search for crash blackbox: checks if `addr` lies inside any quarantined block [ptr, ptr+size).
bool FindContainingNoLock(uint64_t addr, QuarantineMatch* outMatch);

} // namespace sentinel
