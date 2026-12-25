# GMRegex

Regular expressions for GameMaker, with [PCRE2](https://github.com/PCRE2Project/pcre2) (the engine of PHP, R and many others).
Every function starts with `regex_`.

- **Match** and **find all**, from any position, with **capture groups** and **named groups**.
- **Replace** with `$1` and `${name}`, or with a function of your own; **split**; **escape** plain text.
- **Flags** for case, multiline, dot-all, extended, Unicode classes, ungreedy, anchored and literal patterns, or inline:
  `(?i)`, `(?m)`, `(?s)`...
- **UTF-8 throughout:** a character is a character (é, 日本, 😀), and positions count characters from 1, as `string_length`
  and `string_char_at` do.
- **The same engine and the same results** on Windows, macOS, Linux, Android, iOS and HTML5, where the same PCRE2 runs as
  WebAssembly.
- **Safe:** a wrong pattern gives an error code and a message with its position; a runaway pattern stops at a limit instead
  of freezing the game. Nothing crashes.

```gml
// is it a valid player name?
if (regex_test_full("[A-Za-z]\\w{2,15}", name)) ...

// read a save line
var m = regex_match("(?<key>\\w+)\\s*=\\s*(?<value>.*)", "gold = 120");
if (m != undefined) global.save[$ m.named.key] = m.named.value;

// dates from 2026-12-25 to 25/12/2026
text = regex_replace("(\\d{4})-(\\d\\d)-(\\d\\d)", text, "$3/$2/$1");

// commands typed in a chat
var parts = regex_split("\\s+", "/give  sword 2"); // ["/give", "sword", "2"]

// compiled once, used every step
re_word = regex_compile("\\p{L}+", RegexFlag.Caseless);
var words = regex_match_all(re_word, chat_line);
```

![The playground](docs/pictures/playground.png)

[The API](docs/API.md) explains every function, the flags, the errors and the syntax. [Notes for developers](docs/HANDOFF.md)
say how it is built and tested.

## Speed against plain GML

Middle value of 3 rounds in milliseconds, from the demo's self-test (the page "Speed" runs more on your device;
`GMREGEX_SPEED=1` runs 60). VM builds, not YYC.

| | Windows PC<br>(i7-7700HQ) | Mac mini (M1) | iOS simulator<br>on the Mac | Android emulator<br>(arm64) on the Mac | Edge without a window,<br>software drawing |
|---|---:|---:|---:|---:|---:|
| Count the numbers in a 60 KB text: GML, `string_foreach` | 37.9 | 21.4 | 24.3 | 30.0 | 73.8 |
| the same, `regex_count_matches("\\d+")` | **0.30** | **0.13** | **0.18** | **0.32** | **1.6** |
| Replace every number in a 60 KB text: GML, `string_foreach` into a buffer | 44.2 | 22.5 | 27.8 | 34.7 | 107.1 |
| the same, `regex_replace` | **0.61** | **0.21** | **0.31** | **0.48** | **2.7** |
| Check 2,000 player names: GML, character by character | 17.1 | 9.7 | 13.4 | 12.8 | 77.9 |
| the same, `regex_test_full` (2,000 calls) | 3.5 | 1.4 | 20.7 | 76.8 | 22.6 |
| Find 1,000 e-mail addresses in a 60 KB text: GML, `string_split`, then look for @ | 5.1 | 2.6 | 5.0 | 4.1 | 4.1 |
| the same, `regex_match_all` (a struct for each match) | 6.9 | 3.2 | 21.9 | 133.5 | 65.9 |
| A runaway pattern stopped by the match limit | 27.0 | 12.6 | 15.0 | 12.8 | 116.6 |

**Read it like this:** one call that does a lot of work (count, replace, test a long text) is 40 to 170 times faster than GML.
Each call into an extension has a fixed price, though, and it is high on Android (JNI), on iOS and in browsers: thousands of
tiny calls, or `regex_match_all` reading thousands of matches, can be slower than a simple GML loop. For a plain cut at
spaces, `string_split` is the fastest. Linux in its virtual machine ran about 2.5 times slower than the PC it runs on, so it
has no column.

GML has no way to stop a runaway search: GMRegex stops `^(a+)+$` on 30 characters at its match limit in the time shown.
Emulators and simulators are not the phones they stand for, and the PC and the Mac had other work at the same time: compare
inside one column.

## Results of the tests

The demo tests itself: every function, bad patterns and where they are wrong, flags, groups, positions beyond ASCII,
replacing, splitting, limits, wrong input, recipes, 120 random patterns on random texts, and 5 checksums of the results.
Then it takes a picture of each page and presses every button once.

