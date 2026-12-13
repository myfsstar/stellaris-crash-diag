#pragma once
#include <windows.h>
#include <cstdint>
#include <cstddef>

// Strictly zero-heap-allocation formatter writing into a caller-supplied buffer.
// Safe to use inside VEH crash handlers, stack overflow handlers, and allocator hooks.
class BufWriter {
public:
    BufWriter(char* buf, size_t cap) : m_buf(buf), m_cap(cap), m_pos(0) {
        if (m_buf && m_cap > 0) m_buf[0] = '\0';
    }

    size_t Size() const { return m_pos; }
    size_t Capacity() const { return m_cap; }
    const char* Data() const { return m_buf; }
    void Reset() { m_pos = 0; if (m_buf && m_cap > 0) m_buf[0] = '\0'; }

    void PutChar(char c) {
        if (m_pos + 1 < m_cap) {
            m_buf[m_pos++] = c;
            m_buf[m_pos] = '\0';
        }
    }

    void PutBytes(const char* s, size_t len) {
        if (!s || len == 0 || m_pos + 1 >= m_cap) return;
        size_t avail = (m_cap - 1) - m_pos;
        if (len > avail) len = avail;
        for (size_t i = 0; i < len; ++i) {
            m_buf[m_pos++] = s[i];
        }
        m_buf[m_pos] = '\0';
    }

    void PutStr(const char* s) {
        if (!s) return;
        while (*s && m_pos + 1 < m_cap) {
            m_buf[m_pos++] = *s++;
        }
        if (m_buf && m_cap > 0) m_buf[m_pos] = '\0';
    }

    void PutWStrAsUtf8(const wchar_t* ws) {
        if (!ws || m_pos + 1 >= m_cap) return;
        int avail = static_cast<int>((m_cap - 1) - m_pos);
        if (avail <= 0) return;
        int written = WideCharToMultiByte(CP_UTF8, 0, ws, -1, m_buf + m_pos, avail, nullptr, nullptr);
        if (written > 1) {
            m_pos += static_cast<size_t>(written - 1);
            m_buf[m_pos] = '\0';
        }
    }

    void PutU64(uint64_t v) {
        char tmp[24];
        int n = 0;
        if (v == 0) {
            PutChar('0');
            return;
        }
        while (v > 0 && n < 24) {
            tmp[n++] = static_cast<char>('0' + (v % 10));
            v /= 10;
        }
        while (n > 0) PutChar(tmp[--n]);
    }

    void PutU64Pad(uint64_t v, int width, char padChar = '0') {
        char tmp[24];
        int n = 0;
        if (v == 0) {
            tmp[n++] = '0';
        } else {
            while (v > 0 && n < 24) {
                tmp[n++] = static_cast<char>('0' + (v % 10));
                v /= 10;
            }
        }
        for (int i = n; i < width; ++i) PutChar(padChar);
        while (n > 0) PutChar(tmp[--n]);
    }

    void PutI64(int64_t v) {
        if (v < 0) {
            PutChar('-');
            uint64_t uv = static_cast<uint64_t>(-(v + 1)) + 1ULL;
            PutU64(uv);
        } else {
            PutU64(static_cast<uint64_t>(v));
        }
    }

    void PutHexByte(uint8_t b) {
        static const char kHex[] = "0123456789ABCDEF";
        PutChar(kHex[(b >> 4) & 0xF]);
        PutChar(kHex[b & 0xF]);
    }

    void PutHex32(uint32_t v, bool prefix = true) {
        static const char kHex[] = "0123456789ABCDEF";
        if (prefix) PutStr("0x");
        for (int shift = 28; shift >= 0; shift -= 4) {
            PutChar(kHex[(v >> shift) & 0xF]);
        }
    }

    void PutHex64(uint64_t v, bool prefix = true) {
        static const char kHex[] = "0123456789ABCDEF";
        if (prefix) PutStr("0x");
        for (int shift = 60; shift >= 0; shift -= 4) {
            PutChar(kHex[(v >> shift) & 0xF]);
        }
    }

    void PutHexCompact(uint64_t v, bool prefix = true) {
        static const char kHex[] = "0123456789ABCDEF";
        if (prefix) PutStr("0x");
        if (v == 0) {
            PutChar('0');
            return;
        }
        bool started = false;
        for (int shift = 60; shift >= 0; shift -= 4) {
            uint8_t nib = static_cast<uint8_t>((v >> shift) & 0xF);
            if (nib != 0 || started) {
                started = true;
                PutChar(kHex[nib]);
            }
        }
    }

