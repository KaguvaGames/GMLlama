// GMLlama: small helpers for UTF-8 text
#pragma once

#include <string>

namespace gll
{
    std::string trim(const std::string& s);
    std::string joined_halves(const std::string& s); // emoji as GameMaker's browser runner writes them -> UTF-8
    std::string valid_utf8(const std::string& s);    // without broken letters
    std::size_t complete_utf8(const std::string& s); // bytes up to the end of the last whole letter: a token can end in the middle of one
}
