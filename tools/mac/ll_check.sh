#!/bin/bash
# Compiles the native library on the Mac, only to see the errors:  bash tools/mac/ll_check.sh
export PATH="$HOME/tools/bin:$PATH"
cd "$(dirname "$0")/../../source/GMLlama_gml/extensions/GMLlama/source"
touch src/*/*.cpp
cmake --preset macos-release > /tmp/ll_cmake.log 2>&1 && cmake --build --preset macos-release >> /tmp/ll_cmake.log 2>&1
grep -E "error|warning" -A4 /tmp/ll_cmake.log | head -${1:-60}
tail -3 /tmp/ll_cmake.log; ls -la ../libGMLlama.dylib
