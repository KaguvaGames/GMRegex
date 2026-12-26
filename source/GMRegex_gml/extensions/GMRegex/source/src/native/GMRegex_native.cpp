// GMRegex extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in
// src/core/rx_engine.cpp.
#include "GMRegex_native.h"

#include "rx_engine.h"

#include <cmath>
#include <map>
#include <new>
#include <stdexcept>

using namespace gmrx;

#define GMREGEX_VERSION "1.1.0"

namespace
{

// Only the game's thread touches these
int gErrorCode = Ok;
std::string gError;
std::int32_t gErrorOffset = 0;
std::map<double, Pattern> gPatterns;
double gNext = 1;
Limits gLimits;
bool gUtf16 = false;
std::string gEmpty;

// The results of the last search or split
struct Results
{
    std::string text;
    std::vector<Span> spans;
    int groups = 1; // per result, with group 0
    std::vector<std::string> names; // of the pattern, by group
    void clear()
    {
        text.clear();
        spans.clear();
        groups = 1;
        names.clear();
    }
} gResults;
std::int32_t gReplaced = 0;
Positions gPos{std::string_view(), false}; // over gResults.text: a cursor, so reading results in order costs little

int bad(int code, std::string message)
{
    gErrorCode = code;
    gError = std::move(message);
    gErrorOffset = 0;
    return code;
}
int bad(const Fail& f) { return bad(f.code, f.message); }
int good(int value = Ok)
{
    gErrorCode = Ok;
    gError.clear();
    gErrorOffset = 0;
    return value;
}

// Runs f; memory that runs out becomes an error
template <typename R, typename F> R careful(R onError, F&& f)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        return f();
    }
    catch (const std::bad_alloc&)
    {
        bad(OutOfMemory, "not enough memory");
    }
    catch (const std::length_error&)
    {
        bad(OutOfMemory, "not enough memory");
    }
    catch (const std::exception& e)
    {
        bad(Failed, e.what());
    }
    return onError;
#else
    (void)onError;
    return f();
#endif
}

Pattern* patternOf(double re)
{
    const auto it = gPatterns.find(re);
    if (it == gPatterns.end())
    {
        bad(InvalidHandle, "no such pattern");
        return nullptr;
    }
    return &it->second;
}

// A count from GML: 0 or more, whole; -1 when it is no such number
long long count(double v)
{
    if (!(v >= 0) || v > 4294967295.0)
        return -1;
    return static_cast<long long>(std::floor(v));
}

// A character position from 1 as a byte offset; false when it is not a position
bool startByte(std::string_view text, double start, std::size_t& byte)
{
    if (!(start >= 1) || start > 4294967295.0)
    {
        bad(InvalidArgument, "start must be a position from 1");
        return false;
    }
    Positions pos(text, gUtf16);
    byte = pos.byteOf(static_cast<std::size_t>(std::floor(start)) - 1);
    return true;
}

const Span* spanOf(double index, double group)
{
    if (!(index >= 0) || !(group >= 0))
        return nullptr;
    const std::size_t i = static_cast<std::size_t>(index), g = static_cast<std::size_t>(group);
    if (static_cast<double>(i) != index || static_cast<double>(g) != group || g >= static_cast<std::size_t>(gResults.groups))
        return nullptr;
    const std::size_t at = i * static_cast<std::size_t>(gResults.groups) + g;
    if (at >= gResults.spans.size())
        return nullptr;
    return &gResults.spans[at];
}

void keepResults(const Pattern& p, std::string_view text)
{
    gResults.text.assign(text.data(), text.size());
    gPos = Positions(gResults.text, gUtf16);
    gResults.groups = p.groups() + 1;
    gResults.names.clear();
    for (int g = 0; g <= p.groups(); g++)
        gResults.names.push_back(p.name(g));
}

} // namespace

std::string regex_get_version() { return "GMRegex " GMREGEX_VERSION; }
std::string regex_library_version() { return libraryVersion(); }
bool regex_is_ready() { return true; }
std::int32_t regex_last_error_code() { return gErrorCode; }
std::string regex_last_error() { return gError; }
std::int32_t regex_last_error_offset() { return gErrorOffset; }

