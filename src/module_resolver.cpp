#include "module_resolver.h"
#include <psapi.h>

namespace modres {

struct ModEntry {
    uint64_t base;
    uint64_t end;
    char     name[64];
};

static constexpr uint32_t kMaxMods = 384;
static ModEntry  g_mods[kMaxMods] = {};
static uint32_t  g_modCount = 0;
static uint64_t  g_exeBase = 0;
static uint64_t  g_exeEnd = 0;

static void ExtractBaseNameA(const char* fullPath, char* outName, size_t cap) {
    if (!fullPath || !outName || cap == 0) return;
    const char* lastSlash = fullPath;
    for (const char* p = fullPath; *p; ++p) {
        if (*p == '\\' || *p == '/') lastSlash = p + 1;
    }
    size_t i = 0;
    while (lastSlash[i] && i + 1 < cap) {
        outName[i] = lastSlash[i];
        ++i;
    }
    outName[i] = '\0';
}

static uint32_t ReadPeSizeOfImage(uint64_t base) {
    __try {
        const auto* dos = reinterpret_cast<const IMAGE_DOS_HEADER*>(base);
        if (dos->e_magic != IMAGE_DOS_SIGNATURE) return 0;
        const auto* nt = reinterpret_cast<const IMAGE_NT_HEADERS64*>(base + dos->e_lfanew);
        if (nt->Signature != IMAGE_NT_SIGNATURE) return 0;
        return nt->OptionalHeader.SizeOfImage;
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        return 0;
    }
}

void RefreshSnapshot() {
    HMODULE exeMod = GetModuleHandleW(nullptr);
    if (exeMod) {
        g_exeBase = reinterpret_cast<uint64_t>(exeMod);
        uint32_t sz = ReadPeSizeOfImage(g_exeBase);
        g_exeEnd = g_exeBase + sz;
    }

    HMODULE mods[kMaxMods] = {};
    DWORD needed = 0;
    if (!K32EnumProcessModules(GetCurrentProcess(), mods, sizeof(mods), &needed)) {
        return;
    }
    uint32_t count = static_cast<uint32_t>(needed / sizeof(HMODULE));
    if (count > kMaxMods) count = kMaxMods;

    uint32_t out = 0;
    char pathBuf[MAX_PATH];
    for (uint32_t i = 0; i < count; ++i) {
        uint64_t base = reinterpret_cast<uint64_t>(mods[i]);
        uint32_t imgSz = ReadPeSizeOfImage(base);
        if (imgSz == 0) continue;
        pathBuf[0] = '\0';
        DWORD len = GetModuleFileNameA(mods[i], pathBuf, MAX_PATH);
        g_mods[out].base = base;
        g_mods[out].end = base + imgSz;
        if (len > 0) {
            ExtractBaseNameA(pathBuf, g_mods[out].name, sizeof(g_mods[out].name));
        } else {
            g_mods[out].name[0] = '?';
            g_mods[out].name[1] = '\0';
        }
        ++out;
    }
    g_modCount = out;
}

static bool LookupSnapshot(uint64_t addr, const char** outName, uint64_t* outBase) {
    uint32_t cnt = g_modCount;
    for (uint32_t i = 0; i < cnt; ++i) {
        if (addr >= g_mods[i].base && addr < g_mods[i].end) {
            *outName = g_mods[i].name;
            *outBase = g_mods[i].base;
            return true;
        }
    }
    return false;
}

static bool LookupVirtualQuery(uint64_t addr, char* nameBuf, size_t cap, uint64_t* outBase) {
    MEMORY_BASIC_INFORMATION mbi = {};
    if (VirtualQuery(reinterpret_cast<LPCVOID>(addr), &mbi, sizeof(mbi)) == 0) {
        return false;
    }
    if (mbi.Type != MEM_IMAGE || !mbi.AllocationBase) {
        return false;
    }
    *outBase = reinterpret_cast<uint64_t>(mbi.AllocationBase);
    char fullPath[MAX_PATH] = {};
    DWORD len = GetModuleFileNameA(reinterpret_cast<HMODULE>(mbi.AllocationBase), fullPath, MAX_PATH);
    if (len > 0) {
        ExtractBaseNameA(fullPath, nameBuf, cap);
        return true;
    }
    nameBuf[0] = '?';
    nameBuf[1] = '\0';
    return true;
}

bool IsInImage(uint64_t addr) {
    const char* name = nullptr;
    uint64_t base = 0;
    if (LookupSnapshot(addr, &name, &base)) return true;
    char tmp[64];
    return LookupVirtualQuery(addr, tmp, sizeof(tmp), &base);
}

void FormatAddress(BufWriter& w, uint64_t addr, bool includeRawHex) {
    if (includeRawHex) {
        w.PutHex64(addr);
        w.PutChar(' ');
    }
    const char* snapName = nullptr;
    uint64_t base = 0;
    if (LookupSnapshot(addr, &snapName, &base)) {
        w.PutStr(snapName);
        w.PutStr("+");
        w.PutHexCompact(addr - base);
        return;
    }
    char vqName[64] = {};
    if (LookupVirtualQuery(addr, vqName, sizeof(vqName), &base)) {
        w.PutStr(vqName);
        w.PutStr("+");
        w.PutHexCompact(addr - base);
        return;
    }
    if (!includeRawHex) {
        w.PutHex64(addr);
        w.PutChar(' ');
    }
    w.PutStr("[non-image]");
}

void GetMainExeRange(uint64_t* outBase, uint64_t* outEnd) {
    if (outBase) *outBase = g_exeBase;
    if (outEnd)  *outEnd  = g_exeEnd;
}

} // namespace modres
