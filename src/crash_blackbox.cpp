#include "crash_blackbox.h"
#include "config.h"
#include "buf_writer.h"
#include "logger.h"
#include "module_resolver.h"
#include "heap_sentinel.h"
#include "vanilla_race_fix.h"
#include "vanilla_lifesteal_fix.h"
#include <cstring>

namespace blackbox {

static constexpr size_t kReportBufBytes = 128 * 1024;
static constexpr size_t kTailBufBytes   = 8 * 1024;
static constexpr int    kMaxFrames      = 48;

static PVOID  g_vehHandle = nullptr;
static char*  g_reportBuf = nullptr;
static char*  g_tailBuf   = nullptr;

static volatile LONG g_primaryClaimed = 0;
static volatile LONG g_secondaryCount = 0;

static const char* ExceptionCodeName(DWORD code) {
    switch (code) {
        case EXCEPTION_ACCESS_VIOLATION:     return "EXCEPTION_ACCESS_VIOLATION";
        case STATUS_HEAP_CORRUPTION:         return "STATUS_HEAP_CORRUPTION";
        case STATUS_STACK_BUFFER_OVERRUN:    return "STATUS_STACK_BUFFER_OVERRUN";
        case EXCEPTION_ILLEGAL_INSTRUCTION:  return "EXCEPTION_ILLEGAL_INSTRUCTION";
        case EXCEPTION_INT_DIVIDE_BY_ZERO:   return "EXCEPTION_INT_DIVIDE_BY_ZERO";
        case EXCEPTION_STACK_OVERFLOW:       return "EXCEPTION_STACK_OVERFLOW";
        default:                             return "FATAL_EXCEPTION";
    }
}

static bool IsFatalException(DWORD code) {
    switch (code) {
        case EXCEPTION_ACCESS_VIOLATION:     // 0xC0000005
        case STATUS_HEAP_CORRUPTION:         // 0xC0000374
        case STATUS_STACK_BUFFER_OVERRUN:    // 0xC0000409
        case EXCEPTION_ILLEGAL_INSTRUCTION:  // 0xC000001D
        case EXCEPTION_INT_DIVIDE_BY_ZERO:   // 0xC0000094
        case EXCEPTION_STACK_OVERFLOW:       // 0xC00000FD
            return true;
        default:
            return false;
    }
}

static const char* AccessTypeName(ULONG_PTR info0) {
    switch (info0) {
        case 0: return "READ";
        case 1: return "WRITE";
        case 8: return "DEP_EXEC";
        default: return "UNKNOWN";
    }
}

static bool IsReadableUserMem(uint64_t addr) {
    if (addr < 0x10000ULL || addr >= 0x00007FFFFFFF0000ULL) return false;
    MEMORY_BASIC_INFORMATION mbi = {};
    if (VirtualQuery(reinterpret_cast<LPCVOID>(addr), &mbi, sizeof(mbi)) == 0) return false;
    if (mbi.State != MEM_COMMIT) return false;
    DWORD prot = mbi.Protect;
    if (prot & (PAGE_NOACCESS | PAGE_GUARD)) return false;
    DWORD baseProt = prot & 0xFF;
    return (baseProt == PAGE_READONLY ||
            baseProt == PAGE_READWRITE ||
            baseProt == PAGE_WRITECOPY ||
            baseProt == PAGE_EXECUTE_READ ||
            baseProt == PAGE_EXECUTE_READWRITE ||
            baseProt == PAGE_EXECUTE_WRITECOPY);
}

static size_t SafeReadBytes(uint64_t addr, uint8_t* dst, size_t want) {
    if (!IsReadableUserMem(addr)) return 0;
    size_t copied = 0;
    __try {
        // Check page boundary carefully so we don't cross into an unreadable/guard page
        for (size_t i = 0; i < want; ++i) {
            uint64_t cur = addr + i;
            if ((cur & 0xFFFu) == 0 && i > 0) {
                if (!IsReadableUserMem(cur)) break;
            }
            dst[i] = *reinterpret_cast<const volatile uint8_t*>(cur);
            ++copied;
        }
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        return copied;
    }
    return copied;
}

static void DumpRegisterLine(BufWriter& w, const char* name, uint64_t val) {
    w.PutStr("  ");
    w.PutStr(name);
    w.PutStr(" = ");
    w.PutHex64(val);
    w.PutStr("  bytes=");
    w.PutRegBytesPreview(val);
    if (val >= 0x10000ULL && val < 0x00007FFFFFFF0000ULL && modres::IsInImage(val)) {
        w.PutStr("  (");
        modres::FormatAddress(w, val, false);
        w.PutStr(")");
    }
    // Highlight poison pattern (e.g. 0x5A5A5A5A5A5A5A5A)
    uint64_t p64 = g_cfg.poisonByte;
    p64 |= p64 << 8; p64 |= p64 << 16; p64 |= p64 << 32;
    if (val == p64 || static_cast<uint32_t>(val) == static_cast<uint32_t>(p64)) {
        w.PutStr("  <-- POISON PATTERN!");
    }
    w.PutStr("\r\n");
}

static void DumpUnwoundStack(BufWriter& w, const CONTEXT* srcCtx) {
    w.PutStr("\r\n--- CALL STACK (RtlVirtualUnwind, up to 48 frames) ---\r\n");
    if (!srcCtx) {
        w.PutStr("  (ContextRecord is null)\r\n");
        return;
    }

    CONTEXT ctx;
    std::memcpy(&ctx, srcCtx, sizeof(CONTEXT));

    __try {
        for (int frame = 0; frame < kMaxFrames; ++frame) {
            uint64_t rip = ctx.Rip;
            if (rip == 0) break;

            w.PutStr("  #");
            w.PutU64Pad(static_cast<uint64_t>(frame), 2);
            w.PutStr(" ");
            modres::FormatAddress(w, rip, true);
            w.PutStr("  (RSP=");
            w.PutHex64(ctx.Rsp);
            w.PutStr(")\r\n");

            DWORD64 imageBase = 0;
            PRUNTIME_FUNCTION funcEntry = RtlLookupFunctionEntry(rip, &imageBase, nullptr);
            if (funcEntry) {
                PVOID handlerData = nullptr;
                DWORD64 establisherFrame = 0;
                RtlVirtualUnwind(
                    UNW_FLAG_NHANDLER,
                    imageBase,
                    rip,
                    funcEntry,
                    &ctx,
                    &handlerData,
                    &establisherFrame,
                    nullptr
                );
            } else {
                // Leaf function fallback: return address at [RSP]
                if (!IsReadableUserMem(ctx.Rsp)) break;
                uint64_t nextRip = *reinterpret_cast<const uint64_t*>(ctx.Rsp);
                ctx.Rip = nextRip;
                ctx.Rsp += 8;
            }
        }
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        w.PutStr("  <unwind interrupted by memory fault>\r\n");
    }
}

static void DumpQuarantineHint(BufWriter& w, const char* label, uint64_t addr) {
    sentinel::QuarantineMatch m = {};
    if (!sentinel::FindContainingNoLock(addr, &m)) return;

    w.PutStr("  [QUARANTINE HIT] ");
    w.PutStr(label);
    w.PutStr("=");
    w.PutHex64(addr);
    w.PutStr(" lies inside freed block ");
    w.PutHex64(reinterpret_cast<uint64_t>(m.blockPtr));
    w.PutStr(" (+0x");
    w.PutHexCompact(addr - reinterpret_cast<uint64_t>(m.blockPtr), false);
    w.PutStr(" / size=");
    w.PutU64(m.blockSize);
    w.PutStr("B) freed by tid=");
    w.PutU64(m.freeTid);
    w.PutStr(":\r\n");
    for (uint16_t i = 0; i < m.frameCount; ++i) {
        w.PutStr("    #");
        w.PutU64Pad(i, 2);
        w.PutStr(" ");
        modres::FormatAddress(w, reinterpret_cast<uint64_t>(m.frames[i]), true);
        w.PutStr("\r\n");
    }
}

static void DumpRegisterMemoryPreviews(BufWriter& w, const CONTEXT* c) {
    w.PutStr("\r\n--- REGISTER POINTER MEMORY PREVIEWS (64B each, SEH-protected) ---\r\n");
    if (!c) return;

    struct RegPair { const char* name; uint64_t val; };
    RegPair regs[16] = {
        {"RAX", c->Rax}, {"RBX", c->Rbx}, {"RCX", c->Rcx}, {"RDX", c->Rdx},
        {"RSI", c->Rsi}, {"RDI", c->Rdi}, {"RBP", c->Rbp}, {"RSP", c->Rsp},
        {"R8 ", c->R8 }, {"R9 ", c->R9 }, {"R10", c->R10}, {"R11", c->R11},
        {"R12", c->R12}, {"R13", c->R13}, {"R14", c->R14}, {"R15", c->R15}
    };

    uint64_t seen[16] = {};
    int seenCount = 0;
    uint8_t mem[64];

    for (int i = 0; i < 16; ++i) {
        uint64_t addr = regs[i].val;
        if (addr < 0x10000ULL || addr >= 0x00007FFFFFFF0000ULL) continue;

        bool dup = false;
        for (int j = 0; j < seenCount; ++j) {
            if (seen[j] == addr) { dup = true; break; }
        }
        if (dup) continue;
        seen[seenCount++] = addr;

        size_t n = SafeReadBytes(addr, mem, sizeof(mem));
        if (n == 0) continue;

        w.PutStr("  [");
        w.PutStr(regs[i].name);
        w.PutStr(" -> ");
        w.PutHex64(addr);
        w.PutStr("] (");
        w.PutU64(n);
        w.PutStr("B)");
        if (modres::IsInImage(addr)) {
            w.PutStr(" (");
            modres::FormatAddress(w, addr, false);
            w.PutStr(")");
        }
        w.PutStr("\r\n");
        w.PutHexDump(mem, n, addr, "    ");
        DumpQuarantineHint(w, regs[i].name, addr);
    }
}

static void AppendLogTail(BufWriter& w, const wchar_t* dir, const wchar_t* fileName, uint32_t maxBytes) {
    if (!dir || !dir[0] || !fileName || maxBytes == 0 || !g_tailBuf) return;

    wchar_t fullPath[MAX_PATH] = {};
    size_t i = 0;
    while (dir[i] && i + 1 < MAX_PATH) { fullPath[i] = dir[i]; ++i; }
    if (i > 0 && fullPath[i - 1] != L'\\' && fullPath[i - 1] != L'/' && i + 1 < MAX_PATH) {
        fullPath[i++] = L'\\';
    }
    size_t j = 0;
    while (fileName[j] && i + 1 < MAX_PATH) { fullPath[i++] = fileName[j++]; }
    fullPath[i] = L'\0';

    w.PutStr("\r\n--- TAIL OF ");
    w.PutWStrAsUtf8(fileName);
    w.PutStr(" (last ");
    w.PutU64(maxBytes);
    w.PutStr(" bytes) ---\r\n");

    HANDLE h = CreateFileW(
        fullPath,
        GENERIC_READ,
        FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
        nullptr,
        OPEN_EXISTING,
        FILE_ATTRIBUTE_NORMAL,
        nullptr
    );
    if (h == INVALID_HANDLE_VALUE) {
        w.PutStr("  (unavailable / cannot open: ");
        w.PutWStrAsUtf8(fullPath);
        w.PutStr(")\r\n");
        return;
    }

    LARGE_INTEGER fsz = {};
    if (GetFileSizeEx(h, &fsz) && fsz.QuadPart > 0) {
        uint32_t toRead = maxBytes;
        if (toRead > kTailBufBytes - 1) toRead = static_cast<uint32_t>(kTailBufBytes - 1);
        LARGE_INTEGER startOff = {};
        if (fsz.QuadPart > static_cast<LONGLONG>(toRead)) {
            startOff.QuadPart = fsz.QuadPart - static_cast<LONGLONG>(toRead);
        } else {
            toRead = static_cast<uint32_t>(fsz.QuadPart);
        }
        if (SetFilePointerEx(h, startOff, nullptr, FILE_BEGIN)) {
            DWORD bytesRead = 0;
            if (ReadFile(h, g_tailBuf, toRead, &bytesRead, nullptr) && bytesRead > 0) {
                w.PutBytes(g_tailBuf, bytesRead);
                if (g_tailBuf[bytesRead - 1] != '\n') w.PutStr("\r\n");
            } else {
                w.PutStr("  (empty or ReadFile failed)\r\n");
            }
        }
    } else {
        w.PutStr("  (empty file)\r\n");
    }
    CloseHandle(h);
}

static LONG CALLBACK CrashVehHandler(PEXCEPTION_POINTERS ep) {
    if (!ep || !ep->ExceptionRecord) return EXCEPTION_CONTINUE_SEARCH;
    DWORD code = ep->ExceptionRecord->ExceptionCode;
    if (!IsFatalException(code)) return EXCEPTION_CONTINUE_SEARCH;

    // Atomic reentrancy guard: first fatal crash gets full dump; subsequent (e.g. pdx_crashreport.cpp) get 1-line summary
    if (InterlockedCompareExchange(&g_primaryClaimed, 1, 0) != 0) {
        LONG secNum = InterlockedIncrement(&g_secondaryCount);
        if (secNum <= 8) {
            char line[512];
            BufWriter w(line, sizeof(line));
            w.PutStr("[SECONDARY CRASH #");
            w.PutI64(secNum);
            w.PutStr("] time=");
            w.PutLocalTimeMs();
            w.PutStr(" tid=");
            w.PutU64(GetCurrentThreadId());
            w.PutStr(" code=");
            w.PutHex32(code);
            w.PutStr(" (");
            w.PutStr(ExceptionCodeName(code));
            w.PutStr(") addr=");
            modres::FormatAddress(w, reinterpret_cast<uint64_t>(ep->ExceptionRecord->ExceptionAddress), true);
            if (code == EXCEPTION_ACCESS_VIOLATION && ep->ExceptionRecord->NumberParameters >= 2) {
                w.PutStr(" rw=");
                w.PutStr(AccessTypeName(ep->ExceptionRecord->ExceptionInformation[0]));
                w.PutStr(" target=");
                w.PutHex64(ep->ExceptionRecord->ExceptionInformation[1]);
            }
            w.PutStr("\r\n");
            diaglog::WriteRawCrashSafe(w.Data(), w.Size());
        }
        return EXCEPTION_CONTINUE_SEARCH;
    }

    if (!g_reportBuf) return EXCEPTION_CONTINUE_SEARCH;

    BufWriter w(g_reportBuf, kReportBufBytes);
    const EXCEPTION_RECORD* er = ep->ExceptionRecord;
    const CONTEXT* ctx = ep->ContextRecord;

    w.PutStr("\r\n########################################################################\r\n");
    w.PutStr("##############   FATAL CRASH BLACKBOX CAPTURED (PRIMARY)   #############\r\n");
    w.PutStr("########################################################################\r\n");
    w.PutStr("Time       : ");
    w.PutLocalTimeMs();
    w.PutStr("\r\nPID / TID  : ");
    w.PutU64(GetCurrentProcessId());
    w.PutStr(" / ");
    w.PutU64(GetCurrentThreadId());
    w.PutStr("\r\nException  : ");
    w.PutHex32(code);
    w.PutStr(" (");
    w.PutStr(ExceptionCodeName(code));
    w.PutStr(")\r\nFault Addr : ");
    modres::FormatAddress(w, reinterpret_cast<uint64_t>(er->ExceptionAddress), true);
    w.PutStr("\r\n");

    if (code == EXCEPTION_ACCESS_VIOLATION && er->NumberParameters >= 2) {
        uint64_t targetAddr = static_cast<uint64_t>(er->ExceptionInformation[1]);
        w.PutStr("Access Info: ");
        w.PutStr(AccessTypeName(er->ExceptionInformation[0]));
        w.PutStr(" @ ");
        w.PutHex64(targetAddr);
        uint64_t p64 = g_cfg.poisonByte;
        p64 |= p64 << 8; p64 |= p64 << 16; p64 |= p64 << 32;
        if (targetAddr == p64 || ((targetAddr >> 32) == (p64 >> 32)) || ((targetAddr & 0xFFFFFFFFULL) == (p64 & 0xFFFFFFFFULL))) {
            w.PutStr("  <-- POISONED UAF POINTER!");
        }
        w.PutStr("\r\n");
        DumpQuarantineHint(w, "AV_TARGET", targetAddr);
    }

    // Registers
    if (ctx) {
        w.PutStr("\r\n--- x64 REGISTERS (with 8B little-endian UTF-8/ASCII preview) ---\r\n");
        DumpRegisterLine(w, "RIP", ctx->Rip);
        DumpRegisterLine(w, "RSP", ctx->Rsp);
        DumpRegisterLine(w, "RBP", ctx->Rbp);
        DumpRegisterLine(w, "RAX", ctx->Rax);
        DumpRegisterLine(w, "RBX", ctx->Rbx);
        DumpRegisterLine(w, "RCX", ctx->Rcx);
        DumpRegisterLine(w, "RDX", ctx->Rdx);
        DumpRegisterLine(w, "RSI", ctx->Rsi);
        DumpRegisterLine(w, "RDI", ctx->Rdi);
        DumpRegisterLine(w, "R8 ", ctx->R8);
        DumpRegisterLine(w, "R9 ", ctx->R9);
        DumpRegisterLine(w, "R10", ctx->R10);
        DumpRegisterLine(w, "R11", ctx->R11);
        DumpRegisterLine(w, "R12", ctx->R12);
        DumpRegisterLine(w, "R13", ctx->R13);
        DumpRegisterLine(w, "R14", ctx->R14);
        DumpRegisterLine(w, "R15", ctx->R15);
        w.PutStr("  EFLAGS = ");
        w.PutHex32(ctx->EFlags);
        w.PutStr("\r\n");
    }

    // Exact 48-frame stack unwind
    DumpUnwoundStack(w, ctx);

    // Register pointer memory previews (64B each)
    DumpRegisterMemoryPreviews(w, ctx);

    // Tail of Stellaris error.log and game.log
    if (g_cfg.tailLogBytes > 0) {
        AppendLogTail(w, g_cfg.gameLogsDir, L"error.log", g_cfg.tailLogBytes);
        AppendLogTail(w, g_cfg.gameLogsDir, L"game.log", g_cfg.tailLogBytes);
    }

    w.PutStr("\r\n########################################################################\r\n");
    w.PutStr("###########  END OF PRIMARY BLACKBOX (passing to WER/SEH)  #############\r\n");
    w.PutStr("########################################################################\r\n");

    diaglog::WriteRawCrashSafe(w.Data(), w.Size());
    racefix::LogSummary();
    lifestealfix::LogSummary();
    sentinel::LogSummary();

    return EXCEPTION_CONTINUE_SEARCH;
}

bool Init() {
    g_reportBuf = static_cast<char*>(VirtualAlloc(nullptr, kReportBufBytes, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE));
    g_tailBuf   = static_cast<char*>(VirtualAlloc(nullptr, kTailBufBytes,   MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE));
    if (!g_reportBuf || !g_tailBuf) {
        return false;
    }

    g_vehHandle = AddVectoredExceptionHandler(1, CrashVehHandler);
    if (!g_vehHandle) {
        return false;
    }

    char buf[384];
    BufWriter w(buf, sizeof(buf));
    w.PutStr("[BLACKBOX] ACTIVE | VEH priority=FIRST | prealloc=");
    w.PutU64((kReportBufBytes + kTailBufBytes) / 1024);
    w.PutStr("KB | tail_bytes=");
    w.PutU64(g_cfg.tailLogBytes);
    w.PutStr(" | game_logs=");
    w.PutWStrAsUtf8(g_cfg.gameLogsDir);
    w.PutStr("\r\n");
    diaglog::WriteRaw(w.Data(), w.Size());
    return true;
}

void Shutdown() {
    if (g_vehHandle) {
        RemoveVectoredExceptionHandler(g_vehHandle);
        g_vehHandle = nullptr;
    }
    if (g_reportBuf) {
        VirtualFree(g_reportBuf, 0, MEM_RELEASE);
        g_reportBuf = nullptr;
    }
    if (g_tailBuf) {
        VirtualFree(g_tailBuf, 0, MEM_RELEASE);
        g_tailBuf = nullptr;
    }
}

} // namespace blackbox
