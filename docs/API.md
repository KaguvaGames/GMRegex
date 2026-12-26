# GMRegex API

Every function starts with `regex_`. Most games need only the functions of the script **GMRegex_Tools** (the first table).
They take a compiled handle **or a pattern string**, and have optional arguments. A pattern given as a string is compiled
once and kept (up to 64 different strings; when there are more, they are all freed and compiled again as needed).

Positions count **characters from 1**, as `string_length` and `string_char_at` do, also for é, 日本 and emoji. Text is UTF-8.

Nothing crashes: a wrong pattern, a wrong handle or a runaway search gives a clear value (a negative `RegexError`, `false`,
`undefined`, `[]` or the text unchanged), and `regex_last_error_code()` / `regex_last_error()` say what happened.

In GML strings a backslash must be doubled: the pattern `\d+` is written `"\\d+"`. (Or use `@"\d+"`, GML's raw strings.)

## The everyday functions (script GMRegex_Tools)

| Function | Returns |
|---|---|
| `regex_compile(pattern, [flags])` | a handle (1 or more) to reuse, or a negative `RegexError`. Free it with `regex_free` |
| `regex_test(re, text, [start])` | `true` when the pattern matches anywhere from character `start` (default 1) |
| `regex_test_full(re, text)` | `true` when the pattern matches the **whole** text: `regex_test_full("\\d+", "123")` |
| `regex_match(re, text, [start])` | the first match as a struct (below), or `undefined` |
| `regex_match_all(re, text, [max])` | an array of match structs, at most `max` (0, the default: all). `[]` when none or after an error |
| `regex_find_all(re, text, [max], [group])` | an array of the **texts** of the matches (or of one group of each: "" where it took no part). The fastest way to collect matches. `[]` when none or after an error |
| `regex_test_many(re, strings, [full])` | an array of `true`/`false`, one for each string of the array `strings`: does the pattern match it (anywhere, or the whole string with `full` = `true`)? `[]` after an error |
| `regex_count_matches(re, text)` | how many matches; a negative `RegexError` after an error |
| `regex_replace(re, text, replacement, [max])` | the text with matches replaced (below). Unchanged when nothing matched or after an error |
| `regex_replace_with(re, text, func, [max])` | each match replaced by what `func(match)` returns (a string) |
| `regex_split(re, text, [max])` | an array of the pieces between matches; `max` limits the pieces and the last keeps the rest. `[]` after an error |
| `regex_error_name(code)` | a `RegexError` as words, for messages |

### The match struct

```gml
var m = regex_match("(?<y>\\d{4})-(?<m>\\d\\d)", "Due 2026-12-25!");
// m.text    "2026-12"          the whole match
// m.start   5                  its first character
// m.length  7                  in characters
// m.groups  ["2026-12", "2026", "12"]   groups[0] is the whole match, then group 1, 2, ...
// m.starts  [5, 5, 10]         a start of 0: that group took no part in the match (its text is "")
// m.lengths [7, 4, 2]
// m.named   { y: "2026", m: "12" }      named groups, by name
```

Read named groups with `m.named.y` or `m.named[$ "y"]`.

### Replacing

In the replacement text:

| | |
|---|---|
| `$0` or `$&` | the whole match |
| `$1`, `${1}` | group 1 (`${12}` for group 12) |
| `${name}` | the named group |
| `$$` | a dollar sign |

A group that took no part gives "". A replacement that names a group that doesn't exist fails with `BadReplacement` (only when
something matches). `regex_replace_count()` says how many matches the last replace replaced.

```gml
regex_replace("(\\w+)@(\\w+)", "me@home", "$2 at $1");              // "home at me"
regex_replace("(?<d>\\d+)px", "w: 10px; h: 4px", "${d} pixels");      // "w: 10 pixels; h: 4 pixels"
regex_replace_with("\\d+", "2 cats, 3 dogs", function(m) { return string(real(m.text) * 2); }); // "4 cats, 6 dogs"
```

### Splitting

```gml
regex_split(",\\s*", "a, b,c");      // ["a", "b", "c"]
regex_split("\\s+", "  two  words"); // ["", "two", "words"]
regex_split("", "abc");              // ["a", "b", "c"]
regex_split(",", "a,b,c", 2);        // ["a", "b,c"]
```

Like JavaScript's `split`: an empty match never makes an empty piece at the ends or right after a cut. Groups in the pattern
are not added to the pieces.

### Lists come back in one call

