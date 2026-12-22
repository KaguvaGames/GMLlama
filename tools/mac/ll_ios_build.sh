#!/bin/bash
# Builds GMLlama.xcframework and links the whole demo app with it, without signing:
#     bash tools/mac/ll_ios_build.sh [work folder] [iphoneos|iphonesimulator] [configuration: Default or Autotest]
# Sign the app before installing it on a phone (codesign with a development profile, or open it in Xcode).
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmx_gmllama_ios}"
SDK="${2:-iphoneos}"
CFG="${3:-Default}"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"

[ -n "${SKIP_LIB:-}" ] || { echo "== xcframework"; bash "$ROOT/tools/mac/ll_ios_lib.sh" || exit 1; }

echo "== igor ($(basename "$RT"))"
# build a copy of the project, never the repo folder (Igor writes beside it)
cp -R "$ROOT/source/GMLlama_gml/." "$WORK/proj/"
rm -rf "$WORK/proj/extensions/GMLlama/source/out"
(cd "$WORK" && "$IGOR" -j=8 "--project=$WORK/proj/GMLlama.yyp" --config=$CFG "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMLlama.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMLlama"
[ -d "$XP/GMLlama.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
# Igor leaves Fw/ empty when it runs on the Mac itself (the IDE unzips the framework when it builds remotely)
unzip -q -o "$WORK/proj/extensions/GMLlama/iOSSourceFromMac/GMLlama.zip" -d "$XP/Fw"
ls "$XP/Fw"

echo "== xcodebuild ($SDK, no signing)"
[ "$SDK" = iphoneos ] && DEST="generic/platform=iOS" || DEST="generic/platform=iOS Simulator"
(cd "$XP" && xcodebuild -project GMLlama.xcodeproj -scheme GMLlama -configuration Release -sdk "$SDK" \
    -destination "$DEST" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 $([ "$SDK" = iphoneos ] && echo ARCHS=arm64) build > "$OUT/xcodebuild.log" 2>&1)
if ! grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log"; then
    echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols|referenced from" "$OUT/xcodebuild.log" | sort -u | head -30; exit 1
fi
APP="$WORK/dd/Build/Products/Release-$SDK/GMLlama.app"
# GameMaker 2024.14's runner has no UIScene support, and iOS 27 stops apps built with its own SDK that lack it.
# Test builds say they were built with SDK 18 (platform 2 = iOS device)
[ "$SDK" = iphoneos ] && vtool -set-build-version 2 15.0 18.0 -replace -output "$APP/GMLlama.t" "$APP/GMLlama" && mv "$APP/GMLlama.t" "$APP/GMLlama" && chmod +x "$APP/GMLlama"
echo "build ok: $APP"
lipo -info "$APP/GMLlama"
echo "llama functions in the app: $(nm "$APP/GMLlama" 2>/dev/null | grep -c '__EXT_NATIVE__llama_')"
ls "$APP/Frameworks" 2>/dev/null; ls -la "$APP/GMLlama"
du -sh "$APP"
