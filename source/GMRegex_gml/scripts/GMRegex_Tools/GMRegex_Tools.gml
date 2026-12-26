// GMRegex_Tools: the functions most games use. Each takes a compiled pattern (from regex_compile) or a pattern as a string,
// which is compiled once and kept (up to 64 of them). They have optional arguments and give GML structs, arrays and strings.
// The functions of the extension itself are in GMRegex_API.
//
// Positions count characters from 1, as string_length and string_char_at do. Lists come back from the extension in one call
// (regex_match_all, regex_find_all, regex_split, regex_test_many), as a call into an extension has a cost of its own: about
// 40 us on Android. Nothing throws: after an error, regex_test gives false, regex_match undefined, regex_match_all,
// regex_find_all, regex_split and regex_test_many [], regex_replace the text unchanged, and
// regex_last_error_code() / regex_last_error() say what went wrong.
//
// Uses GMRegex by Kaguva Games (credit line: see LICENSE), with PCRE2 by Philip Hazel and the PCRE2 project.

// ------------------------------------------------------------------------------------------------------------------- inside

/// A handle for a handle or a pattern string, or a negative RegexError
function __regex_handle(_re)
{
    static _units = false;
    static _cache = ds_map_create();
    if (!_units && regex_is_ready())
    {
        // How this platform counts characters: a browser counts an emoji as two, as JavaScript does
        __regex_set_units(string_length("😀"));
        _units = true;
    }
    if (is_string(_re))
    {
        var _h = _cache[? _re];
        if (_h != undefined && regex_exists(_h)) return _h;
        if (ds_map_size(_cache) >= 64)
        {
            var _k = ds_map_find_first(_cache);
            while (_k != undefined)
            {
                regex_free(_cache[? _k]);
                _k = ds_map_find_next(_cache, _k);
            }
            ds_map_clear(_cache);
        }
        _h = __regex_compile(_re, 0);
        if (_h > 0) _cache[? _re] = _h;
        return _h;
    }
    if (is_numeric(_re)) return _re;
    regex_free(-1); // sets InvalidHandle
    return RegexError.InvalidHandle;
}

/// Result _i of the last search as a struct (see regex_match)
function __regex_result(_re, _i)
{
    var _n = regex_result_groups();
    var _groups = array_create(_n), _starts = array_create(_n), _lengths = array_create(_n), _named = {};
    for (var _g = 0; _g < _n; _g++)
    {
        _groups[_g] = regex_result_text(_i, _g);
        _starts[_g] = regex_result_start(_i, _g);
        _lengths[_g] = regex_result_length(_i, _g);
        if (_g > 0)
        {
            var _name = regex_group_name(_re, _g);
            if (_name != "" && (_named[$ _name] == undefined || _starts[_g] > 0)) _named[$ _name] = _groups[_g];
        }
    }
    return { text: _groups[0], start: _starts[0], length: _lengths[0], groups: _groups, starts: _starts, lengths: _lengths, named: _named };
}

/// Every result of the last search (_n of them) as structs. One call: one call into an extension costs about 40 us on
/// Android, so reading thousands of values one call at a time is slow there. The extension gives one string, which
/// string_split cuts: the group names, then text, start and length of each group of each result
function __regex_results_all(_re, _n)
{
    var _s = __regex_results_list(-2);
    if (_s == "")
    {
        // every character from 1 to 31 is in the text: one call per value
        var _each = array_create(_n);
        for (var _i = 0; _i < _n; _i++) _each[_i] = __regex_result(_re, _i);
        return _each;
    }
    var _a = string_split(_s, string_char_at(_s, 1));
    var _ng = regex_result_groups(), _k = _ng + 1, _named_any = false;
    for (var _g = 1; _g <= _ng; _g++) if (_a[_g] != "") _named_any = true;
    var _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _groups = array_create(_ng), _starts = array_create(_ng), _lengths = array_create(_ng), _named = {};
        for (var _g = 0; _g < _ng; _g++)
        {
            _groups[_g] = _a[_k];
            _starts[_g] = real(_a[_k + 1]);
            _lengths[_g] = real(_a[_k + 2]);
            _k += 3;
        }
        if (_named_any) for (var _g = 1; _g < _ng; _g++)
        {
            var _name = _a[_g + 1];
            if (_name != "" && (_named[$ _name] == undefined || _starts[_g] > 0)) _named[$ _name] = _groups[_g];
        }
        _out[_i] = { text: _groups[0], start: _starts[0], length: _lengths[0], groups: _groups, starts: _starts, lengths: _lengths, named: _named };
    }
    return _out;
}