| Platform | Checks passed | Failed | Buttons pressed | Where |
|---|---:|---:|---:|---|
| Windows x64 | 229 | 0 | 22 | a real PC (Windows 10), runtime 2024.14.4.268 |
| macOS arm64 | 229 | 0 | 22 | a real Mac mini (M1), runtime 2024.14.4.268 |
| Linux x64 | 229 | 0 | 22 | Ubuntu in a virtual machine on the Windows PC; the library is built on 22.04 |
| HTML5 (WebAssembly) | 229 | 0 | 22 | Edge without a window, on a Windows laptop |
| Android arm64 | 229 | 0 | 22 | the emulator on the Mac (Android 15) |
| iOS arm64 | 229 | 0 | 22 | the simulator (iOS 27.2) on the Mac |
| Android arm64, real phone | 229 | 0 | 22 | a Pixel 9 |
| iOS arm64, real phone | 229 | 0 | 22 | an iPhone 13 |

The 5 checksums are the same on every platform above.

- **The C++ alone:** 77 checks and one checksum of all results over 300 rounds of random patterns, the same on macOS arm64 and
  Linux x64 (`842c5086687ffcf2`). Also with the address and undefined behaviour sanitizers.

**Never tried:** the Android libraries for x86_64 and 32-bit ARM and the Intel half of the macOS library (built, but they
ran nowhere), tablets, Firefox, Safari and Chrome, games compiled with YYC.

On the real phones the speed agrees with the table above (ms, GML / GMRegex):

| | Pixel 9 | iPhone 13 |
|---|---:|---:|
| Count the numbers in a 60 KB text | 29.4 / **0.35** | 17.3 / **0.12** |
| Replace every number in a 60 KB text | 33.5 / **0.69** | 20.1 / **0.23** |
| Check 2,000 player names (2,000 calls) | 11.9 / 84.6 | 8.7 / 12.3 |
| Find 1,000 e-mail addresses (`regex_match_all`) | 3.6 / 141.0 | 2.4 / 19.1 |
| A runaway pattern stopped by the match limit | 11.7 | 11.9 |

A call into the extension costs about 40 microseconds on the Pixel 9 (JNI) and about 6 on the iPhone 13.

## Install

Copy these into your project: the extensions `GMRegex` and `ExtensionCore`, and the scripts `GMRegex_API`,
`GMRegex_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`. GameMaker 2024.14.

With the game, give the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

It adds to a game:

| | |
|---|---|
| Windows | 0.37 MB |
| macOS (Intel and Apple) | 0.99 MB |
| Linux | 0.53 MB (glibc 2.34 or newer: Ubuntu 22.04 and later) |
| iOS | 0.64 MB (the framework, zipped) |
| Android, for each kind of processor | 0.88 to 1.12 MB |
| HTML5 | 0.15 MB, 0.10 MB as it is sent (gzip) |

## Limits

- PCRE2's syntax is Perl's (as PHP's `preg_*`), which is close to JavaScript's and Python's but not the same in every corner.
- No just-in-time compiler: it is not allowed on iOS or in WebAssembly, and one engine everywhere gives the same results.
  Simple patterns over 60 KB still take well under a millisecond.
- Everything happens in the call; there is no work in the background.
- The default limits stop a search after about a million steps. Raise them with `regex_set_limits` for very large texts
  with complex patterns.
- Every call into the extension has a fixed price, highest on Android. Prefer one call over a long text to thousands of
  calls over tiny ones, and `regex_count_matches`, `regex_test` or `regex_replace` to `regex_match_all` when you don't need
  every match as a struct.
- Functions of the extension itself need all their arguments (the ones in `GMRegex_Tools` have optional ones).
- **GameMaker's own `string_copy` on HTML5** counts characters beyond U+FFFF (emoji) wrongly when it finds its start (runtime
  2024.14.4). GMRegex's positions agree with `string_length` and `string_char_at` there and on every other platform. To
  cut text at a match, use the match's `text` and `groups`, `regex_result_before`, or `string_char_at`.

## Other extensions

YoYo Games has no regular expression extension, and we found no maintained free one for current GameMaker on every
platform. We looked in December 2026 on GitHub, the GameMaker Marketplace, itch.io and the GameMaker forums, so one may
exist:

- **RegexGM** wraps a regex library for GameMaker Studio 1.4 only.
- The **Regular Expressions Bundle** on the Marketplace is old and for Windows, Android and iOS only.
- **GameMaker-Regex** on GitHub is written in GML and supports only part of the regular expression syntax.

## Demo

[source/GMRegex_gml/GMRegex.yyp](source/GMRegex_gml/GMRegex.yyp): a playground (type a pattern and a text and see the
matches marked, with groups, replace and split, and examples to press), speed against GML and the self-test. Every page
has a "Back to menu" button.

![Speed](docs/pictures/speed.png)

## Support

GMRegex is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE): free, also in games that you sell, with the credit line "Uses GMRegex by Kaguva Games". PCRE2 is used
under its BSD licence: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt). Its authors have nothing to do with GMRegex and
don't recommend it.
