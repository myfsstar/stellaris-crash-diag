#pragma once
#include <windows.h>
#include <cstdint>
#include "buf_writer.h"

namespace modres {

// Captures a static zero-heap snapshot of currently loaded modules.
void RefreshSnapshot();

// Formats an address as "module.dll+0xRVA" (or "0xADDR [non-image]" if not in an image).
// Strictly zero-heap-allocation and crash-safe (prefers lockless snapshot, falls back to VirtualQuery).
void FormatAddress(BufWriter& w, uint64_t addr, bool includeRawHex = true);

// Returns true if addr falls inside a known loaded image module.
bool IsInImage(uint64_t addr);

// Returns exe [base, base + sizeOfImage) captured at init.
void GetMainExeRange(uint64_t* outBase, uint64_t* outEnd);

} // namespace modres