/// One group's text of every result (_n of them) as an array of strings; group -1: the pieces between the results (_n is then
/// the count + 1). One call: the extension puts a separator that the text doesn't hold before each text, string_split cuts.
/// undefined after an error (a group that the pattern doesn't have)
function __regex_results_texts(_group, _n)
{
    var _s = __regex_results_list(_group);
    if (_s != "")
    {
        var _a = string_split(_s, string_char_at(_s, 1));
        array_delete(_a, 0, 1);
        return _a;
    }
    if (regex_last_error_code() != RegexError.Ok) return undefined;
    // every character from 1 to 31 is in the text: one call each
    var _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++) _out[_i] = _group < 0 ? regex_result_before(_i) : regex_result_text(_i, _group);
    return _out;
}

/// regex_match_all as in GMRegex 1.0: one call per value. For the speed page, and to check that both ways agree
function __regex_match_all_each(_re, _text, _max = 0)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return [];
    var _n = __regex_exec(_h, _text, 1, _max);
    if (_n <= 0) return [];
    var _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++) _out[_i] = __regex_result(_h, _i);
    return _out;
}

// ------------------------------------------------------------------------------------------------------------------- patterns

/// @desc Compiles a pattern for any number of searches: a handle (1 or more), or a negative RegexError. Free it with regex_free
/// when it is no longer needed (patterns given as strings to the other functions are kept for you).
/// @param {String} _pattern for example "(?<key>\\w+)\\s*=\\s*(?<value>.*)"
/// @param {Real} [_flags] a sum of RegexFlag values: RegexFlag.Caseless + RegexFlag.Multiline
/// @returns {Real}
function regex_compile(_pattern, _flags = 0)
{
    __regex_handle(0); // the character count of this platform, once
    return __regex_compile(_pattern, _flags);
}

/// @desc Does the pattern match anywhere in the text (from character _start on)?
/// @param {Real|String} _re a handle or a pattern string
/// @returns {Bool}
function regex_test(_re, _text, _start = 1)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return false;
    return __regex_test(_h, _text, _start);
}

/// @desc Does the pattern match the whole text? regex_test_full("\\d+", "123") is true, "123a" false.
/// @returns {Bool}
function regex_test_full(_re, _text)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return false;
    return __regex_test_full(_h, _text);
}

/// @desc The first match from character _start on, or undefined:
/// { text, start, length, groups, starts, lengths, named }. groups[0] is the whole match, groups[1] the first group;
/// starts and lengths are in characters (start 0: the group took no part, its text is ""). named holds the text of each
/// named group: m.named.year for (?<year>\d+).
/// @returns {Struct|Undefined}
function regex_match(_re, _text, _start = 1)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return undefined;
    if (__regex_exec(_h, _text, _start, 1) <= 0) return undefined;
    var _all = __regex_results_all(_h, 1);
    return _all[0];
}

/// @desc Every match (at most _max; 0: all), as an array of the structs of regex_match. [] when none or after an error.
/// The extension hands back all of them in one call. When only the texts are needed, regex_find_all is faster still.
/// @returns {Array<Struct>}
function regex_match_all(_re, _text, _max = 0)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return [];
    var _n = __regex_exec(_h, _text, 1, _max);
    if (_n <= 0) return [];
    return __regex_results_all(_h, _n);
}

/// @desc The text of every match (at most _max; 0: all) as an array of strings: regex_find_all("\\d+", "a1 b22 c") gives
/// ["1", "22"]. _group: the text of that group instead of the whole match ("" where it took no part). One call into the
/// extension for all of them. [] when none or after an error.
/// @returns {Array<String>}
function regex_find_all(_re, _text, _max = 0, _group = 0)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return [];
    var _n = __regex_exec(_h, _text, 1, _max);
    if (_n <= 0) return [];
    var _out = __regex_results_texts(_group, _n);
    return _out == undefined ? [] : _out;
}

