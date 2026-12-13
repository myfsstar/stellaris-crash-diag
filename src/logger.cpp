#include "logger.h"

namespace diaglog {

static SRWLOCK g_lock = SRWLOCK_INIT;
static HANDLE  g_file = INVALID_HANDLE_VALUE;
static volatile LONG g_ready = 0;

bool Init(const wchar_t* logPath) {
    if (!logPath || !logPath[0]) return false;
    AcquireSRWLockExclusive(&g_lock);
    if (g_file != INVALID_HANDLE_VALUE) {
        CloseHandle(g_file);
        g_file = INVALID_HANDLE_VALUE;
    }
    g_file = CreateFileW(
        logPath,
        GENERIC_WRITE,
        FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
        nullptr,
        CREATE_ALWAYS,
        FILE_ATTRIBUTE_NORMAL,
        nullptr
    );
    bool ok = (g_file != INVALID_HANDLE_VALUE);
    if (ok) {
        // UTF-8 BOM for clean viewing in Windows Notepad / VS Code
        static const unsigned char kBom[3] = { 0xEF, 0xBB, 0xBF };
        DWORD written = 0;
        WriteFile(g_file, kBom, 3, &written, nullptr);
        FlushFileBuffers(g_file);
        InterlockedExchange(&g_ready, 1);
    }
    ReleaseSRWLockExclusive(&g_lock);
    return ok;
}

static void WriteAllUnchecked(HANDLE h, const char* data, size_t len) {
    if (h == INVALID_HANDLE_VALUE || !data || len == 0) return;
    size_t offset = 0;
    while (offset < len) {
        DWORD chunk = static_cast<DWORD>((len - offset) > 65536 ? 65536 : (len - offset));
        DWORD written = 0;
        if (!WriteFile(h, data + offset, chunk, &written, nullptr) || written == 0) {
            break;
        }
        offset += written;
    }
    FlushFileBuffers(h);
}

void WriteRaw(const char* data, size_t len) {
    if (!InterlockedCompareExchange(&g_ready, 0, 0)) return;
    AcquireSRWLockExclusive(&g_lock);
    WriteAllUnchecked(g_file, data, len);
    ReleaseSRWLockExclusive(&g_lock);
}

void WriteRawCrashSafe(const char* data, size_t len) {
    HANDLE h = g_file;
    if (h == INVALID_HANDLE_VALUE || !data || len == 0) return;

    bool locked = false;
    for (int i = 0; i < 200; ++i) {
        if (TryAcquireSRWLockExclusive(&g_lock)) {
            locked = true;
            break;
        }
        SwitchToThread();
    }
    WriteAllUnchecked(g_file, data, len);
    if (locked) {
        ReleaseSRWLockExclusive(&g_lock);
    }
}

void Shutdown() {
    if (InterlockedExchange(&g_ready, 0) == 0) return;
    if (TryAcquireSRWLockExclusive(&g_lock)) {
        if (g_file != INVALID_HANDLE_VALUE) {
            FlushFileBuffers(g_file);
            CloseHandle(g_file);
            g_file = INVALID_HANDLE_VALUE;
        }
        ReleaseSRWLockExclusive(&g_lock);
    } else if (g_file != INVALID_HANDLE_VALUE) {
        FlushFileBuffers(g_file);
        CloseHandle(g_file);
        g_file = INVALID_HANDLE_VALUE;
    }
}

bool IsReady() {
    return InterlockedCompareExchange(&g_ready, 0, 0) != 0;
}

} // namespace diaglog
