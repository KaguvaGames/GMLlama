#include "ll_text.h"

#include <cstdint>

namespace gll
{
    namespace
    {
        // The next letter, or 0xFFFD and one byte for something broken
        std::uint32_t next(const std::string& s, std::size_t& i)
        {
            const auto b = [&](std::size_t k) { return k < s.size() ? static_cast<unsigned char>(s[k]) : 0u; };
            const unsigned c = b(i);
            const auto more = [&](std::size_t k) { return (b(i + k) & 0xC0) == 0x80; };
            if (c < 0x80) { i += 1; return c; }
            if (c >= 0xC2 && c < 0xE0 && more(1)) { const std::uint32_t v = (c & 31) << 6 | (b(i + 1) & 63); i += 2; return v; }
            if (c >= 0xE0 && c < 0xF0 && more(1) && more(2))
            {
                const std::uint32_t v = (c & 15) << 12 | (b(i + 1) & 63) << 6 | (b(i + 2) & 63);
                if (v >= 0x800) { i += 3; return v; }
            }
            if (c >= 0xF0 && c < 0xF5 && more(1) && more(2) && more(3))
            {
                const std::uint32_t v = (c & 7) << 18 | (b(i + 1) & 63) << 12 | (b(i + 2) & 63) << 6 | (b(i + 3) & 63);
                if (v >= 0x10000 && v < 0x110000) { i += 4; return v; }
            }
            i += 1;
            return 0xFFFD;
        }
        void put(std::string& o, std::uint32_t c)
        {
            if (c < 0x80) o += static_cast<char>(c);
            else if (c < 0x800) { o += static_cast<char>(0xC0 | c >> 6); o += static_cast<char>(0x80 | (c & 63)); }
            else if (c < 0x10000) { o += static_cast<char>(0xE0 | c >> 12); o += static_cast<char>(0x80 | (c >> 6 & 63)); o += static_cast<char>(0x80 | (c & 63)); }
            else { o += static_cast<char>(0xF0 | c >> 18); o += static_cast<char>(0x80 | (c >> 12 & 63)); o += static_cast<char>(0x80 | (c >> 6 & 63)); o += static_cast<char>(0x80 | (c & 63)); }
        }
    }

    std::string trim(const std::string& s)
    {
        const std::size_t a = s.find_first_not_of(" \t\r\n"), b = s.find_last_not_of(" \t\r\n");
        return a == std::string::npos ? std::string() : s.substr(a, b - a + 1);
    }

    std::string joined_halves(const std::string& s)
    {
        if (s.find('\xED') == std::string::npos) return s;
        std::string o;
        const auto half = [&](std::size_t i, unsigned from) -> std::uint32_t { // one of the two halves, or 0
            if (i + 2 >= s.size() || static_cast<unsigned char>(s[i]) != 0xED) return 0;
            const unsigned b = static_cast<unsigned char>(s[i + 1]);
            return b >= from && b < from + 16 ? 0xD000u | (b & 63) << 6 | (static_cast<unsigned char>(s[i + 2]) & 63) : 0;
        };
        for (std::size_t i = 0; i < s.size();)
        {
            const std::uint32_t a = half(i, 0xA0), b = a ? half(i + 3, 0xB0) : 0;
            if (b) { put(o, 0x10000 + ((a & 0x3FF) << 10) + (b & 0x3FF)); i += 6; }
            else o += s[i++];
        }
        return o;
    }

    std::size_t complete_utf8(const std::string& s)
    {
        // a letter cut in the middle can only be in the last three bytes
        std::size_t n = s.size();
        for (std::size_t back = 1; back <= 3 && back <= n; ++back)
        {
            const unsigned c = static_cast<unsigned char>(s[n - back]);
            if ((c & 0xC0) == 0x80) continue;   // a middle byte: look further back
            const std::size_t need = c >= 0xF0 ? 4 : c >= 0xE0 ? 3 : c >= 0xC0 ? 2 : 1;
            return need > back ? n - back : n;
        }
        return n;
    }

    std::string valid_utf8(const std::string& s)
    {
        std::string o;
        for (std::size_t i = 0; i < s.size();)
        {
            const std::size_t from = i;
            if (next(s, i) != 0xFFFD || i - from == 3) o.append(s, from, i - from);
        }
        return o;
    }
}
