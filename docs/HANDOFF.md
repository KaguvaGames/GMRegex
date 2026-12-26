# Notes for developers

## Where things are

E = `source/GMRegex_gml/extensions/GMRegex`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMRegex_API` and most of `E/*.yy` from it |
| `S/src/core/rx_engine.*` | patterns, searching, replacing, splitting, escaping, character positions. No GameMaker in it |
| `S/src/native/GMRegex_native.cpp` | the functions of the spec: handles, results, errors, limits |
| `S/third_party/pcre2` | PCRE2 10.50, the library files only, with two small additions ([VERSION.txt](../source/GMRegex_gml/extensions/GMRegex/source/third_party/VERSION.txt)) |
| `tools/web` | the same C and C++ as WebAssembly: `build_wasm.sh` (emsdk on the Mac), `bridge.js`, `make_web.py` -> `E/GMRegex.js` |
| `scripts/GMRegex_Tools` | the functions with optional arguments, pattern strings, structs and arrays |
| `scripts/scr_rx_*`, `objects/obj_rx_app` | demo, measurements and self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `tests/core_test.cpp` | the C++ alone, with one checksum of all its results |

## How it works

- **PCRE2, 8-bit, always UTF.** GameMaker's strings are UTF-8 and go to PCRE2 as they are. Every pattern is compiled with
  `PCRE2_UTF` (and `PCRE2_NEVER_BACKSLASH_C`), newlines `ANYCRLF`, `\R` any Unicode line break. No JIT: it is not allowed on
  iOS or in WebAssembly, and one engine everywhere gives the same results.
- **Broken UTF-8.** The text is checked once with our own `validUtf8`. Valid text is searched with `PCRE2_NO_UTF_CHECK`. Text
  with broken bytes uses a second compiled code with `PCRE2_MATCH_INVALID_UTF`, made only when such a text comes. Don't give
  every search `MATCH_INVALID_UTF`: PCRE2 then checks the rest of the text again at each match, and finding all numbers in
  60 KB took 35 ms instead of 0.3 ms.
- **Positions** are characters from 1. `Positions` is a cursor over the last text that steps forward and back, so reading
  results in order costs little. GameMaker's HTML5 runner may count a character beyond U+FFFF (emoji) as 2, as JavaScript
  does: `GMRegex_Tools` calls `__regex_set_units(string_length("😀"))` once and the extension counts the same way.
- **Empty matches** are stepped over as `pcre2demo` does: at the same place again with `NOTEMPTY_ATSTART | ANCHORED`, else one
  character on. `pcre2_substitute` with `SUBSTITUTE_MATCHED` must get the same start and the same options as that match.
- **Lists in one call** (1.1). A call into an extension costs about 40 us on Android (JNI), 6 on an iPhone, more in a
  browser. `__regex_results_list(group)` gives the texts of every result (group -1: the pieces between; -2: names, texts,
  starts and lengths) as one string: a separator from 1 to 31 that the text doesn't hold, then each item after one, for
  `string_split`. `__regex_test_many` takes the strings joined with character 31 and answers "1,0,...". GMRegex_Tools
  falls back to one call per value only when a text holds all 31 separators (the self-test covers it). JSON with
  `json_parse` was tried first and dropped: `json_parse` was slower than filling the structs in GML (12.7 ms against
  6.8 on the PC for 1,000 matches).
- **Android and broken UTF-8:** a string goes through Java on its way into an extension, which cuts it at the first broken
  byte. The self-test logs how many letters of its broken text arrived (1 of 2 on Android, 2 of 2 elsewhere).
- **Limits** come from a `pcre2_match_context` (match, depth, heap). Reaching one gives `TooComplex`.
- **Errors** never throw into GameMaker: `std::bad_alloc` is caught at every function, PCRE2's codes become `RegexError`s with
  PCRE2's message, and a compile error adds the character of the pattern where it was found.
- **Names.** Another extension may carry its own PCRE2. On iOS all extensions land in one program, so
  `third_party/pcre2/gmregex_names.h` renames every PCRE2 symbol to `gmrx_*` (made from `nm -g` of a build; a newer PCRE2
  needs it made again: no symbol may start with `pcre2_` or `_pcre2_`). It comes in through `config.h`.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh`, then `tools/mac/pull_generated.sh` |
| Windows | `tools/windows/rx_build.ps1`; with Igor and the self-test: `rx_task.ps1` |
| Linux | `tools/linux/rx_build.sh` on the Ubuntu machine (22.04 for its older glibc); with the self-test: `tools/linux/run_linux.sh` |
| macOS, with the self-test | `tools/mac/rx_run_mac.sh` |
| Android | `tools/windows/rx_android.ps1` (CMake), or `tools/windows/rx_android_ndk.sh` (only an NDK), then `rx_apk.ps1` |
| iOS | `tools/mac/rx_ios_build.sh`, then `rx_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- `bash tests/run.sh [rounds]` and `SAN=1 bash tests/run.sh` (address and undefined behaviour sanitizers): the C++ alone, 77
  fixed checks and random patterns over random texts. With 300 rounds the checksum must be `842c5086687ffcf2` on every platform.
- The demo tests itself with `GMREGEX_AUTOTEST=1`, `-autotest` or `?autotest=1` (and the configuration `Autotest`, for
  phones): every function, bad patterns with where they are wrong, flags, groups, positions beyond ASCII, replacing,
  splitting, limits, wrong input, recipes, 120 random patterns with 4 checksums and one checksum of fixed results; then a
  picture of each page, then every button pressed once. It writes `gmregex_autotest_log.txt`; its last line is
  `RESULT=PASS` or `FAIL`.
- `GMREGEX_SPEED=1`, `-speed` or `?speed=1`: only the measurements, with 60 rounds. Let nothing else run.
- The checksums are in `rx_known()`, the number of checks in `RX_CHECKS`. A run that leaves something out is no pass.

## A newer PCRE2

Replace the library files in `S/third_party/pcre2` (the list is in `VERSION.txt`; `pcre2.h` from `src/pcre2.h.generic`,
`config.h` from `src/config.h.generic` with the include of `gmregex_config.h` put back, `pcre2_chartables.c` from
`.dist`), make `gmregex_names.h` again, note the version and sha256, then run all tests. If a checksum changes, find out
why before taking the new one, and every platform must agree with it.

## Traps that cost time

- `[#ffb454, ...]` is read as a struct accessor `[#`. Write `[ #ffb454, ...]`. The same for `[$"text"]`.
- GML has no `^=`, and `with` and `end` are keywords (not names for variables).
- GML may work out the arguments of one call in any order: keep one call of a random number function in each statement, or
  the platforms get different random patterns.
- On HTML5, `md5_string_utf8` of text with emoji differs from the other platforms: the checksums hash only text below U+FFFF.
- `f().x` doesn't compile in 2024.14: put the result in a variable first.
- extgen allows at most 4 arguments in a function that has a string argument.
- The Mac mini has no Rosetta, so x86_64 can't be tested there; the iOS simulator runtime that names a phone model
  (`iOS-27-2-iPhone19-4`) can't make a simulator of another model: `rx_ios_sim.sh` picks the plain one.
