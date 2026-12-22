// GMLlama: stands in for llama.cpp's common/common.h, which pulls in all of common/. The JSON-schema-to-grammar files of
// common/ need only these text helpers and the nesting limit (same as in llama.cpp's common.cpp, MIT). gmll_common.cpp has their bodies.
#pragma once

#include <sstream>
#include <string>
#include <vector>

#define COMMON_RECURSIVE_LIMIT 128    // as in common.h

std::string string_format(const char* fmt, ...);
std::string string_join(const std::vector<std::string>& values, const std::string& separator);
std::vector<std::string> string_split(const std::string& str, const std::string& delimiter);
std::string string_repeat(const std::string& str, size_t n);
