// GMLlama: the text helpers that llama.cpp's JSON-schema-to-grammar files need (copied from llama.cpp's common/common.cpp, MIT)
#include "common.h"

#include <cstdarg>
#include <cstdio>

std::string string_format(const char* fmt, ...)
{
    va_list ap, ap2;
    va_start(ap, fmt);
    va_copy(ap2, ap);
    const int size = std::vsnprintf(nullptr, 0, fmt, ap);
    std::string out;
    if (size > 0)
    {
        std::vector<char> buf(static_cast<size_t>(size) + 1);
        std::vsnprintf(buf.data(), buf.size(), fmt, ap2);
        out.assign(buf.data(), static_cast<size_t>(size));
    }
    va_end(ap2);
    va_end(ap);
    return out;
}

std::string string_join(const std::vector<std::string>& values, const std::string& separator)
{
    std::string r;
    for (size_t i = 0; i < values.size(); ++i)
    {
        if (i > 0) r += separator;
        r += values[i];
    }
    return r;
}

std::vector<std::string> string_split(const std::string& str, const std::string& delimiter)
{
    std::vector<std::string> parts;
    size_t start = 0, end = str.find(delimiter);
    while (end != std::string::npos)
    {
        parts.push_back(str.substr(start, end - start));
        start = end + delimiter.length();
        end = str.find(delimiter, start);
    }
    parts.push_back(str.substr(start));
    return parts;
}

std::string string_repeat(const std::string& str, size_t n)
{
    std::string r;
    r.reserve(str.length() * n);
    for (size_t i = 0; i < n; ++i) r += str;
    return r;
}
