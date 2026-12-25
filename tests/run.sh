#!/bin/bash
# Builds and runs the tests of src/core (Linux or Mac). SAN=1: with the address and undefined behaviour checks.
# run.sh [rounds of random patterns]
set -e -o pipefail
cd "$(dirname "$0")/.."
S=source/GMRegex_gml/extensions/GMRegex/source
O=$(mktemp -d); trap 'rm -rf "$O"' EXIT
CXX=${CXX:-clang++}; CC=${CC:-clang}
F="-O2 -g"; [ -n "$SAN" ] && F="-O1 -g -fsanitize=address,undefined -fno-sanitize-recover=undefined"
export F O S CXX CC
printf '%s\n' $S/third_party/pcre2/*.c | xargs -P 4 -I{} sh -c '$CC -std=c99 $F -w -DHAVE_CONFIG_H -I$S/third_party/pcre2 -c $1 -o $O/$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp tests/core_test.cpp | xargs -P 4 -I{} sh -c '$CXX -std=c++17 $F -Wall -Wextra -Wshadow -I$S/src/core -isystem $S/third_party -c $1 -o $O/our_$(basename $1).o' _ {}
$CXX $F $O/*.o -o $O/core_test
"$O/core_test" ${1:-300}
