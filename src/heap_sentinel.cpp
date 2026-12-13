#include "heap_sentinel.h"
#include "config.h"
#include "buf_writer.h"
#include "logger.h"
#include "module_resolver.h"
#include "MinHook.h"
#include <intrin.h>
#include <cstring>

namespace sentinel {

// Verified RVAs for Stellaris v4.6.2 (9281) (TimeDateStamp=0x6B12A621, SizeOfImage=0x03A68000):
//   0x2220CDC: _free_base (test rcx,rcx; je +0x37 -> falls through to 0x2220CE1)
//   0x2220CE1: _free_base_nonnull (5B original: push rbx; sub rsp,20h; or TMT 5B E9 rel32 -> mi_free)
//   0x2217530: _msize_base (7B original or TMT 5B E9 rel32 -> mi_usable_size)
//   0x2223790: _realloc_base (5B original: mov [rsp+8],rbx; or TMT 5B E9 rel32 -> mi_realloc)
static constexpr uint32_t kExpectedTimestamp   = 0x6B12A621u;
static constexpr uint32_t kExpectedSizeOfImage = 0x03A68000u;

static constexpr uintptr_t kRvaFreeBaseNonnull = 0x2220CE1u;
static constexpr uintptr_t kRvaMsizeBase       = 0x2217530u;
static constexpr uintptr_t kRvaReallocBase     = 0x2223790u;

static constexpr uint32_t kNumShards = 64;

using FreeFn    = void(__cdecl*)(void* ptr);
using ReallocFn = void* (__cdecl*)(void* ptr, size_t newSize);
using MsizeFn   = size_t(__cdecl*)(void* ptr);

struct QuarantineEntry {
    void*    ptr;
    uint32_t size;
    uint32_t freeTid;
    uint16_t frameCount;
    uint16_t reserved;
    void*    frames[kMaxStackFrames];
};

struct alignas(64) Shard {
    SRWLOCK          lock;
    QuarantineEntry* entries;
    int32_t*         hashTable;
    uint32_t         slotCount;
    uint32_t         hashSize;
    uint32_t         hashMask;
    uint32_t         head;
};

static Shard     g_shards[kNumShards] = {};
static void*     g_poolMem = nullptr;
static size_t    g_poolMemBytes = 0;

static FreeFn    g_origFree = nullptr;
static ReallocFn g_origRealloc = nullptr;
static MsizeFn   g_msizeFn = nullptr;
static void*     g_freeTarget = nullptr;
static void*     g_reallocTarget = nullptr;

static DWORD     g_tlsReenter = TLS_OUT_OF_INDEXES;
static volatile LONG g_active = 0;
static volatile LONG g_alertCount = 0;
static volatile LONG g_doubleFreeCount = 0;
static volatile LONG g_uafWriteCount = 0;
static volatile LONG g_uafReallocCount = 0;
static volatile LONG g_leakedCorruptCount = 0;
static volatile LONG64 g_quarantinedTotal = 0;
static volatile LONG64 g_evictedCleanTotal = 0;

static inline uint32_t ShardIndexForPtr(void* p) {
    uintptr_t u = reinterpret_cast<uintptr_t>(p);
    return static_cast<uint32_t>(((u >> 6) ^ (u >> 12)) & (kNumShards - 1));
}

static inline uint32_t HashPtr(void* p, uint32_t mask) {
    uint64_t x = reinterpret_cast<uintptr_t>(p) >> 4;
    x ^= x >> 33;
    x *= 0xff51afd7ed558ccdULL;
    x ^= x >> 33;
    return static_cast<uint32_t>(x) & mask;
}

static int32_t FindInShardLocked(const Shard* s, void* ptr) {
    uint32_t mask = s->hashMask;
    uint32_t i = HashPtr(ptr, mask);
    for (;;) {
        int32_t slot = s->hashTable[i];
        if (slot < 0) return -1;
        if (s->entries[slot].ptr == ptr) return slot;
        i = (i + 1) & mask;
    }
}

static void InsertInShardLocked(Shard* s, void* ptr, int32_t slotIdx) {
    uint32_t mask = s->hashMask;
    uint32_t i = HashPtr(ptr, mask);
    for (;;) {
        if (s->hashTable[i] < 0) {
            s->hashTable[i] = slotIdx;
            return;
        }
        i = (i + 1) & mask;
    }
}

// Backward-shift deletion: zero tombstone degradation, strict O(1) lookup forever.
static void RemoveFromShardLocked(Shard* s, void* ptr) {
    uint32_t mask = s->hashMask;
    uint32_t i = HashPtr(ptr, mask);
    for (;;) {
        int32_t slot = s->hashTable[i];
        if (slot < 0) return;
        if (s->entries[slot].ptr == ptr) break;
        i = (i + 1) & mask;
    }
    uint32_t j = i;
    for (;;) {
        j = (j + 1) & mask;
        int32_t slot = s->hashTable[j];
        if (slot < 0) {
            s->hashTable[i] = -1;
            return;
        }
        uint32_t k = HashPtr(s->entries[slot].ptr, mask);
        bool canMove = (i <= j) ? (k <= i || k > j) : (k <= i && k > j);
        if (canMove) {
            s->hashTable[i] = slot;
            i = j;
        }
    }
}

static inline bool CheckPoisonClean(const uint8_t* mem, uint32_t sz, uint8_t poison,
                                    uint32_t* outFirstDiff, uint32_t* outLastDiff, uint32_t* outDiffBytes) {
    uint64_t pat64 = poison;
    pat64 |= pat64 << 8;
    pat64 |= pat64 << 16;
    pat64 |= pat64 << 32;

    uint32_t i = 0;
    bool dirty = false;
    while (i + 8 <= sz) {
        uint64_t v = 0;
        std::memcpy(&v, mem + i, 8);
        if (v != pat64) {
            dirty = true;
            break;
        }
        i += 8;
    }
    if (!dirty) {
        while (i < sz) {
            if (mem[i] != poison) {
                dirty = true;
                break;
            }
            ++i;
        }
    }
    if (!dirty) return true;

    uint32_t first = sz;
    uint32_t last = 0;
    uint32_t diffCnt = 0;
    for (uint32_t k = 0; k < sz; ++k) {
        if (mem[k] != poison) {
            if (first == sz) first = k;
            last = k;
            ++diffCnt;
        }
    }
    *outFirstDiff = first;
    *outLastDiff = last;
    *outDiffBytes = diffCnt;
    return false;
}

static uint32_t SafeCopySnapshot(const void* ptr, uint32_t sz, uint8_t* dst, uint32_t maxLen) {
    uint32_t n = (sz < maxLen) ? sz : maxLen;
    __try {
        std::memcpy(dst, ptr, n);
        return n;
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        return 0;
    }
}

static void FormatStack(BufWriter& w, void* const* frames, uint16_t count, const char* indent) {
    for (uint16_t i = 0; i < count; ++i) {
        w.PutStr(indent);
        w.PutStr("#");
        w.PutU64Pad(i, 2);
        w.PutStr(" ");
        modres::FormatAddress(w, reinterpret_cast<uint64_t>(frames[i]), true);
        w.PutStr("\r\n");
    }
}

static void LogDoubleFreeAlert(const QuarantineEntry& orig, bool concurrentRace,
                               DWORD curTid, void* const* curFrames, uint16_t curCount,
                               const uint8_t* snap, uint32_t snapLen) {
    LONG alertIdx = InterlockedIncrement(&g_alertCount);
    if (alertIdx > static_cast<LONG>(g_cfg.maxAlerts)) return;

    char buf[4096];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("\r\n========================================================================\r\n");
    w.PutStr("[DOUBLE-FREE DETECTED");
    if (concurrentRace) w.PutStr(" (CONCURRENT RACE)");
    w.PutStr("] alert=#");
    w.PutI64(alertIdx);
    w.PutStr(" time=");
    w.PutLocalTimeMs();
    w.PutStr("\r\n  ptr=");
    w.PutHex64(reinterpret_cast<uint64_t>(orig.ptr));
    w.PutStr(" size=");
    w.PutU64(orig.size);
    w.PutStr("B poison=0x");
    w.PutHexByte(g_cfg.poisonByte);
    w.PutStr(" action=SWALLOWED (kept quarantined, NOT passed to underlying free)\r\n");

    w.PutStr("  [1st Free");
    if (g_cfg.sentinelMode == 1 && orig.frameCount <= 1) {
        w.PutStr(" (lightweight retaddr; set SENTINEL_MODE=2 for full 10-frame alloc/free origin)");
    }
    w.PutStr("] tid=");
    w.PutU64(orig.freeTid);
    w.PutStr(" frames=");
    w.PutU64(orig.frameCount);
    w.PutStr("\r\n");
    FormatStack(w, orig.frames, orig.frameCount, "    ");

    w.PutStr("  [2nd Free (Double-Free)] tid=");
    w.PutU64(curTid);
    w.PutStr(" frames=");
    w.PutU64(curCount);
    w.PutStr("\r\n");
    FormatStack(w, curFrames, curCount, "    ");

    if (snapLen > 0) {
        w.PutStr("  [Block Memory Snapshot (");
        w.PutU64(snapLen);
        w.PutStr("B)]\r\n");
        w.PutHexDump(snap, snapLen, reinterpret_cast<uint64_t>(orig.ptr), "    ");
    }
    w.PutStr("========================================================================\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());
}

static void LogUafWriteAlert(const QuarantineEntry& orig, uint32_t firstDiff, uint32_t lastDiff,
                             uint32_t diffBytes, DWORD evictTid, bool leaked,
                             const uint8_t* snap, uint32_t snapLen) {
    LONG alertIdx = InterlockedIncrement(&g_alertCount);
    if (alertIdx > static_cast<LONG>(g_cfg.maxAlerts)) return;

    char buf[4096];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("\r\n========================================================================\r\n");
    w.PutStr("[UAF WRITE-AFTER-FREE DETECTED] alert=#");
    w.PutI64(alertIdx);
    w.PutStr(" time=");
    w.PutLocalTimeMs();
    w.PutStr("\r\n  ptr=");
    w.PutHex64(reinterpret_cast<uint64_t>(orig.ptr));
    w.PutStr(" size=");
    w.PutU64(orig.size);
    w.PutStr("B expected_poison=0x");
    w.PutHexByte(g_cfg.poisonByte);
    w.PutStr(" modified_bytes=");
    w.PutU64(diffBytes);
    w.PutStr(" first_diff_off=+0x");
    w.PutHexCompact(firstDiff, false);
    w.PutStr(" last_diff_off=+0x");
    w.PutHexCompact(lastDiff, false);
    w.PutStr("\r\n  evict_tid=");
    w.PutU64(evictTid);
    w.PutStr(" action=");
    w.PutStr(leaked ? "INTENTIONALLY LEAKED (prevent heap corruption)" : "FREED (leak cap reached)");
    w.PutStr("\r\n");

    w.PutStr("  [Original Free Stack");
    if (g_cfg.sentinelMode == 1 && orig.frameCount <= 1) {
        w.PutStr(" (lightweight retaddr; set SENTINEL_MODE=2 for full 10-frame origin)");
    }
    w.PutStr("] free_tid=");
    w.PutU64(orig.freeTid);
    w.PutStr(" frames=");
    w.PutU64(orig.frameCount);
    w.PutStr("\r\n");
    FormatStack(w, orig.frames, orig.frameCount, "    ");

    if (snapLen > 0) {
        w.PutStr("  [Corrupted Block Contents (");
        w.PutU64(snapLen);
        w.PutStr("B, poison=0x");
        w.PutHexByte(g_cfg.poisonByte);
        w.PutStr(")]\r\n");
        w.PutHexDump(snap, snapLen, reinterpret_cast<uint64_t>(orig.ptr), "    ");

        // Also highlight modified byte offsets directly
        w.PutStr("  [Modified Offsets] ");
        uint32_t shown = 0;
        for (uint32_t k = 0; k < snapLen && shown < 16; ++k) {
            if (snap[k] != g_cfg.poisonByte) {
                if (shown > 0) w.PutStr(", ");
                w.PutStr("+0x");
                w.PutHexCompact(k, false);
                w.PutStr("=0x");
                w.PutHexByte(snap[k]);
                ++shown;
            }
        }
        if (diffBytes > shown) {
            w.PutStr(" ... (+");
            w.PutU64(diffBytes - shown);
            w.PutStr(" more)");
        }
        w.PutStr("\r\n");
    }
    w.PutStr("========================================================================\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());
}

static void LogUafReallocAlert(const QuarantineEntry& orig, size_t newSize,
                               DWORD curTid, void* const* curFrames, uint16_t curCount,
                               const uint8_t* snap, uint32_t snapLen) {
    LONG alertIdx = InterlockedIncrement(&g_alertCount);
    if (alertIdx > static_cast<LONG>(g_cfg.maxAlerts)) return;

    char buf[4096];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("\r\n========================================================================\r\n");
    w.PutStr("[UAF REALLOC ON FREED BLOCK] alert=#");
    w.PutI64(alertIdx);
    w.PutStr(" time=");
    w.PutLocalTimeMs();
    w.PutStr("\r\n  ptr=");
    w.PutHex64(reinterpret_cast<uint64_t>(orig.ptr));
    w.PutStr(" orig_size=");
    w.PutU64(orig.size);
    w.PutStr("B requested_new_size=");
    w.PutU64(newSize);
    w.PutStr("B action=LEAKED_OLD + ALLOC_FRESH\r\n");

    w.PutStr("  [Original Free Stack");
    if (g_cfg.sentinelMode == 1 && orig.frameCount <= 1) {
        w.PutStr(" (lightweight retaddr; set SENTINEL_MODE=2 for full 10-frame origin)");
    }
    w.PutStr("] free_tid=");
    w.PutU64(orig.freeTid);
    w.PutStr(" frames=");
    w.PutU64(orig.frameCount);
    w.PutStr("\r\n");
    FormatStack(w, orig.frames, orig.frameCount, "    ");

    w.PutStr("  [Realloc Call Stack] tid=");
    w.PutU64(curTid);
    w.PutStr(" frames=");
    w.PutU64(curCount);
    w.PutStr("\r\n");
    FormatStack(w, curFrames, curCount, "    ");

    if (snapLen > 0) {
        w.PutStr("  [Block Memory Snapshot (");
        w.PutU64(snapLen);
        w.PutStr("B)]\r\n");
        w.PutHexDump(snap, snapLen, reinterpret_cast<uint64_t>(orig.ptr), "    ");
    }
    w.PutStr("========================================================================\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());
}

static size_t SafeMsize(void* ptr) {
    __try {
        return g_msizeFn(ptr);
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        return static_cast<size_t>(-1);
    }
}

static void __cdecl DetourFreeBaseNonnull(void* ptr) {
    if (!ptr) return;
    if (!g_active) {
        g_origFree(ptr);
        return;
    }

    // Per-thread reentrancy guard (pure TEB TLS, zero allocation)
    if (g_tlsReenter != TLS_OUT_OF_INDEXES) {
        if (TlsGetValue(g_tlsReenter) != nullptr) {
            g_origFree(ptr);
            return;
        }
        TlsSetValue(g_tlsReenter, reinterpret_cast<LPVOID>(1));
    }

    Shard* shard = &g_shards[ShardIndexForPtr(ptr)];

    // Step 1: Fast O(1) Double-Free check
    bool isDoubleFree = false;
    QuarantineEntry dfOrig = {};
    uint8_t dfSnap[64] = {};
    uint32_t dfSnapLen = 0;

    AcquireSRWLockExclusive(&shard->lock);
    int32_t existing = FindInShardLocked(shard, ptr);
    if (existing >= 0) {
        isDoubleFree = true;
        dfOrig = shard->entries[existing];
        dfSnapLen = SafeCopySnapshot(ptr, dfOrig.size, dfSnap, sizeof(dfSnap));
    }
    ReleaseSRWLockExclusive(&shard->lock);

    if (isDoubleFree) {
        InterlockedIncrement(&g_doubleFreeCount);
        void* curFrames[kMaxStackFrames] = {};
        USHORT curCount = RtlCaptureStackBackTrace(1, kMaxStackFrames, curFrames, nullptr);
        LogDoubleFreeAlert(dfOrig, false, GetCurrentThreadId(), curFrames, curCount, dfSnap, dfSnapLen);
        // Swallow duplicate free!
        if (g_tlsReenter != TLS_OUT_OF_INDEXES) TlsSetValue(g_tlsReenter, nullptr);
        return;
    }

    // Step 2: Query usable block size via _msize_base (works with both TMT mimalloc and vanilla CRT heap)
    size_t sz = SafeMsize(ptr);
    if (sz == static_cast<size_t>(-1) || sz < g_cfg.minSize || sz > g_cfg.maxSize) {
        g_origFree(ptr);
        if (g_tlsReenter != TLS_OUT_OF_INDEXES) TlsSetValue(g_tlsReenter, nullptr);
        return;
    }

    // Step 3: Capture caller origin outside shard lock
    //   Mode 1 (LIGHTWEIGHT_SHIELD): zero-overhead _ReturnAddress() (skips ~2000ns stack walk -> ~40ns total)
    //   Mode 2 (DEEP_FORENSICS):     full 10-frame RtlCaptureStackBackTrace on every free
    void* newFrames[kMaxStackFrames] = {};
    USHORT newFrameCount = 0;
    if (g_cfg.sentinelMode >= 2) {
        newFrameCount = RtlCaptureStackBackTrace(1, kMaxStackFrames, newFrames, nullptr);
    } else {
        newFrames[0] = _ReturnAddress();
        newFrameCount = 1;
    }
    DWORD curTid = GetCurrentThreadId();
    uint8_t poison = g_cfg.poisonByte;

    // Step 4: Insert into shard ring, evicting & verifying oldest entry if slot occupied
    bool concurrentDf = false;
    bool hasEvict = false;
    bool evictDirty = false;
    uint32_t firstDiff = 0, lastDiff = 0, diffBytes = 0;
    QuarantineEntry evictOrig = {};
    uint8_t evictSnap[64] = {};
    uint32_t evictSnapLen = 0;

    AcquireSRWLockExclusive(&shard->lock);
    int32_t existing2 = FindInShardLocked(shard, ptr);
    if (existing2 >= 0) {
        concurrentDf = true;
        dfOrig = shard->entries[existing2];
        dfSnapLen = SafeCopySnapshot(ptr, dfOrig.size, dfSnap, sizeof(dfSnap));
    } else {
        uint32_t slotIdx = shard->head;
        shard->head = (slotIdx + 1) % shard->slotCount;

        if (shard->entries[slotIdx].ptr != nullptr) {
            hasEvict = true;
            evictOrig = shard->entries[slotIdx];
            RemoveFromShardLocked(shard, evictOrig.ptr);
            shard->entries[slotIdx].ptr = nullptr;

            // Verify poison integrity while holding shard lock
            __try {
                bool clean = CheckPoisonClean(
                    reinterpret_cast<const uint8_t*>(evictOrig.ptr),
                    evictOrig.size,
                    poison,
                    &firstDiff,
                    &lastDiff,
                    &diffBytes
                );
                if (!clean) {
                    evictDirty = true;
                    evictSnapLen = (evictOrig.size < sizeof(evictSnap)) ? evictOrig.size : sizeof(evictSnap);
                    std::memcpy(evictSnap, evictOrig.ptr, evictSnapLen);
                }
            } __except (EXCEPTION_EXECUTE_HANDLER) {
                evictDirty = true;
                diffBytes = evictOrig.size;
            }
        }

        // Poison the newly freed block and store metadata
        __try {
            std::memset(ptr, poison, sz);
        } __except (EXCEPTION_EXECUTE_HANDLER) {
            // Unwritable pointer: leave slot empty
            ReleaseSRWLockExclusive(&shard->lock);
            if (g_tlsReenter != TLS_OUT_OF_INDEXES) TlsSetValue(g_tlsReenter, nullptr);
            return;
        }

        QuarantineEntry& dst = shard->entries[slotIdx];
        dst.ptr = ptr;
        dst.size = static_cast<uint32_t>(sz);
        dst.freeTid = curTid;
        dst.frameCount = newFrameCount;
        dst.reserved = 0;
        for (USHORT f = 0; f < newFrameCount; ++f) dst.frames[f] = newFrames[f];
        for (uint32_t f = newFrameCount; f < kMaxStackFrames; ++f) dst.frames[f] = nullptr;

        InsertInShardLocked(shard, ptr, static_cast<int32_t>(slotIdx));
    }
    ReleaseSRWLockExclusive(&shard->lock);

    if (concurrentDf) {
        InterlockedIncrement(&g_doubleFreeCount);
        // In lightweight mode, capture full 10-frame stack only on the alert cold path
        if (g_cfg.sentinelMode < 2) {
            newFrameCount = RtlCaptureStackBackTrace(1, kMaxStackFrames, newFrames, nullptr);
        }
        LogDoubleFreeAlert(dfOrig, true, curTid, newFrames, newFrameCount, dfSnap, dfSnapLen);
        if (g_tlsReenter != TLS_OUT_OF_INDEXES) TlsSetValue(g_tlsReenter, nullptr);
        return;
    }

    InterlockedIncrement64(&g_quarantinedTotal);

    // Step 5: Handle evicted block completely outside shard lock
    if (hasEvict) {
        if (evictDirty) {
            InterlockedIncrement(&g_uafWriteCount);
            LONG leakedNum = InterlockedIncrement(&g_leakedCorruptCount);
            bool keepLeaked = (leakedNum <= static_cast<LONG>(g_cfg.maxLeakedCorrupt));
            LogUafWriteAlert(evictOrig, firstDiff, lastDiff, diffBytes, curTid, keepLeaked, evictSnap, evictSnapLen);
            if (!keepLeaked) {
                g_origFree(evictOrig.ptr);
            }
        } else {
            InterlockedIncrement64(&g_evictedCleanTotal);
            g_origFree(evictOrig.ptr);
        }
    }

    if (g_tlsReenter != TLS_OUT_OF_INDEXES) TlsSetValue(g_tlsReenter, nullptr);
}

static void* __cdecl DetourReallocBase(void* ptr, size_t newSize) {
    if (!ptr || !g_active) {
        return g_origRealloc(ptr, newSize);
    }

    if (g_tlsReenter != TLS_OUT_OF_INDEXES) {
        if (TlsGetValue(g_tlsReenter) != nullptr) {
            return g_origRealloc(ptr, newSize);
        }
        TlsSetValue(g_tlsReenter, reinterpret_cast<LPVOID>(1));
    }

    Shard* shard = &g_shards[ShardIndexForPtr(ptr)];
    bool foundInQuarantine = false;
    QuarantineEntry orig = {};
    uint8_t snap[64] = {};
    uint32_t snapLen = 0;

    AcquireSRWLockExclusive(&shard->lock);
    int32_t slot = FindInShardLocked(shard, ptr);
    if (slot >= 0) {
        foundInQuarantine = true;
        orig = shard->entries[slot];
        snapLen = SafeCopySnapshot(ptr, orig.size, snap, sizeof(snap));
        // Remove from quarantine & leak the corrupted old block so we never pass a freed block to orig_realloc
        RemoveFromShardLocked(shard, ptr);
        shard->entries[slot].ptr = nullptr;
    }
    ReleaseSRWLockExclusive(&shard->lock);

    if (foundInQuarantine) {
        InterlockedIncrement(&g_uafReallocCount);
        InterlockedIncrement(&g_leakedCorruptCount);
        void* curFrames[kMaxStackFrames] = {};
        USHORT curCount = RtlCaptureStackBackTrace(1, kMaxStackFrames, curFrames, nullptr);
        LogUafReallocAlert(orig, newSize, GetCurrentThreadId(), curFrames, curCount, snap, snapLen);

        void* fresh = (newSize > 0) ? g_origRealloc(nullptr, newSize) : nullptr;
        if (g_tlsReenter != TLS_OUT_OF_INDEXES) TlsSetValue(g_tlsReenter, nullptr);
        return fresh;
    }

    // Clear reentrancy flag before calling g_origRealloc so realloc(ptr, 0) -> _free_base(ptr) works cleanly if vanilla CRT
    if (g_tlsReenter != TLS_OUT_OF_INDEXES) TlsSetValue(g_tlsReenter, nullptr);
    return g_origRealloc(ptr, newSize);
}

bool VerifyTargetBinary(uintptr_t exeBase, uint32_t* outTimestamp, uint32_t* outSizeOfImage) {
    __try {
        const auto* dos = reinterpret_cast<const IMAGE_DOS_HEADER*>(exeBase);
        if (dos->e_magic != IMAGE_DOS_SIGNATURE) return false;
        const auto* nt = reinterpret_cast<const IMAGE_NT_HEADERS64*>(exeBase + dos->e_lfanew);
        if (nt->Signature != IMAGE_NT_SIGNATURE) return false;
        uint32_t ts = nt->FileHeader.TimeDateStamp;
        uint32_t sz = nt->OptionalHeader.SizeOfImage;
        if (outTimestamp) *outTimestamp = ts;
        if (outSizeOfImage) *outSizeOfImage = sz;
        return (ts == kExpectedTimestamp && sz == kExpectedSizeOfImage);
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        return false;
    }
}

static uint32_t NextPow2(uint32_t v) {
    uint32_t p = 1;
    while (p < v && p < (1u << 24)) p <<= 1;
    return p;
}

bool Init(uintptr_t exeBase) {
    uint32_t ts = 0, imgSz = 0;
    if (!VerifyTargetBinary(exeBase, &ts, &imgSz)) {
        char buf[512];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[SENTINEL] SKIPPED: binary mismatch! got TimeDateStamp=");
        w.PutHex32(ts);
        w.PutStr(" SizeOfImage=");
        w.PutHex32(imgSz);
        w.PutStr(" (expected 0x6B12A621 / 0x03A68000). Running in Blackbox-only mode.\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    uint32_t slotsPerShard = g_cfg.quarantineSlots / kNumShards;
    uint32_t hashSize = NextPow2(slotsPerShard * 2);

    size_t entriesBytes = static_cast<size_t>(kNumShards) * slotsPerShard * sizeof(QuarantineEntry);
    size_t hashBytes    = static_cast<size_t>(kNumShards) * hashSize * sizeof(int32_t);
    size_t totalBytes   = ((entriesBytes + hashBytes + 4095) & ~static_cast<size_t>(4095));

    g_poolMem = VirtualAlloc(nullptr, totalBytes, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE);
    if (!g_poolMem) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[SENTINEL] ERROR: VirtualAlloc failed for quarantine pool bytes=");
        w.PutU64(totalBytes);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }
    g_poolMemBytes = totalBytes;

    auto* baseEntries = reinterpret_cast<QuarantineEntry*>(g_poolMem);
    auto* baseHashes  = reinterpret_cast<int32_t*>(reinterpret_cast<uint8_t*>(g_poolMem) + entriesBytes);

    for (uint32_t s = 0; s < kNumShards; ++s) {
        InitializeSRWLock(&g_shards[s].lock);
        g_shards[s].entries   = baseEntries + static_cast<size_t>(s) * slotsPerShard;
        g_shards[s].hashTable = baseHashes  + static_cast<size_t>(s) * hashSize;
        g_shards[s].slotCount = slotsPerShard;
        g_shards[s].hashSize  = hashSize;
        g_shards[s].hashMask  = hashSize - 1;
        g_shards[s].head      = 0;
        for (uint32_t h = 0; h < hashSize; ++h) {
            g_shards[s].hashTable[h] = -1;
        }
    }

    g_tlsReenter = TlsAlloc();
    g_msizeFn      = reinterpret_cast<MsizeFn>(exeBase + kRvaMsizeBase);
    g_freeTarget   = reinterpret_cast<void*>(exeBase + kRvaFreeBaseNonnull);
    g_reallocTarget = reinterpret_cast<void*>(exeBase + kRvaReallocBase);

    // Inspect first bytes at targets to detect TMT coexistence (0xE9 rel32)
    uint8_t freeOp = *reinterpret_cast<const uint8_t*>(g_freeTarget);
    uint8_t reallocOp = *reinterpret_cast<const uint8_t*>(g_reallocTarget);
    uint8_t msizeOp = *reinterpret_cast<const uint8_t*>(exeBase + kRvaMsizeBase);

    MH_STATUS st = MH_Initialize();
    if (st != MH_OK && st != MH_ERROR_ALREADY_INITIALIZED) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[SENTINEL] ERROR: MH_Initialize failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    st = MH_CreateHook(g_freeTarget, reinterpret_cast<LPVOID>(&DetourFreeBaseNonnull), reinterpret_cast<LPVOID*>(&g_origFree));
    if (st != MH_OK) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[SENTINEL] ERROR: MH_CreateHook(_free_base_nonnull) failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    st = MH_CreateHook(g_reallocTarget, reinterpret_cast<LPVOID>(&DetourReallocBase), reinterpret_cast<LPVOID*>(&g_origRealloc));
    if (st != MH_OK) {
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[SENTINEL] ERROR: MH_CreateHook(_realloc_base) failed status=");
        w.PutI64(st);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        MH_RemoveHook(g_freeTarget);
        return false;
    }

    InterlockedExchange(&g_active, 1);

    st = MH_EnableHook(g_freeTarget);
    MH_STATUS st2 = MH_EnableHook(g_reallocTarget);
    if (st != MH_OK || st2 != MH_OK) {
        InterlockedExchange(&g_active, 0);
        char buf[256];
        BufWriter w(buf, sizeof(buf));
        w.PutStr("[SENTINEL] ERROR: MH_EnableHook failed free=");
        w.PutI64(st);
        w.PutStr(" realloc=");
        w.PutI64(st2);
        w.PutStr("\r\n");
        diaglog::WriteRaw(w.Data(), w.Size());
        return false;
    }

    char buf[768];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("[SENTINEL] ACTIVE | mode=");
    w.PutU64(g_cfg.sentinelMode);
    w.PutStr(g_cfg.sentinelMode >= 2 ? " (DEEP_FORENSICS 10f)" : " (LIGHTWEIGHT_SHIELD 1f)");
    if (g_cfg.sentinelModeFromLegacy) w.PutStr(" [from legacy ENABLE_HEAP_SENTINEL]");
    w.PutStr(" | range=[");
    w.PutU64(g_cfg.minSize);
    w.PutStr("..");
    w.PutU64(g_cfg.maxSize);
    w.PutStr("]B | slots=");
    w.PutU64(g_cfg.quarantineSlots);
    w.PutStr(" (64x");
    w.PutU64(slotsPerShard);
    w.PutStr(", hash=");
    w.PutU64(hashSize);
    w.PutStr(", pool=");
    w.PutU64(totalBytes / 1024);
    w.PutStr("KB) | poison=0x");
    w.PutHexByte(g_cfg.poisonByte);
    w.PutStr(" | max_alerts=");
    w.PutU64(g_cfg.maxAlerts);
    w.PutStr("\r\n[SENTINEL] HOOKS  | _free_base_nonnull=");
    w.PutHex64(reinterpret_cast<uint64_t>(g_freeTarget));
    w.PutStr(" (pre_op=0x");
    w.PutHexByte(freeOp);
    w.PutStr(freeOp == 0xE9 ? " TMT-chained" : " vanilla");
    w.PutStr(") | _realloc_base=");
    w.PutHex64(reinterpret_cast<uint64_t>(g_reallocTarget));
    w.PutStr(" (pre_op=0x");
    w.PutHexByte(reallocOp);
    w.PutStr(reallocOp == 0xE9 ? " TMT-chained" : " vanilla");
    w.PutStr(") | _msize_base pre_op=0x");
    w.PutHexByte(msizeOp);
    w.PutStr("\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());
    return true;
}

void LogSummary() {
    if (!g_poolMem) return;
    char buf[512];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("[SENTINEL] SUMMARY time=");
    w.PutLocalTimeMs();
    w.PutStr(" quarantined=");
    w.PutI64(g_quarantinedTotal);
    w.PutStr(" evicted_clean=");
    w.PutI64(g_evictedCleanTotal);
    w.PutStr(" double_free=");
    w.PutI64(g_doubleFreeCount);
    w.PutStr(" uaf_write=");
    w.PutI64(g_uafWriteCount);
    w.PutStr(" uaf_realloc=");
    w.PutI64(g_uafReallocCount);
    w.PutStr(" leaked_corrupt=");
    w.PutI64(g_leakedCorruptCount);
    w.PutStr("\r\n");
    diaglog::WriteRawCrashSafe(w.Data(), w.Size());
}

void Shutdown() {
    if (InterlockedExchange(&g_active, 0) != 0) {
        if (g_freeTarget) {
            MH_DisableHook(g_freeTarget);
            MH_RemoveHook(g_freeTarget);
        }
        if (g_reallocTarget) {
            MH_DisableHook(g_reallocTarget);
            MH_RemoveHook(g_reallocTarget);
        }
    }
    if (g_tlsReenter != TLS_OUT_OF_INDEXES) {
        TlsFree(g_tlsReenter);
        g_tlsReenter = TLS_OUT_OF_INDEXES;
    }
    if (g_poolMem) {
        VirtualFree(g_poolMem, 0, MEM_RELEASE);
        g_poolMem = nullptr;
    }
}

bool FindContainingNoLock(uint64_t addr, QuarantineMatch* outMatch) {
    if (!g_poolMem || addr < 0x10000ULL || addr >= 0x00007FFFFFFF0000ULL) return false;
    __try {
        for (uint32_t s = 0; s < kNumShards; ++s) {
            const QuarantineEntry* entries = g_shards[s].entries;
            uint32_t cnt = g_shards[s].slotCount;
            if (!entries) continue;
            for (uint32_t i = 0; i < cnt; ++i) {
                uint64_t p = reinterpret_cast<uint64_t>(entries[i].ptr);
                if (p == 0) continue;
                uint32_t sz = entries[i].size;
                if (addr >= p && addr < p + sz) {
                    if (outMatch) {
                        outMatch->blockPtr = entries[i].ptr;
                        outMatch->blockSize = sz;
                        outMatch->freeTid = entries[i].freeTid;
                        outMatch->frameCount = entries[i].frameCount;
                        for (uint32_t f = 0; f < kMaxStackFrames; ++f) {
                            outMatch->frames[f] = entries[i].frames[f];
                        }
                    }
                    return true;
                }
            }
        }
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        return false;
    }
    return false;
}

} // namespace sentinel