/// @desc Tests every string of an array in one call into the extension: an array of true and false, one for each string.
/// regex_test_many("^[A-Za-z]\\w{2,15}$", names). _full: true when the whole string must match (as regex_test_full).
/// A string on which a search hits a limit counts as false (regex_last_error_code() is then TooComplex). [] after an error.
/// @param {Real|String} _re a handle or a pattern string
/// @param {Array<String>} _strings
/// @param {Bool} [_full]
/// @returns {Array<Bool>}
function regex_test_many(_re, _strings, _full = false)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return [];
    var _n = array_length(_strings);
    if (_n == 0) return [];
    var _sep = chr(31);
    var _r = __regex_test_many(_h, _sep + string_join_ext(_sep, _strings), _full ? 1 : 0);
    if (_r == "") return [];
    var _a = string_split(_r, ",");
    var _out = array_create(_n);
    if (array_length(_a) == _n)
    {
        for (var _i = 0; _i < _n; _i++) _out[_i] = (_a[_i] == "1");
        return _out;
    }
    // a string held the separator (character 31): one call each
    // bool(): in a browser the extension answers 1 and 0
    for (var _i = 0; _i < _n; _i++) _out[_i] = bool(_full ? __regex_test_full(_h, string(_strings[_i])) : __regex_test(_h, string(_strings[_i]), 1));
    return _out;
}

/// @desc How many times the pattern matches (a negative RegexError after an error).
/// @returns {Real}
function regex_count_matches(_re, _text)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return _h;
    return __regex_exec(_h, _text, 1, 0);
}

/// @desc Replaces matches (at most _max; 0: all). In the replacement: $1 or ${1} a group, ${name} a named group, $0 or $& the
/// whole match, $$ a dollar sign. regex_replace("(\\w+)@(\\w+)", "me@home", "$2 at $1") gives "home at me".
/// The text unchanged when nothing matched or after an error. regex_replace_count() says how many were replaced.
/// @returns {String}
function regex_replace(_re, _text, _replacement, _max = 0)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return _text;
    var _out = __regex_replace(_h, _text, _replacement, _max);
    if (regex_last_error_code() != RegexError.Ok) return _text;
    return _out;
}

/// @desc Replaces every match with what a function returns for it: _func(match) gets the struct of regex_match and returns a
/// string. regex_replace_with("\\d+", "2 cats", function(m) { return string(real(m.text) * 2); }) gives "4 cats".
/// @returns {String}
function regex_replace_with(_re, _text, _func, _max = 0)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return _text;
    var _n = __regex_exec(_h, _text, 1, _max);
    if (_n <= 0) return _text;
    // everything is read before _func runs, as it may search too. The pieces between the matches come from the extension:
    // string_copy of GameMaker's HTML5 runner counts wrong in text with emoji
    var _all = __regex_results_all(_h, _n), _between = __regex_results_texts(-1, _n + 1);
    var _out = "";
    for (var _i = 0; _i < _n; _i++) _out += _between[_i] + string(_func(_all[_i]));
    return _out + _between[_n];
}

/// @desc Cuts the text at each match: regex_split(",\\s*", "a, b,c") gives ["a", "b", "c"]. _max limits the pieces (the last
/// keeps the rest). [] after an error (a split always gives at least one piece).
/// @returns {Array<String>}
function regex_split(_re, _text, _max = 0)
{
    var _h = __regex_handle(_re);
    if (_h < 0) return [];
    var _n = __regex_split(_h, _text, _max);
    if (_n <= 0) return [];
    var _out = __regex_results_texts(0, _n);
    return _out == undefined ? [] : _out;
}

/// @desc A RegexError as words, for messages
/// @returns {String}
function regex_error_name(_code)
{
    switch (_code)
    {
        case RegexError.Ok: return "Ok";
        case RegexError.InvalidHandle: return "InvalidHandle";
        case RegexError.InvalidArgument: return "InvalidArgument";
        case RegexError.OutOfMemory: return "OutOfMemory";
        case RegexError.BadPattern: return "BadPattern";
        case RegexError.TooComplex: return "TooComplex";
        case RegexError.BadReplacement: return "BadReplacement";
        case RegexError.NotReady: return "NotReady";
        case RegexError.Failed: return "Failed";
    }
    return $"error {_code}";
}
