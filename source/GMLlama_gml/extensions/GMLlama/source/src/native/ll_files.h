// GMLlama: finding the game's files on every platform
#pragma once

#include <string>

namespace gll::files
{
    // A path as GML gives it: an included file ("models/npc.gguf"), or a full path (game_save_id + ...). On Android an included file
    // is copied out of the APK once (llama.cpp reads models with mmap, which needs a real file). false: no such file, `why` may say more
    bool locate(const std::string& path, std::string& real, std::string& why);
}
