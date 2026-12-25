#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMRegex.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMRegex/source/GMRegex_gml/extensions/GMRegex/source; O=/tmp/gmregex_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party
INC="-I$T -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
F="-O2 -DNDEBUG -fvisibility=hidden -ffunction-sections -fdata-sections -ffile-prefix-map=$HOME/=/"
export INC F T
printf '%s\n' $T/pcre2/*.c | xargs -P 4 -I{} sh -c 'emcc -std=c99 $F -w -DHAVE_CONFIG_H -I$T/pcre2 -c $1 -o lib_$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -fno-exceptions -fno-rtti -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMRegexInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMRegex.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sMAXIMUM_MEMORY=2GB -sINITIAL_MEMORY=4MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMRegex.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmregex_wasm/GMRegex.wasm _work/web/
ssh macmini 'rm -rf /tmp/gmregex_wasm'
python tools/web/make_web.py _work/web/GMRegex.wasm
python tools/web/make_web.py --yy