Each call into an extension has a fixed price: about 40 microseconds on Android (JNI), 6 on an iPhone, and more in a
browser. So a function that reads 1,000 results one call at a time pays it thousands of times. Since 1.1, every function
that gives a list asks the extension once:

- `regex_match_all`, `regex_match`, `regex_find_all` and `regex_split` get one string: a separator that doesn't occur in
  the text (a character from 1 to 31), then the texts and positions, which `string_split` cuts. GML then fills the
  structs. (If a text holds all 31 of those characters, they read one call per value as before. Same results.)
- `regex_test_many` sends all the strings in one string (joined with character 31) and gets the answers in one string.
- `regex_replace_with` reads the matches and the pieces between them in two calls, before your function runs.

```gml
var mails = regex_find_all("[\\w.+-]+@[\\w-]+\\.[\\w.]+", text);     // ["ana@kaguva.games", ...]
var keys  = regex_find_all("(\\w+)=", "a=1 b=2", 0, 1);               // ["a", "b"]
var ok    = regex_test_many("[A-Za-z]\\w{2,15}", names, true);        // [true, false, ...]
```

Why this way: the results are what GML code would build anyway (arrays of strings, structs), and the cutting happens inside
the runner's own `string_split`. JSON and `json_parse` were tried first: `json_parse` took longer than filling the same
structs in GML. A buffer would also be one call, but reading it back is a GML loop of `buffer_read` too.

## Flags

Add them: `regex_compile("^\\w+", RegexFlag.Caseless + RegexFlag.Multiline)`. The same can be written at the start of a
pattern: `(?i)`, `(?m)`, `(?s)`, `(?x)`, `(?U)`, `(?n)`.

| `RegexFlag.` | | |
|---|---|---|
| `None` | 0 | |
| `Caseless` | 1 | `(?i)` a matches A. Letters beyond ASCII (é and É) too |
| `Multiline` | 2 | `(?m)` `^` and `$` match at every line, not only at the start and end of the text |
| `DotAll` | 4 | `(?s)` `.` matches line breaks too |
| `Extended` | 8 | `(?x)` spaces in the pattern are ignored and `#` starts a comment |
| `Unicode` | 16 | `\w \d \s \b` and `[[:alpha:]]` follow Unicode (letters of every language), not only ASCII |
| `Ungreedy` | 32 | `(?U)` quantifiers take as little as they can |
| `Anchored` | 64 | match only at the start position |
| `Literal` | 128 | the pattern is plain text. Only `Caseless` and `Anchored` still apply |
| `NoAutoCapture` | 256 | `(?n)` plain `( )` don't capture; named groups still do |

Without `Unicode`, `\w` is `[A-Za-z0-9_]`, but `.` and `[^x]` always take one whole character (never part of é or 😀), and
`\p{L}`, `\p{Han}` and so on always work. Line breaks: `$` and `.` know `\n`, `\r` and `\r\n`; `\R` matches any line break.

## Errors

| `RegexError.` | | |
|---|---|---|
| `Ok` | 0 | |
| `InvalidHandle` | -1 | no such pattern (freed, or never made) |
| `InvalidArgument` | -2 | for example a start of 0 or a negative max |
| `OutOfMemory` | -3 | |
| `BadPattern` | -4 | the pattern is wrong. `regex_last_error()` says why, `regex_last_error_offset()` at which character |
| `TooComplex` | -5 | the search hit a limit (below) |
| `BadReplacement` | -6 | the replacement text is wrong |
| `NotReady` | -7 | HTML5 only: the WebAssembly part is still loading (see `regex_is_ready`) |
| `Failed` | -8 | anything else; `regex_last_error()` says what |

```gml
var re = regex_compile("(abc");
if (re < 0) show_debug_message(regex_last_error()); // "missing closing parenthesis (at character 5 of the pattern)"
```

## Limits against runaway patterns

Some patterns try an enormous number of ways before they give up: `^(a+)+$` on "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa!". Every
search has limits, and a search that reaches one stops with `TooComplex` instead of freezing the game.

| | |
|---|---|
| `regex_set_limits(match_limit, depth_limit, heap_limit_kb)` | for every search from now on; 0 keeps a limit as it is |
| `regex_get_match_limit()` | steps of the matcher, default 1,000,000 (about 5 to 50 ms) |
| `regex_get_depth_limit()` | nested backtracking, default 10,000 |
| `regex_get_heap_limit()` | memory for backtracking in KiB, default 16,384 |

