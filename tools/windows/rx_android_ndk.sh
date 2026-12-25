#!/bin/bash
# Builds libGMRegex.so for Android (arm64-v8a, armeabi-v7a, x86_64) straight with the NDK's clang, for a machine
# that has an NDK but no CMake. Same sources and flags as the CMake presets android-<abi>-release.
#     ANDROID_NDK_HOME=<NDK folder, r27 or newer> bash tools/windows/rx_android_ndk.sh       (Git Bash on Windows, or Linux/Mac)
set -e -o pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
NDK="${ANDROID_NDK_HOME:?set ANDROID_NDK_HOME to the NDK folder}"
BIN=$(ls -d "$NDK"/toolchains/llvm/prebuilt/*/bin | head -1)
CXX="$BIN/clang++"; [ -f "$CXX.exe" ] && CXX="$CXX.exe"
CC="$BIN/clang"; [ -f "$CC.exe" ] && CC="$CC.exe"
S="$ROOT/source/GMRegex_gml/extensions/GMRegex/source"
OUT="$S/../AndroidSource/libs"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
T="$S/third_party"
INC="-I$S/code_gen -I$S/code_gen/core -I$S/code_gen/android -I$S/src -I$S/src/native -I$S/src/core -isystem $T"
COMMON="-O2 -DNDEBUG -fPIC -g -ffunction-sections -fdata-sections -ffile-prefix-map=$S=. -ffile-prefix-map=$ROOT=."
for ABI in arm64-v8a armeabi-v7a x86_64; do
    case $ABI in
        arm64-v8a) TGT=aarch64-linux-android21 ;;
        armeabi-v7a) TGT=armv7a-linux-androideabi21 ;;
        x86_64) TGT=x86_64-linux-android21 ;;
    esac
    echo "== $ABI"
    O="$TMP/$ABI"; mkdir -p "$O"
    export CXX CC TGT COMMON INC O T
    printf '%s\n' "$T"/pcre2/*.c | xargs -P 4 -I{} sh -c '"$CC" --target=$TGT -std=c99 $COMMON -w -fvisibility=hidden -DHAVE_CONFIG_H -I"$T/pcre2" -c "$1" -o "$O/tp_$(basename "$1").o"' _ {}
    printf '%s\n' "$S"/src/native/*.cpp "$S"/src/core/*.cpp "$S"/code_gen/core/*.cpp "$S"/code_gen/native/*.cpp "$S"/code_gen/android/*.cpp \
        | xargs -P 4 -I{} sh -c '"$CXX" --target=$TGT -std=c++17 $COMMON -Wall -Wextra -DOS_ANDROID -DEXTGEN_HAS_JNI=1 $INC -c "$1" -o "$O/$(basename "$1").o"' _ {}
    mkdir -p "$OUT/$ABI"
    "$CXX" --target=$TGT -shared -static-libstdc++ -o "$OUT/$ABI/libGMRegex.so" "$O"/*.o -llog -landroid \
        -Wl,--exclude-libs,ALL -Wl,--strip-debug -Wl,--gc-sections -Wl,-z,max-page-size=16384 -Wl,--build-id=sha1
    ls -la "$OUT/$ABI/libGMRegex.so"
done