std::int32_t regex_set_limits(double match_limit, double depth_limit, double heap_limit_kb)
{
    const long long m = count(match_limit), d = count(depth_limit), h = count(heap_limit_kb);
    if (m < 0 || d < 0 || h < 0)
        return bad(InvalidArgument, "limits must be numbers from 0 (0 keeps a limit) up to 4294967295");
    if (m)
        gLimits.match = static_cast<std::uint32_t>(m);
    if (d)
        gLimits.depth = static_cast<std::uint32_t>(d);
    if (h)
        gLimits.heapKb = static_cast<std::uint32_t>(h);
    return good();
}
double regex_get_match_limit() { return gLimits.match; }
double regex_get_depth_limit() { return gLimits.depth; }
double regex_get_heap_limit() { return gLimits.heapKb; }

std::int32_t regex_count() { return static_cast<std::int32_t>(gPatterns.size()); }

void regex_free_all()
{
    gPatterns.clear();
    gResults.clear();
    std::string().swap(gResults.text);
    std::vector<Span>().swap(gResults.spans);
    good();
}

double __regex_compile(std::string_view pattern, double flags)
{
    return careful<double>(OutOfMemory, [&]() -> double {
        if (!(flags >= 0) || flags > AllFlags || std::floor(flags) != flags)
            return bad(InvalidArgument, "flags must be a sum of RegexFlag values");
        Pattern p;
        Fail f;
        if (!p.compile(pattern, static_cast<int>(flags), f))
        {
            bad(f);
            if (f.hasOffset)
            {
                Positions pos(pattern, gUtf16);
                gErrorOffset = static_cast<std::int32_t>(pos.charOf(f.offset)) + 1;
                gError += " (at character " + std::to_string(gErrorOffset) + " of the pattern)";
            }
            return f.code;
        }
        const double id = gNext++;
        gPatterns.emplace(id, std::move(p));
        good();
        return id;
    });
}

std::int32_t regex_free(double re)
{
    const auto it = gPatterns.find(re);
    if (it == gPatterns.end())
        return bad(InvalidHandle, "no such pattern");
    gPatterns.erase(it);
    return good();
}

bool regex_exists(double re) { return gPatterns.count(re) != 0; }

std::string regex_get_pattern(double re)
{
    const Pattern* p = patternOf(re);
    if (!p)
        return "";
    good();
    return p->source();
}

std::int32_t regex_get_flags(double re)
{
    const Pattern* p = patternOf(re);
    if (!p)
        return InvalidHandle;
    good();
    return p->flags();
}

std::int32_t regex_group_count(double re)
{
    const Pattern* p = patternOf(re);
    if (!p)
        return -1;
    good();
    return p->groups();
}

std::string regex_group_name(double re, double group)
{
    const Pattern* p = patternOf(re);
    if (!p)
        return "";
    if (!(group >= 0) || group > p->groups() || std::floor(group) != group)
    {
        bad(InvalidArgument, "no group " + std::to_string(static_cast<long long>(group)));
        return "";
    }
    good();
    return p->name(static_cast<int>(group));
}

std::int32_t regex_group_index(double re, std::string_view name)
{
    const Pattern* p = patternOf(re);
    if (!p)
        return -1;
    good();
    return p->indexOf(name);
}

bool __regex_test(double re, std::string_view text, double start)
{
    return careful<bool>(false, [&]() -> bool {
        const Pattern* p = patternOf(re);
        std::size_t from = 0;
        if (!p || !startByte(text, start, from))
            return false;
        std::vector<Span> spans;
        Fail f;
        const long n = find(*p, text, from, 1, gLimits, spans, f);
        if (n < 0)
            return bad(f), false;
        good();
        return n > 0;
    });
}

bool __regex_test_full(double re, std::string_view text)
{
    return careful<bool>(false, [&]() -> bool {
        const Pattern* p = patternOf(re);
        if (!p)
            return false;
        Fail f;
        const int n = matchWhole(*p, text, gLimits, f);
        if (n < 0)
            return bad(f), false;
        good();
        return n > 0;
    });
}

std::int32_t __regex_exec(double re, std::string_view text, double start, double max)
{
    return careful<std::int32_t>(OutOfMemory, [&]() -> std::int32_t {
        gResults.clear();
        const Pattern* p = patternOf(re);
        std::size_t from = 0;
        if (!p)
            return InvalidHandle;
        if (!startByte(text, start, from))
            return InvalidArgument;
        const long long most = count(max);
        if (most < 0)
            return bad(InvalidArgument, "max must be 0 (all) or more");
        Fail f;
        const long n = find(*p, text, from, static_cast<std::size_t>(most), gLimits, gResults.spans, f);
        if (n < 0)
        {
            gResults.clear();
            return bad(f);
        }
        keepResults(*p, text);
        return good(static_cast<int>(n));
    });
}

