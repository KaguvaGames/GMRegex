// The self-test: every function, wrong input, runaway patterns, random patterns on random text, and checksums of results that
// must be the same on every platform. rx_tests_step does one part in each frame.

#macro RX_CHECKS 258 // all checks of the self-test: a run that leaves something out is no pass

function rx_tests_start()
{
    global.rx_state = {
        lines: [], passed: 0, failed: 0, bad: 0, done: false, part: "", index: -1, began: current_time, sums: [],
        parts: [
            ["Basics", rx_basics], ["Compiling", rx_compiling], ["Bad patterns", rx_bad_patterns], ["Searching", rx_searching],
            ["Flags", rx_flags], ["Groups", rx_groups], ["Positions", rx_positions], ["Replacing", rx_replacing],
            ["Splitting", rx_splitting], ["All in one call", rx_bulk], ["Escaping", rx_escaping], ["Limits", rx_limits], ["Wrong input", rx_wrong],
            ["Recipes", rx_recipes], ["Random patterns", rx_random], ["Checksums", rx_checksums], ["Nothing left over", rx_left]]
    };
}
function rx_tests_step()
{
    var _t = global.rx_state;
    if (_t.done) return;
    if (!regex_is_ready()) return;
    if (_t.index >= 0) rx_log($"{_t.part}: {_t.failed == _t.bad ? "ok" : "FAILED"}");
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.done = true;
        rx_log($"{_t.passed} checks passed, {_t.failed} failed, {(current_time - _t.began) / 1000} seconds");
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.bad = _t.failed;
    _t.parts[_t.index][1]();
}
function rx_log(_line)
{
    array_push(global.rx_state.lines, _line);
    show_debug_message("GRX: " + _line);
}
function rx_ok(_good, _what)
{
    if (_good)
    {
        global.rx_state.passed++;
        return true;
    }
    global.rx_state.failed++;
    if (global.rx_state.failed - global.rx_state.bad <= 20) rx_log($"  FAILED {global.rx_state.part}: {_what}   [{regex_last_error()}]");
    return false;
}
function rx_same(_value, _expected, _what) { return rx_ok(is_array(_expected) ? is_array(_value) && array_equals(_value, _expected) : _value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
/// _value is this RegexError, and the extension says so in words too
function rx_error(_value, _expected, _what)
{
    var _code = regex_last_error_code();
    return rx_ok(_code == _expected && regex_last_error() != "" && (!is_numeric(_value) || _value == _expected || _value <= 0), $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// Every match as "start+length=text" in characters, joined with ";", for comparing and checksums
function rx_all(_re, _text)
{
    var _all = regex_match_all(_re, _text), _out = "";
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _m = _all[_i];
        _out += (_i > 0 ? ";" : "") + $"{_m.start}+{_m.length}={_m.text}";
        for (var _g = 1; _g < array_length(_m.groups); _g++) _out += $"|{_m.starts[_g]}+{_m.lengths[_g]}={_m.groups[_g]}";
    }
    return _out;
}
/// _len characters of _text from _start, read with string_char_at (string_copy of the HTML5 runner counts emoji wrong)
function rx_copy(_text, _start, _len)
{
    var _out = "";
    for (var _i = 0; _i < _len; _i++) _out += string_char_at(_text, _start + _i);
    return _out;
}
function rx_sum(_name, _text) { array_push(global.rx_state.sums, [_name, md5_string_utf8(_text)]); }

// ------------------------------------------------------------------------------------------------------------- parts

function rx_basics()
{
    rx_same(regex_get_version(), "GMRegex 1.1.0", "version");
    rx_same(string_copy(regex_library_version(), 1, 5), "10.50", "PCRE2's version");
    rx_ok(regex_is_ready(), "ready");
    rx_same(regex_get_match_limit(), 1000000, "default match limit");
    rx_same(regex_get_depth_limit(), 10000, "default depth limit");
    rx_same(regex_get_heap_limit(), 16384, "default heap limit");
    rx_same(regex_last_error_code(), RegexError.Ok, "no error at the start");
    rx_same(regex_error_name(RegexError.TooComplex), "TooComplex", "error names");
}

function rx_compiling()
{
    var _before = regex_count();
    var _re = regex_compile("(\\d+)-(?<word>[a-z]+)");
    rx_ok(_re > 0 && regex_exists(_re), "compile gives a handle");
    rx_same(regex_count(), _before + 1, "counted");
    rx_same(regex_get_pattern(_re), "(\\d+)-(?<word>[a-z]+)", "pattern kept");
    rx_same(regex_get_flags(_re), 0, "flags kept");
    rx_same(regex_group_count(_re), 2, "two groups");
    rx_same(regex_group_name(_re, 1), "", "group 1 has no name");
    rx_same(regex_group_name(_re, 2), "word", "group 2 is named");
    rx_same(regex_group_index(_re, "word"), 2, "index of a name");
    rx_same(regex_group_index(_re, "nope"), -1, "index of no such name");
    var _re2 = regex_compile("x", RegexFlag.Caseless + RegexFlag.Multiline);
    rx_ok(_re2 > 0 && _re2 != _re, "a second handle");
    rx_same(regex_get_flags(_re2), RegexFlag.Caseless + RegexFlag.Multiline, "its flags");
    rx_ok(regex_test(_re2, "aXb"), "reusable handle 1");
    rx_ok(regex_test(_re2, "x"), "reusable handle 2");
    rx_ok(!regex_test(_re2, "abc"), "reusable handle 3");
    rx_same(regex_free(_re2), RegexError.Ok, "free");
    rx_ok(!regex_exists(_re2), "gone");
    rx_error(regex_free(_re2), RegexError.InvalidHandle, "free twice");
    rx_ok(!regex_test(_re2, "x"), "freed handle finds nothing");
    rx_same(regex_last_error_code(), RegexError.InvalidHandle, "freed handle error");
    regex_free(_re);
    rx_same(regex_count(), _before, "count back");
    var _lit = regex_compile("a.b", RegexFlag.Literal + RegexFlag.Multiline);
    rx_same(regex_get_flags(_lit), RegexFlag.Literal, "Literal keeps only Caseless and Anchored");
    rx_same(rx_all(_lit, "axb a.b"), "5+3=a.b", "literal pattern");
    regex_free(_lit);
    rx_same(regex_group_count(regex_compile("")), 0, "empty pattern compiles");
}

function rx_bad_patterns()
{
    var _cases = [
        ["(abc", "missing closing parenthesis", 5], ["a{3,1}", "numbers out of order", -1], ["[z-a]", "range out of order", -1],
        ["*a", "quantifier does not follow", 2], ["(?<n>a)(?<n>b)", "same name", -1], ["\\", "\\ at end of pattern", 2],
        ["(?<1x>a)", "name", -1], ["a)", "unmatched closing parenthesis", 3], ["[abc", "missing terminating ]", 5],
        ["\\C", "\\C is disabled", -1], ["éé(", "missing closing parenthesis", 4], ["\\k<zz>", "non-existent", -1]];
    for (var _i = 0; _i < array_length(_cases); _i++)
    {
        var _c = _cases[_i];
        var _h = regex_compile(_c[0]);
        var _code = regex_last_error_code(), _msg = regex_last_error(), _at = regex_last_error_offset();
        rx_ok(_h == RegexError.BadPattern && _code == RegexError.BadPattern && string_pos(_c[1], _msg) > 0 && (_at == _c[2] || (_c[2] < 0 && _at >= 1 && _at <= string_length(_c[0]) + 1)),
            $"bad pattern {_c[0]}: handle {_h}, code {_code}, \"{_msg}\" at {_at}, expected at {_c[2]}");
    }
    rx_error(regex_compile("a", 1 << 12), RegexError.InvalidArgument, "unknown flag");
    rx_error(regex_compile("a", -1), RegexError.InvalidArgument, "negative flags");
    rx_error(regex_compile("a", 1.5), RegexError.InvalidArgument, "flags with a fraction");
    // a bad pattern as a string to the tools: a clear value, every time
    rx_ok(!regex_test("(", "("), "bad pattern string: false");
    rx_same(regex_last_error_code(), RegexError.BadPattern, "bad pattern string: code");
    rx_same(regex_match("(", "x"), undefined, "bad pattern string: no match");
    rx_same(regex_match_all("[", "x"), [], "bad pattern string: no matches");
    rx_same(regex_replace("(", "abc", "x"), "abc", "bad pattern string: text unchanged");
    rx_same(regex_split("(", "a,b"), [], "bad pattern string: split gives []");
    rx_ok(regex_compile("ok") > 0 && regex_last_error_code() == RegexError.Ok && regex_last_error() == "" && regex_last_error_offset() == 0, "error cleared by a good call");
}

function rx_searching()
{
    rx_ok(regex_test("\\d", "abc1"), "test finds");
    rx_ok(!regex_test("\\d", "abc"), "test doesn't find");
    rx_ok(!regex_test("\\d", "1abc", 2), "test from a start");
    rx_ok(regex_test("\\d", "ab1c", 3), "test from a start 2");
    rx_ok(regex_test_full("\\d+", "123"), "full match");
    rx_ok(!regex_test_full("\\d+", "123a"), "not a full match");
    rx_ok(regex_test_full("a|ab", "ab"), "full match tries the other way");
    rx_ok(regex_test_full("", ""), "empty full match");
    var _m = regex_match("\\d+", "abc 123 45");
    rx_ok(is_struct(_m), "match gives a struct");
    rx_same(_m.text, "123", "match text");
    rx_same(_m.start, 5, "match start");
    rx_same(_m.length, 3, "match length");
    rx_same(_m.groups, ["123"], "only group 0");
    rx_same(regex_match("\\d+", "abc"), undefined, "no match is undefined");
    rx_same(regex_last_error_code(), RegexError.Ok, "no match is no error");
    _m = regex_match("\\d+", "abc 123 45", 6);
    rx_same(_m.text, "23", "match from a start inside a number");
    _m = regex_match("\\d+", "abc 123 45", 8);
    rx_same(_m.start, 9, "match from a later start");
    rx_same(regex_match("x", "abc", 4), undefined, "start at the end");
    var _end = regex_match("$", "abc", 4);
    rx_same(is_struct(_end) ? _end.start : -1, 4, "empty match at the end");
    rx_same(regex_match("x", "abc", 99), undefined, "start past the end");
    rx_same(rx_all("\\d+", "a1b22c333"), "2+1=1;4+2=22;7+3=333", "match all");
    rx_same(array_length(regex_match_all("\\d", "1 2 3 4 5", 3)), 3, "match all with a maximum");
    rx_same(regex_count_matches("o", "foo boo"), 4, "count");
    rx_same(regex_count_matches("z", "foo"), 0, "count none");
    rx_same(rx_all("x*", "axb"), "1+0=;2+1=x;3+0=;4+0=", "empty matches step on");
    rx_same(rx_all("", "ab"), "1+0=;2+0=;3+0=", "empty pattern");
    rx_same(rx_all("\\bcat\\b", "cat concat cat."), "1+3=cat;12+3=cat", "word boundaries");
    rx_same(rx_all("(?<=\\$)\\d+", "$10 and $200"), "2+2=10;10+3=200", "look behind");
    rx_same(rx_all("\\d+(?= px)", "10 px 20 em"), "1+2=10", "look ahead");
    rx_same(rx_all("(\\w+) \\1", "the the cat"), "1+7=the the|1+3=the", "back reference");
    rx_same(rx_all("\\p{Greek}+", "abc αβγ"), "5+3=αβγ", "script property");
    // a handle and results: the low-level functions
    var _re = regex_compile("(a)(b)?");
    rx_same(__regex_exec(_re, "ab a", 1, 0), 2, "exec");
    rx_same(regex_result_count(), 2, "result count");
    rx_same(regex_result_groups(), 3, "groups per result");
    rx_same(regex_result_text(1, 0), "a", "result text");
    rx_same(regex_result_start(1, 2), 0, "group that took no part: start 0");
    rx_same(regex_result_text(1, 2), "", "group that took no part: no text");
    rx_same(regex_result_text(5, 0), "", "result that doesn't exist");
    rx_same(regex_result_start(0, 9), 0, "group that doesn't exist");
    regex_free(_re);
}

function rx_flags()
{
    rx_same(rx_all("hello", "HeLLo hello"), "7+5=hello", "case counts");
    rx_same(rx_all("(?i)hello", "HeLLo hello"), "1+5=HeLLo;7+5=hello", "inline caseless");
    var _re = regex_compile("hello", RegexFlag.Caseless);
    rx_same(rx_all(_re, "HeLLo hello"), "1+5=HeLLo;7+5=hello", "caseless");
    regex_free(_re);
    _re = regex_compile("é", RegexFlag.Caseless);
    rx_same(rx_all(_re, "É é"), "1+1=É;3+1=é", "caseless beyond ASCII");
    regex_free(_re);
    _re = regex_compile("^\\w+$", RegexFlag.Multiline);
    rx_same(rx_all(_re, "one\ntwo\r\nthree"), "1+3=one;5+3=two;10+5=three", "multiline, with Windows line ends");
    regex_free(_re);
    rx_same(rx_all("^\\w+$", "one\ntwo"), "", "not multiline");
    rx_same(rx_all("a.c", "a\nc abc"), "5+3=abc", "dot stops at a line break");
    _re = regex_compile("a.c", RegexFlag.DotAll);
    rx_same(rx_all(_re, "a\nc abc"), "1+3=a\nc;5+3=abc", "dot all");
    regex_free(_re);
    _re = regex_compile("a b # a comment\n c", RegexFlag.Extended);
    rx_same(rx_all(_re, "abc"), "1+3=abc", "extended");
    regex_free(_re);
    rx_same(rx_all("\\w+", "añb"), "1+1=a;3+1=b", "\\w is ASCII by default");
    _re = regex_compile("\\w+", RegexFlag.Unicode);
    rx_same(rx_all(_re, "añb über"), "1+3=añb;5+4=über", "\\w with Unicode");
    regex_free(_re);
    _re = regex_compile("a+", RegexFlag.Ungreedy);
    rx_same(rx_all(_re, "aaa"), "1+1=a;2+1=a;3+1=a", "ungreedy");
    regex_free(_re);
    _re = regex_compile("b", RegexFlag.Anchored);
    rx_ok(!regex_test(_re, "abc") && regex_test(_re, "bc") && regex_test(_re, "abc", 2), "anchored");
    regex_free(_re);
    _re = regex_compile("(a)(?<n>b)", RegexFlag.NoAutoCapture);
    rx_same(rx_all(_re, "ab"), "1+2=ab|2+1=b", "no auto capture");
    regex_free(_re);
    rx_same(rx_all("\\R", "a\r\nb\nc"), "2+2=\r\n;5+1=\n", "any line break");
}

function rx_groups()
{
    var _m = regex_match("(?<year>\\d{4})-(?<month>\\d\\d)-(?<day>\\d\\d)", "Due 2026-12-25.");
    rx_same(_m.groups, ["2026-12-25", "2026", "12", "25"], "group texts");
    rx_same(_m.starts, [5, 5, 10, 13], "group starts");
    rx_same(_m.lengths, [10, 4, 2, 2], "group lengths");
    rx_same(_m.named.year, "2026", "named year");
    rx_same(_m.named.month, "12", "named month");
    rx_same(_m.named[$ "day"], "25", "named day by name");
    _m = regex_match("(a)|(b)", "b");
    rx_same(_m.groups, ["b", "", "b"], "a group that took no part is empty");
    rx_same(_m.starts, [1, 0, 1], "and starts at 0");
    _m = regex_match("(?:x)(y)", "xy");
    rx_same(_m.groups, ["xy", "y"], "non-capturing group");
    _m = regex_match("(?|(a)|(b))", "b");
    rx_same(_m.groups, ["b", "b"], "branch reset");
    var _re = regex_compile("(?<k>\\w+)=(?<v>\\w*)");
    rx_same(__regex_exec(_re, "a=1 b= c=3", 1, 0), 3, "named exec");
    rx_same(regex_result_named(0, "k") + regex_result_named(1, "k") + regex_result_named(2, "v"), "ab3", "result by name");
    rx_same(regex_result_named(1, "v"), "", "empty named group");
    rx_same(regex_result_named(0, "zz"), "", "no such name");
    regex_free(_re);
    var _all = regex_match_all("(\\w)(\\d)?", "a1b");
    rx_same(array_length(_all), 2, "optional group, two matches");
    rx_same(_all[1].groups, ["b", "b", ""], "optional group missing in the second");
}

function rx_positions()
{
    // positions count characters, as string_length and string_char_at do, also beyond ASCII
    var _texts = ["añb über Ω", "日本語のテキスト 123", "a😀b 😀😀 c", "é\r\nü\n", "ß ẞ ss", "x😀"];
    var _good = true, _n = 0;
    for (var _i = 0; _i < array_length(_texts); _i++)
    {
        var _all = regex_match_all(".", _texts[_i]);
        for (var _j = 0; _j < array_length(_all); _j++)
        {
            var _m = _all[_j];
            if (rx_copy(_texts[_i], _m.start, _m.length) != _m.text)
            {
                if (_good) rx_log($"  first difference: text {_i}, match {_j} at {_m.start}+{_m.length}: \"{_m.text}\", the text there \"{rx_copy(_texts[_i], _m.start, _m.length)}\"");
                _good = false;
            }
            _n++;
        }
        var _words = regex_match_all("\\S+", _texts[_i]);
        for (var _j = 0; _j < array_length(_words); _j++) if (rx_copy(_texts[_i], _words[_j].start, _words[_j].length) != _words[_j].text)
        {
            if (_good) rx_log($"  first difference: text {_i}, word {_j} at {_words[_j].start}+{_words[_j].length}, its length {string_length(_words[_j].text)}");
            _good = false;
        }
    }
    rx_ok(_good && _n == 40, $"the characters at every match are its text ({_n} characters)");
    var _a = regex_match("😀+", "ab😀😀c"), _b = regex_match("[😀-😂]", "x😁");
    rx_same(_a.text, "😀😀", "emoji are characters");
    rx_same(_b.text, "😁", "emoji in a class");
    var _e = regex_match(".", "😀");
    rx_same(string_length(_e.text), string_length("😀"), "an emoji's length is GameMaker's");
    var _m = regex_match("c", "a😀b😀c");
    rx_same(string_char_at("a😀b😀c", _m.start), "c", "start after emoji");
    var _c = regex_match("é", "aé", 2), _d = regex_match("b", "😀b", string_length("😀") + 1);
    rx_same(is_struct(_c) ? _c.text : "", "é", "start before an accent");
    rx_same(is_struct(_d) ? _d.text : "", "b", "start after an emoji");
    rx_same(regex_replace("😀", "a😀b😀", "🎉"), "a🎉b🎉", "replace emoji");
    rx_same(regex_split("😀", "a😀b😀c"), ["a", "b", "c"], "split at emoji");
    rx_same(regex_replace_with("b", "a😀b 😀😀 c b", function(_m) { return "B"; }), "a😀B 😀😀 c B", "replace with a function after emoji");
    var _hb = regex_compile("\\d+"), _nb = __regex_exec(_hb, "x1yy22z", 1, 0);
    rx_same(regex_result_before(0) + "|" + regex_result_before(1) + "|" + regex_result_before(_nb) + "|" + regex_result_before(_nb + 1), "x|yy|z|", "the text between results");
    regex_free(_hb);
    var _re = regex_compile("(é)(");
    rx_same(regex_last_error_offset(), 5, "error position counts characters");
}

function rx_replacing()
{
    rx_same(regex_replace("\\d+", "a1b22", "#"), "a#b#", "replace all");
    rx_same(regex_replace_count(), 2, "replace count");
    rx_same(regex_replace("\\d+", "a1b22", "#", 1), "a#b22", "replace first");
    rx_same(regex_replace_count(), 1, "replace count 1");
    rx_same(regex_replace("(\\w+)@(\\w+)", "me@home", "$2 at $1"), "home at me", "groups");
    rx_same(regex_replace("(\\w+)@(\\w+)", "me@home", "${2}x"), "homex", "group in braces");
    rx_same(regex_replace("(?<w>\\w+)", "hi you", "<${w}>"), "<hi> <you>", "named group");
    rx_same(regex_replace("x", "axb", "$$"), "a$b", "dollar");
    rx_same(regex_replace("b", "abc", "[$0][$&]"), "a[b][b]c", "whole match");
    rx_same(regex_replace("(a)|b", "ab", "[$1]"), "[a][]", "a group that took no part");
    rx_same(regex_replace("x*", "abc", "-"), "-a-b-c-", "empty matches");
    rx_same(regex_replace("q", "abc", "-"), "abc", "no match");
    rx_same(regex_replace_count(), 0, "replace count 0");
    rx_same(regex_replace("^", "a\nb", "> "), "> a\nb", "start only");
    var _re = regex_compile("^", RegexFlag.Multiline);
    rx_same(regex_replace(_re, "a\nb", "> "), "> a\n> b", "every line");
    regex_free(_re);
    _re = regex_compile("b");
    rx_same(regex_replace(_re, "abc", "$9"), "abc", "group that doesn't exist: unchanged");
    rx_same(regex_last_error_code(), RegexError.BadReplacement, "group that doesn't exist: error");
    rx_same(__regex_replace(_re, "abc", "${nope}", 0), "", "name that doesn't exist: \"\" from the extension");
    rx_same(regex_last_error_code(), RegexError.BadReplacement, "name that doesn't exist: error");
    regex_free(_re);
    rx_same(regex_replace("ö", "aöb", "Ω"), "aΩb", "UTF-8");
    rx_same(regex_replace_with("\\d+", "2 cats and 10 dogs", function(_m) { return string(real(_m.text) * 2); }), "4 cats and 20 dogs", "replace with a function");
    rx_same(regex_replace_with("(?<n>\\w)\\w*", "hello big world", function(_m) { return string_upper(_m.named.n) + string_delete(_m.text, 1, 1); }), "Hello Big World", "replace with a function and names");
    rx_same(regex_replace_with("z", "abc", function(_m) { return "!"; }), "abc", "replace with a function, no match");
}

function rx_splitting()
{
    rx_same(regex_split(",\\s*", "a, b,c"), ["a", "b", "c"], "split");
    rx_same(regex_split(",", ",a,"), ["", "a", ""], "empty pieces at the ends");
    rx_same(regex_split("", "abc"), ["a", "b", "c"], "split into characters");
    rx_same(regex_split("x*", "axbc"), ["a", "b", "c"], "empty matches");
    rx_same(regex_split(",", "a,b,c,d", 2), ["a", "b,c,d"], "at most two pieces");
    rx_same(regex_split(",", ""), [""], "empty text");
    rx_same(regex_split("q", "abc"), ["abc"], "no match");
    rx_same(regex_split("\\s+", "  one two   three "), ["", "one", "two", "three", ""], "spaces");
    rx_same(regex_split("\\R", "l1\r\nl2\nl3"), ["l1", "l2", "l3"], "lines");
    rx_same(regex_result_count(), 3, "pieces as results");
    rx_same(regex_result_start(2, 0), 8, "position of a piece");
}

/// A match struct as one line (named groups in name order), to compare the two ways of reading results
function rx_struct(_m)
{
    var _out = $"{_m.text}@{_m.start}+{_m.length}";
    for (var _g = 0; _g < array_length(_m.groups); _g++) _out += $"|{_m.groups[_g]}@{_m.starts[_g]}+{_m.lengths[_g]}";
    var _names = variable_struct_get_names(_m.named);
    array_sort(_names, true);
    for (var _i = 0; _i < array_length(_names); _i++) _out += $"|{_names[_i]}={_m.named[$ _names[_i]]}";
    return _out;
}
function rx_structs(_all)
{
    var _out = $"{array_length(_all)}:";
    for (var _i = 0; _i < array_length(_all); _i++) _out += rx_struct(_all[_i]) + "\n";
    return _out;
}

/// Lists in one call (GMRegex 1.1): regex_match_all, regex_find_all, regex_split and regex_test_many get one string that
/// string_split cuts. Each must give what one call per value gives, also when the text holds every possible separator
function rx_bulk()
{
    var _ctl = "";
    for (var _c = 1; _c < 32; _c++) _ctl += chr(_c); // every character that can be a separator
    var _cases = [
        ["(?<w>\\w+)|(\\d)", "Uses GMRegex, 2026"], ["(a)|(b)", "abab"], ["(?J)(?<x>a)|(?<x>b)", "ab"],
        ["(.)(\\d)?", "q\"\\\t1é😀\n"], ["\\S+", "añb 😀x 日本"], ["x*", "axxb"], ["(?<k>\\w+)=(?<v>\\w*)", "a=1 b= c=3"],
        ["\\w+|[\\x01-\\x1f]", "ab" + _ctl + "cd"]];
    var _finds = true;
    for (var _i = 0; _i < array_length(_cases); _i++)
    {
        var _p = _cases[_i][0], _t = _cases[_i][1];
        var _each = __regex_match_all_each(_p, _t);
        rx_same(rx_structs(regex_match_all(_p, _t)), rx_structs(_each), $"match all in one call: /{_p}/");
        var _texts = array_create(array_length(_each));
        for (var _j = 0; _j < array_length(_each); _j++) _texts[_j] = _each[_j].text;
        if (!array_equals(regex_find_all(_p, _t), _texts)) { _finds = false; rx_log($"  find all differs: /{_p}/"); }
    }
    rx_ok(_finds, "find all gives the texts of match all");
    // broken UTF-8 (a byte 255; a browser makes it U+FFFD)
    // 16 bytes of zeros: the HTML5 runner reads a byte 255 as the start of a long character and would read past a 4-byte buffer
    var _b = buffer_create(16, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 0, 16);
    buffer_write(_b, buffer_u8, 97); buffer_write(_b, buffer_u8, 255); buffer_write(_b, buffer_u8, 98); buffer_write(_b, buffer_u8, 0);
    var _broken = buffer_peek(_b, 0, buffer_string);
    buffer_delete(_b);
    rx_same(rx_structs(regex_match_all("[ab]", _broken)), rx_structs(__regex_match_all_each("[ab]", _broken)), "broken UTF-8, match all");
    var _each = __regex_match_all_each("[ab]", _broken), _texts = [];
    for (var _i = 0; _i < array_length(_each); _i++) array_push(_texts, _each[_i].text);
    rx_same(regex_find_all("[ab]", _broken), _texts, "broken UTF-8, find all");
    // Android passes strings through Java, which cuts a text at its first broken byte: there only "a" arrives
    rx_log($"  broken UTF-8: {array_length(_texts)} of 2 letters reached the extension");

    rx_same(regex_find_all("\\d+", "a1 b22 c"), ["1", "22"], "find all");
    rx_same(regex_find_all("(\\w)(\\d)?", "a1b", 0, 2), ["1", ""], "find all of a group");
    rx_same(regex_find_all("\\d", "1234", 2), ["1", "2"], "find at most two");
    rx_same(regex_find_all("\\d", "abc"), [], "find nothing");
    rx_error(regex_find_all("(a)", "a", 0, 2), RegexError.InvalidArgument, "find all of a group that isn't there");
    var _want = ["ab"];
    for (var _c = 1; _c < 32; _c++) array_push(_want, chr(_c));
    array_push(_want, "cd");
    rx_same(regex_find_all("\\w+|[\\x01-\\x1f]", "ab" + _ctl + "cd"), _want, "find all in a text with every separator character");
    rx_same(regex_split(",", "a," + _ctl + ",b"), ["a", _ctl, "b"], "split a text with every separator character");
    rx_same(regex_split("\\s", "😀 é\tx"), ["😀", "é", "x"], "split beyond ASCII");
    rx_same(regex_replace_with("\\d", "a1" + _ctl + "2😀", function(_m) { return $"<{_m.start}>"; }), "a<2>" + _ctl + "<34>😀", "replace with a function, every separator character");

    var _names = ["Player_1", "1bad", "ab", "Ana", "x😀yz", ""];
    rx_same(regex_test_many("[A-Za-z][A-Za-z0-9_]{2,15}", _names, true), [true, false, false, true, false, false], "test many, whole strings");
    rx_same(regex_test_many("\\d", _names), [true, true, false, false, false, false], "test many, anywhere");
    rx_same(regex_test_many("a", []), [], "test an empty list");
    rx_same(regex_test_many("a", ["a" + chr(31) + "b", "b", "a"]), [true, false, true], "a string that holds the separator");
    rx_same(regex_test_many("^\\d+$", [12, "x"]), [true, false], "a number in the list");
    rx_error(regex_test_many(99999, ["a"]), RegexError.InvalidHandle, "test many with no handle");
    rx_same(regex_test_many("^(a+)+$", ["aa", string_repeat("a", 30) + "!", "a"]), [true, false, true], "a runaway string counts as false");
    rx_same(regex_last_error_code(), RegexError.TooComplex, "and the error says TooComplex");
    var _many = [], _re = regex_compile("[A-Za-z][A-Za-z0-9_]{2,15}");
    for (var _i = 0; _i < 2000; _i++) array_push(_many, _i mod 5 == 0 ? $"bad name {_i}" : $"Player_{_i}");
    var _one = regex_test_many(_re, _many, true), _same = array_length(_one) == 2000;
    for (var _i = 0; _i < 2000 && _same; _i++) if (_one[_i] != regex_test_full(_re, _many[_i])) _same = false;
    regex_free(_re);
    rx_ok(_same, "2,000 names in one call, the same as one call each");
}

function rx_escaping()
{
    var _t = "1+1=2? (yes) [ok] {x} a.b $5 ^_^ \\o/ |#";
    var _e = regex_escape(_t);
    rx_same(_e, "1\\+1\\=2\\?\\ \\(yes\\)\\ \\[ok\\]\\ \\{x\\}\\ a\\.b\\ \\$5\\ \\^_\\^\\ \\\\o\\/\\ \\|\\#", "escape");
    rx_ok(regex_test_full(_e, _t), "escaped text matches itself");
    var _re = regex_compile(regex_escape("a b#c"), RegexFlag.Extended);
    rx_ok(regex_test_full(_re, "a b#c"), "escaped text, extended");
    regex_free(_re);
    rx_same(regex_escape("éü😀"), "éü😀", "letters beyond ASCII stay");
    rx_same(regex_escape(""), "", "nothing to escape");
}

function rx_limits()
{
    var _re = regex_compile("^(a+)+$");
    var _text = string_repeat("a", 30) + "!";
    var _t0 = current_time;
    rx_ok(!regex_test(_re, _text), "a runaway pattern stops");
    var _ms = current_time - _t0;
    rx_same(regex_last_error_code(), RegexError.TooComplex, "with TooComplex");
    rx_ok(string_pos("match limit", regex_last_error()) > 0, "saying which limit");
    rx_ok(_ms < 5000, $"and soon ({_ms} ms)");
    rx_same(regex_replace(_re, _text, "x"), _text, "replace stops too, text unchanged");
    rx_same(regex_split(_re, _text), [], "split stops too");
    rx_same(regex_match_all(_re, _text), [], "match all stops too");
    rx_same(regex_count_matches(_re, _text), RegexError.TooComplex, "count gives the error");
    rx_ok(regex_test(_re, "aaaa"), "the same pattern still works on good text");
    rx_same(regex_set_limits(500, 0, 0), RegexError.Ok, "smaller match limit");
    rx_same(regex_get_match_limit(), 500, "read back");
    rx_same(regex_get_depth_limit(), 10000, "0 keeps the depth limit");
    rx_ok(!regex_test(_re, string_repeat("a", 12) + "!") && regex_last_error_code() == RegexError.TooComplex, "small limit reached");
    rx_same(regex_set_limits(0, 4, 0), RegexError.Ok, "small depth limit");
    var _deep = regex_compile("(?:(a)|b)*");
    rx_ok(!regex_test(_deep, string_repeat("a", 100)) && string_pos("depth", regex_last_error()) > 0, "depth limit reached");
    rx_error(regex_set_limits(-1, 0, 0), RegexError.InvalidArgument, "negative limit");
    rx_same(regex_set_limits(1000000, 10000, 16384), RegexError.Ok, "limits back");
    rx_ok(regex_test(_deep, string_repeat("a", 100)), "deep pattern works again");
    rx_same(rx_all("(*LIMIT_MATCH=5)^(a+)+$", "aaaaaaaaaa!"), "", "a limit inside the pattern");
    rx_same(regex_last_error_code(), RegexError.TooComplex, "a limit inside the pattern stops");
    regex_free(_re);
    regex_free(_deep);
}

function rx_wrong()
{
    rx_error(regex_test(undefined, "x"), RegexError.InvalidHandle, "undefined instead of a pattern");
    rx_error(regex_test(123456, "x"), RegexError.InvalidHandle, "a number that is no handle");
    rx_error(regex_test("x", "x", 0), RegexError.InvalidArgument, "start 0");
    rx_error(regex_test("x", "x", -5), RegexError.InvalidArgument, "negative start");
    rx_error(__regex_exec(regex_compile("x"), "x", 1, -1), RegexError.InvalidArgument, "negative maximum");
    rx_error(regex_get_pattern(-3), RegexError.InvalidHandle, "pattern of no handle");
    rx_error(regex_group_count(0), RegexError.InvalidHandle, "groups of no handle");
    rx_error(regex_group_name(regex_compile("(a)"), 5), RegexError.InvalidArgument, "name of no group");
    rx_same(regex_result_text(-1, 0) + regex_result_text(0.5, 0), "", "wrong result numbers");
    rx_same(regex_match("a", ""), undefined, "empty text");
    rx_same(regex_replace("a", "", "b"), "", "replace in empty text");
    // a long text
    var _long = string_repeat("word 42, ", 20000);
    rx_same(regex_count_matches("\\d+", _long), 20000, "20,000 matches in a long text");
    rx_same(string_length(regex_replace("\\d+", _long, "x")), 20000 * 8, "replace in a long text");
}

function rx_recipes()
{
    // things games do: chat commands, names, templates, colours
    var _m = regex_match("^/(?<cmd>\\w+)(?:\\s+(?<who>\\w+))?(?:\\s+(?<n>\\d+))?$", "/give Ana 3");
    rx_same([_m.named.cmd, _m.named.who, _m.named.n], ["give", "Ana", "3"], "chat command");
    rx_ok(regex_test_full("[A-Za-z][A-Za-z0-9_]{2,15}", "Player_1") && !regex_test_full("[A-Za-z][A-Za-z0-9_]{2,15}", "1bad"), "player names");
    rx_same(regex_replace_with("\\{(\\w+)\\}", "Hi {name}, you have {gold} gold", function(_m) { return _m.groups[1] == "name" ? "Ana" : "12"; }), "Hi Ana, you have 12 gold", "template");
    rx_same(rx_all("#[0-9a-fA-F]{6}\\b", "bg #12ff00, fg #FFF and #A0B1C2"), "4+7=#12ff00;25+7=#A0B1C2", "colours");
    var _re = regex_compile("\\b(?:darn|heck)\\b", RegexFlag.Caseless);
    rx_same(regex_replace_with(_re, "Oh Darn, what the heck", function(_m) { return string_repeat("*", _m.length); }), "Oh ****, what the ****", "chat filter");
    regex_free(_re);
    _re = regex_compile("^\\s*(?<key>[\\w.]+)\\s*=\\s*(?<value>.*?)\\s*$", RegexFlag.Multiline);
    var _all = regex_match_all(_re, "volume = 0.8\n  name=Ana  \nbad line\nfx.on = true");
    rx_same(array_length(_all), 3, "settings file");
    rx_same(_all[1].named.value, "Ana", "settings value trimmed");
    regex_free(_re);
    rx_same(regex_split("\\s*;\\s*", "move 3 ; jump;attack"), ["move 3", "jump", "attack"], "commands");
}

/// Random patterns on random text, the same on every platform: results go into checksums, and every match is checked
function rx_random()
{
    global.rx_seed = 20261225;
    var _atoms = ["a", "b", "c", ".", "\\d", "\\w", "\\s", "[ab]", "[^a]", "é", "Ω", "x", "\\b", "^", "$", "(a|b)", "(?<g>c|é)", "(\\d)"];
    var _quants = ["", "", "", "*", "+", "?", "{1,2}", "*?", "+?", "{2}"];
    var _parts = ["a", "b", "c", "x", " ", "1", "2", "é", "Ω", "\n", "ab", "\r\n", "Z", "ß"];
    var _withs = ["-", "[$0]", "<$&>", "", "$$"];
    var _text_all = "", _good = true, _rounds = 0;
    for (var _set = 0; _set < 4; _set++)
    {
        var _sum = "";
        for (var _r = 0; _r < 30; _r++)
        {
            var _p = "", _k = 1 + rx_rnd(4);
            for (var _i = 0; _i < _k; _i++)
            {
                // one call in each statement: GML may work out the parts of one expression in any order
                var _atom = _atoms[rx_rnd(array_length(_atoms))];
                _p += _atom + _quants[rx_rnd(array_length(_quants))];
            }
            var _flags = [0, RegexFlag.Caseless, RegexFlag.Multiline, RegexFlag.DotAll, RegexFlag.Unicode, RegexFlag.Ungreedy];
            _flags = _flags[rx_rnd(6)];
            var _re = regex_compile(_p, _flags);
            if (_re < 0) { _sum += $"E{_re}:{_p}\n"; continue; }
            for (var _t = 0; _t < 3; _t++)
            {
                var _text = "", _len = rx_rnd(20);
                for (var _i = 0; _i < _len; _i++) _text += _parts[rx_rnd(array_length(_parts))];
                var _all = regex_match_all(_re, _text);
                for (var _i = 0; _i < array_length(_all); _i++)
                {
                    var _m = _all[_i];
                    if (rx_copy(_text, _m.start, _m.length) != _m.text)
                    {
                        if (_good) rx_log($"  first difference: /{_p}/ on \"{_text}\": match {_i} at {_m.start}+{_m.length} is \"{_m.text}\", the text there \"{rx_copy(_text, _m.start, _m.length)}\"");
                        _good = false;
                    }
                    _sum += $"{_m.start},{_m.length};";
                }
                var _with = _withs[rx_rnd(array_length(_withs))];
                var _rep = regex_replace(_re, _text, _with);
                var _count = regex_replace_count();
                var _max = rx_rnd(3);
                var _cut = regex_split(_re, _text, _max);
                if (array_length(_cut) == 0 || _count != array_length(_all))
                {
                    if (_good) rx_log($"  first difference: /{_p}/ on \"{_text}\": {array_length(_all)} matches, {_count} replaced, {array_length(_cut)} pieces [{regex_last_error()}]");
                    _good = false;
                }
                _sum += $"|{_rep}|{array_length(_cut)}|{regex_test_full(_re, _text)}\n";
                _rounds++;
            }
            regex_free(_re);
        }
        rx_sum($"random {_set}", _sum);
        rx_ok(_good, $"random set {_set}: every match where its characters are");
    }
    rx_same(_rounds, 261, "random rounds (the others are patterns that don't compile, the same everywhere)");
    // fixed texts too
    rx_sum("fixed", rx_all("(?<w>\\w+)|(\\d)", "Uses GMRegex by Kaguva Games, 2026") + rx_all("(?i)[aeiouáé]", "Ábaco éxito ÚLTIMO") + regex_replace("(\\w)(\\w*)", "the quick brown fox", "$2$1ay"));
}

/// Park and Miller's generator: exact in doubles, so the same numbers on every platform
function rx_rnd(_n)
{
    global.rx_seed = (global.rx_seed * 16807) mod 2147483647;
    return global.rx_seed mod _n;
}

function rx_known()
{
    // the checksums of the first Windows run; every platform must give the same
    return [["random 0", "bd019e0f94f1c9ca3adedb79fd81d469"], ["random 1", "540200534d840d1548e3d651c69c2f0d"], ["random 2", "74bd5bf2d8ce6234220002bc256f3eb7"],
        ["random 3", "d65bd55ad815848b5541f043930df235"], ["fixed", "789a53d8027ddc5312787fbfdc1c03dc"]];
}

function rx_checksums()
{
    var _sums = global.rx_state.sums, _known = rx_known(), _have = 0;
    for (var _i = 0; _i < array_length(_sums); _i++)
    {
        rx_log($"  checksum {_sums[_i][0]} = {_sums[_i][1]}");
        for (var _j = 0; _j < array_length(_known); _j++) if (_known[_j][0] == _sums[_i][0])
        {
            rx_same(_sums[_i][1], _known[_j][1], $"checksum {_sums[_i][0]}");
            _have++;
        }
    }
    rx_same(_have, array_length(_known), "all checksums made");
}

function rx_left()
{
    regex_free_all();
    rx_same(regex_count(), 0, "free all");
    rx_same(regex_result_count(), 0, "no results kept");
    rx_ok(regex_test("a", "a"), "a pattern string works again after free all");
}

function DemoTestsPage() constructor
{
    title = "Self-test";
    // opened again by a person: run again. In the autotest's button round the results stay
    if (!variable_global_exists("rx_state") || (global.rx_state.done && !obj_rx_app.autotest)) rx_tests_start();
    static step = function(_seconds) {};
    static scene = function() { rx_tests_step(); };
    static draw = function()
    {
        var _t = global.rx_state, _n = array_length(_t.lines), _first = max(0, _n - 25);
        demo_round(24, 72, 1232, 590, DEMO_PANEL, 18);
        draw_set_font(fnt_rx_mono);
        for (var _i = _first; _i < _n; _i++)
        {
            var _bad = string_pos("FAILED", _t.lines[_i]) > 0, _c = _bad ? DEMO_BAD : (string_char_at(_t.lines[_i], 1) == " " ? DEMO_SOFT : DEMO_TEXT);
            draw_text_transformed_color(44, 80 + (_i - _first) * 23, string_copy(_t.lines[_i], 1, 120), 0.7, 0.7, 0, _c, _c, _c, _c, 1);
        }
        demo_text(DEMO_W / 2, 670, _t.done ? (_t.failed == 0 ? $"All {_t.passed} checks passed" : $"{_t.failed} of {_t.passed + _t.failed} checks failed") : $"{_t.part}... {_t.passed} checks passed so far", _t.failed > 0 ? DEMO_BAD : (_t.done ? DEMO_GOOD : DEMO_SOFT), 28, fa_center);
    };
    static clean = function() {};
}