## Everything else

| Function | |
|---|---|
| `regex_get_version()` | "GMRegex 1.0.0" |
| `regex_library_version()` | PCRE2's version, "10.50 ..." |
| `regex_is_ready()` | always `true`, except on HTML5 for a moment while the game starts |
| `regex_last_error_code()`, `regex_last_error()`, `regex_last_error_offset()` | about the last call: a `RegexError`, a message ("" when it worked), and after `BadPattern` the character of the pattern |
| `regex_free(re)` | frees a compiled pattern: `Ok` or `InvalidHandle` |
| `regex_free_all()` | frees every pattern and result. Runs by itself when the game ends |
| `regex_count()` | how many compiled patterns exist |
| `regex_exists(re)` | |
| `regex_get_pattern(re)`, `regex_get_flags(re)` | as compiled |
| `regex_group_count(re)` | capture groups, not counting group 0; -1 for a wrong handle |
| `regex_group_name(re, group)`, `regex_group_index(re, name)` | "" or -1 when there is none |
| `regex_escape(text)` | the text with a backslash before every character that has a meaning in a pattern, to search for it as it is: `regex_escape("1+1=2?")` gives `"1\+1\=2\?"` |
| `regex_replace_count()` | matches replaced by the last replace |

### The functions behind GMRegex_Tools

They take handles only and need all their arguments. They keep their results in the extension, so reading them
creates no structs: useful for searching large texts every step.

| Function | |
|---|---|
| `__regex_compile(pattern, flags)` | |
| `__regex_test(re, text, start)`, `__regex_test_full(re, text)` | |
| `__regex_exec(re, text, start, max)` | searches and keeps the matches as the results: their number, or a negative `RegexError` |
| `__regex_replace(re, text, replacement, max)` | "" after an error |
| `__regex_split(re, text, max)` | keeps the pieces as the results (read them with `regex_result_text(i, 0)`) |
| `regex_result_count()` | results of the last `__regex_exec` or `__regex_split` |
| `regex_result_groups()` | groups per result, counting group 0 |
| `regex_result_start(i, group)`, `regex_result_length(i, group)`, `regex_result_text(i, group)` | of result `i` (from 0); a start of 0: the group took no part |
| `regex_result_named(i, name)` | the text of a named group of result `i` |
| `regex_result_before(i)` | the text before result `i`, from the end of the result before it (or the start of the text); with `i = regex_result_count()`, the text after the last one |
| `__regex_results_list(group)` | the text of one group of every result in one string: a separator (a character from 1 to 31 not in the text), then each text after a separator. Group -1: the pieces between the results; group -2: the group names, then text, start and length of every group of every result. "" when every such character is in the text |
| `__regex_test_many(re, list, full)` | tests each item of `list` (its first character is the separator between the items): "1" or "0" for each, joined with commas |

```gml
// every number in a long text, without making structs
var n = __regex_exec(re_number, text, 1, 0);
for (var i = 0; i < n; i++) total += real(regex_result_text(i, 0));
```

## The syntax, in short

PCRE2 understands the syntax of Perl, the same as PHP's `preg_*` functions (most of JavaScript's and Python's too). The
whole reference: https://www.pcre.org/current/doc/html/pcre2pattern.html. The usual parts:

| | |
|---|---|
| `.` | any character (not a line break, unless `DotAll`) |
| `\d \w \s` / `\D \W \S` | a digit, a word character, a space / anything else |
| `[abc] [^abc] [a-z]` | one of, none of, a range |
| `\p{L} \p{Lu} \p{Han} \p{Greek}` | Unicode letters, capitals, Chinese characters, Greek |
| `^ $` | start and end (of each line with `Multiline`) |
| `\b` | a word boundary |
| `* + ? {2} {2,5}` | repeats; add `?` to take as little as possible: `.*?` |
| `a\|b` | either |
| `( )` `(?: )` `(?<name> )` | a group that captures, one that doesn't, a named group |
| `\1` `\k<name>` | the same text again as a group took: `\b(\w+) \1\b` finds doubled words |
| `(?= ) (?! ) (?<= ) (?<! )` | followed by, not followed by, preceded by, not preceded by |
| `(?i)` ... | flags inside the pattern |

Not included: PCRE2's just-in-time compiler (not allowed on iOS and in WebAssembly; the same engine everywhere instead), and
`\C` (a single byte, which can cut a character in half).