std::int32_t regex_result_count()
{
    return gResults.groups > 0 ? static_cast<std::int32_t>(gResults.spans.size() / static_cast<std::size_t>(gResults.groups)) : 0;
}
std::int32_t regex_result_groups() { return gResults.groups; }

double regex_result_start(double index, double group)
{
    const Span* s = spanOf(index, group);
    if (!s || !s->set())
        return 0;
    return static_cast<double>(gPos.charOf(s->start) + 1);
}

double regex_result_length(double index, double group)
{
    const Span* s = spanOf(index, group);
    if (!s || !s->set())
        return 0;
    const std::size_t a = gPos.charOf(s->start);
    return static_cast<double>(gPos.charOf(s->end) - a);
}

std::string regex_result_text(double index, double group)
{
    const Span* s = spanOf(index, group);
    if (!s || !s->set())
        return "";
    return gResults.text.substr(s->start, s->end - s->start);
}

std::string regex_result_before(double index)
{
    const auto n = static_cast<std::size_t>(regex_result_count());
    if (!(index >= 0) || std::floor(index) != index || index > static_cast<double>(n))
        return "";
    const auto i = static_cast<std::size_t>(index), groups = static_cast<std::size_t>(gResults.groups);
    const std::size_t from = i > 0 ? gResults.spans[(i - 1) * groups].end : 0;
    const std::size_t to = i < n ? gResults.spans[i * groups].start : gResults.text.size();
    return to > from ? gResults.text.substr(from, to - from) : std::string();
}

std::string regex_result_named(double index, std::string_view name)
{
    for (std::size_t g = 1; g < gResults.names.size(); g++)
        if (gResults.names[g] == name)
        {
            const Span* s = spanOf(index, static_cast<double>(g));
            if (s && s->set()) // with (?J) several groups can share a name: the first that took part
                return gResults.text.substr(s->start, s->end - s->start);
        }
    return "";
}

std::string __regex_replace(double re, std::string_view text, std::string_view replacement, double max)
{
    return careful<std::string>(std::string(), [&]() -> std::string {
        gReplaced = 0;
        const Pattern* p = patternOf(re);
        if (!p)
            return "";
        const long long most = count(max);
        if (most < 0)
            return bad(InvalidArgument, "max must be 0 (all) or more"), "";
        std::string out;
        Fail f;
        const long n = replace(*p, text, replacement, static_cast<std::size_t>(most), gLimits, out, f);
        if (n < 0)
            return bad(f), "";
        gReplaced = static_cast<std::int32_t>(n);
        good();
        return out;
    });
}

std::int32_t regex_replace_count() { return gReplaced; }

std::int32_t __regex_split(double re, std::string_view text, double max)
{
    return careful<std::int32_t>(OutOfMemory, [&]() -> std::int32_t {
        gResults.clear();
        const Pattern* p = patternOf(re);
        if (!p)
            return InvalidHandle;
        const long long most = count(max);
        if (most < 0)
            return bad(InvalidArgument, "max must be 0 (no limit) or more");
        Fail f;
        const long n = split(*p, text, static_cast<std::size_t>(most), gLimits, gResults.spans, f);
        if (n < 0)
        {
            gResults.clear();
            return bad(f);
        }
        gResults.text.assign(text.data(), text.size());
        gResults.groups = 1;
        gPos = Positions(gResults.text, gUtf16);
        gResults.names.assign(1, std::string());
        return good(static_cast<int>(n));
    });
}

std::string regex_escape(std::string_view text) { return careful<std::string>(std::string(), [&] { return escape(text); }); }

void __regex_set_units(double units) { gUtf16 = units == 2; }

// ---------------------------------------------------------------------------------------------------------------------
// All results in one call. One call into an extension costs about 40 us on Android (JNI) and more in a browser, so a list
// of thousands of results read one call at a time is slow there. These give them as one string that string_split cuts: a
// separator that the text doesn't hold, then each item after a separator. (JSON and json_parse were tried: json_parse took
// longer than building the same structs in GML)
// ---------------------------------------------------------------------------------------------------------------------