    void PutLocalTimeMs() {
        SYSTEMTIME st;
        GetLocalTime(&st);
        PutU64Pad(st.wYear, 4);
        PutChar('-');
        PutU64Pad(st.wMonth, 2);
        PutChar('-');
        PutU64Pad(st.wDay, 2);
        PutChar(' ');
        PutU64Pad(st.wHour, 2);
        PutChar(':');
        PutU64Pad(st.wMinute, 2);
        PutChar(':');
        PutU64Pad(st.wSecond, 2);
        PutChar('.');
        PutU64Pad(st.wMilliseconds, 3);
    }

    // Write sanitized UTF-8 / printable ASCII preview of raw bytes.
    // Valid multi-byte UTF-8 sequences (e.g. Chinese strings) are preserved;
    // control chars and invalid UTF-8 bytes are rendered as '.'.
    void PutSafeUtf8Preview(const uint8_t* data, size_t len) {
        size_t i = 0;
        while (i < len) {
            uint8_t b0 = data[i];
            if (b0 >= 0x20 && b0 <= 0x7E) {
                PutChar(static_cast<char>(b0));
                ++i;
            } else if ((b0 & 0xE0) == 0xC0 && i + 1 < len) {
                uint8_t b1 = data[i + 1];
                if ((b1 & 0xC0) == 0x80 && b0 >= 0xC2) {
                    PutChar(static_cast<char>(b0));
                    PutChar(static_cast<char>(b1));
                    i += 2;
                } else {
                    PutChar('.');
                    ++i;
                }
            } else if ((b0 & 0xF0) == 0xE0 && i + 2 < len) {
                uint8_t b1 = data[i + 1];
                uint8_t b2 = data[i + 2];
                if ((b1 & 0xC0) == 0x80 && (b2 & 0xC0) == 0x80 &&
                    !(b0 == 0xE0 && b1 < 0xA0) && !(b0 == 0xED && b1 >= 0xA0)) {
                    PutChar(static_cast<char>(b0));
                    PutChar(static_cast<char>(b1));
                    PutChar(static_cast<char>(b2));
                    i += 3;
                } else {
                    PutChar('.');
                    ++i;
                }
            } else if ((b0 & 0xF8) == 0xF0 && i + 3 < len) {
                uint8_t b1 = data[i + 1];
                uint8_t b2 = data[i + 2];
                uint8_t b3 = data[i + 3];
                if ((b1 & 0xC0) == 0x80 && (b2 & 0xC0) == 0x80 && (b3 & 0xC0) == 0x80 &&
                    !(b0 == 0xF0 && b1 < 0x90) && !(b0 == 0xF4 && b1 >= 0x90) && b0 <= 0xF4) {
                    PutChar(static_cast<char>(b0));
                    PutChar(static_cast<char>(b1));
                    PutChar(static_cast<char>(b2));
                    PutChar(static_cast<char>(b3));
                    i += 4;
                } else {
                    PutChar('.');
                    ++i;
                }
            } else {
                PutChar('.');
                ++i;
            }
        }
    }

    // Compact 8-byte preview for a 64-bit register value (little-endian bytes)
    void PutRegBytesPreview(uint64_t val) {
        uint8_t raw[8];
        for (int i = 0; i < 8; ++i) {
            raw[i] = static_cast<uint8_t>((val >> (i * 8)) & 0xFF);
        }
        PutChar('"');
        PutSafeUtf8Preview(raw, 8);
        PutChar('"');
    }

    // Pretty 16-byte-per-line hex + UTF-8/ASCII preview dump
    void PutHexDump(const uint8_t* data, size_t len, uint64_t baseAddr, const char* indent = "    ") {
        for (size_t off = 0; off < len; off += 16) {
            PutStr(indent);
            PutHex64(baseAddr + off);
            PutStr(": ");
            size_t lineLen = (len - off < 16) ? (len - off) : 16;
            for (size_t j = 0; j < 16; ++j) {
                if (j < lineLen) {
                    PutHexByte(data[off + j]);
                    PutChar(' ');
                } else {
                    PutStr("   ");
                }
                if (j == 7) PutChar(' ');
            }
            PutStr(" |");
            PutSafeUtf8Preview(data + off, lineLen);
            PutStr("|\r\n");
        }
    }

private:
    char*  m_buf;
    size_t m_cap;
    size_t m_pos;
};