namespace
{

// A byte from 1 to 31 that is in none of the texts: the separator of a list. 0 when every one is used
char freeSeparator(std::string_view a, std::string_view b = std::string_view())
{
    bool used[32] = {};
    for (const unsigned char c : a)
        if (c < 32)
            used[c] = true;
    for (const unsigned char c : b)
        if (c < 32)
            used[c] = true;
    for (int c = 31; c >= 1; c--)
        if (!used[c])
            return static_cast<char>(c);
    return 0;
}

void addNumber(std::string& out, std::size_t v)
{
    char buf[24];
    int n = 0;
    do
    {
        buf[n++] = static_cast<char>('0' + v % 10);
        v /= 10;
    } while (v);
    while (n)
        out += buf[--n];
}

} // namespace

std::string __regex_results_list(double group)
{
    return careful<std::string>(std::string(), [&]() -> std::string {
        const std::size_t groups = static_cast<std::size_t>(gResults.groups);
        const std::size_t n = groups ? gResults.spans.size() / groups : 0;
        if (!(group >= -2) || std::floor(group) != group || group >= static_cast<double>(groups))
            return bad(InvalidArgument, "no group " + std::to_string(static_cast<long long>(group))), "";
        const char sep = freeSeparator(gResults.text);
        if (!sep)
            return good(), ""; // every separator is in the text: GMRegex_Tools reads one call at a time
        std::string out;
        out.reserve(gResults.text.size() + n + 1);
        if (group == -2)
        {
            // everything: the name of each group (group 0 too, ""), then for each result and group its text, start and length
            out.reserve(gResults.text.size() + gResults.spans.size() * 12 + 64);
            for (std::size_t g = 0; g < groups; g++)
            {
                out += sep;
                if (g < gResults.names.size())
                    out += gResults.names[g];
            }
            for (const Span& s : gResults.spans)
            {
                out += sep;
                if (!s.set())
                {
                    out += sep;
                    out += '0';
                    out += sep;
                    out += '0';
                    continue;
                }
                out.append(gResults.text, s.start, s.end - s.start);
                const std::size_t a = gPos.charOf(s.start);
                out += sep;
                addNumber(out, a + 1);
                out += sep;
                addNumber(out, gPos.charOf(s.end) - a);
            }
        }
        else if (group == -1)
        {
            // the pieces between the results: before(0) ... before(n)
            std::size_t from = 0;
            for (std::size_t i = 0; i <= n; i++)
            {
                const std::size_t to = i < n ? gResults.spans[i * groups].start : gResults.text.size();
                out += sep;
                if (to > from)
                    out.append(gResults.text, from, to - from);
                if (i < n)
                    from = gResults.spans[i * groups].end;
            }
        }
        else
        {
            const auto g = static_cast<std::size_t>(group);
            for (std::size_t i = 0; i < n; i++)
            {
                const Span& s = gResults.spans[i * groups + g];
                out += sep;
                if (s.set())
                    out.append(gResults.text, s.start, s.end - s.start);
            }
        }
        good();
        return out;
    });
}

std::string __regex_test_many(double re, std::string_view list, double full)
{
    return careful<std::string>(std::string(), [&]() -> std::string {
        const Pattern* p = patternOf(re);
        if (!p)
            return "";
        if (list.empty())
            return bad(InvalidArgument, "the list must start with its separator"), "";
        const char sep = list[0];
        list.remove_prefix(1);
        const bool whole = full != 0;
        std::string out;
        out.reserve(list.size() / 4 + 8);
        Fail last;
        std::vector<Span> spans;
        std::size_t at = 0;
        for (bool firstItem = true;; firstItem = false)
        {
            std::size_t end = list.find(sep, at);
            if (end == std::string_view::npos)
                end = list.size();
            const std::string_view item = list.substr(at, end - at);
            Fail f;
            long n;
            if (whole)
                n = matchWhole(*p, item, gLimits, f);
            else
            {
                spans.clear();
                n = find(*p, item, 0, 1, gLimits, spans, f);
            }
            if (n < 0)
                last = f;
            if (!firstItem)
                out += ',';
            out += n > 0 ? '1' : '0';
            if (end >= list.size())
                break;
            at = end + 1;
        }
        if (last.code != Ok)
            bad(last); // the item that failed (a limit) counts as false
        else
            good();
        return out;
    });
}
