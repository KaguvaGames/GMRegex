// GMRegex core: PCRE2 10.50 (8-bit, UTF, no JIT). See rx_engine.h.
#include "rx_engine.h"

#include "pcre2/gmregex_config.h"
#include "pcre2/pcre2.h"

#include <cstring>
#include <utility>

namespace gmrx
{
namespace
{

pcre2_code* codeOf(const Pattern& p, bool validText = true) { return static_cast<pcre2_code*>(p.codeFor(validText)); }

pcre2_code* compileWith(std::string_view pattern, uint32_t options, int& error, PCRE2_SIZE& offset)
{
    pcre2_compile_context* ctx = pcre2_compile_context_create(nullptr);
    if (!ctx)
    {
        error = PCRE2_ERROR_NOMEMORY;
        return nullptr;
    }
    pcre2_set_newline(ctx, PCRE2_NEWLINE_ANYCRLF); // text from Windows has \r\n
    pcre2_set_bsr(ctx, PCRE2_BSR_UNICODE);
    pcre2_set_max_pattern_length(ctx, 1u << 20);
    pcre2_code* code = pcre2_compile(reinterpret_cast<PCRE2_SPTR>(pattern.data()), pattern.size(), options, &error,
                                     &offset, ctx);
    pcre2_compile_context_free(ctx);
    return code;
}

std::string pcreMessage(int error)
{
    PCRE2_UCHAR buffer[256];
    const int n = pcre2_get_error_message(error, buffer, sizeof buffer);
    if (n < 0)
        return "PCRE2 error " + std::to_string(error);
    return std::string(reinterpret_cast<const char*>(buffer), static_cast<std::size_t>(n));
}

bool fail(Fail& f, int code, std::string message)
{
    f.code = code;
    f.message = std::move(message);
    f.hasOffset = false;
    return false;
}

// A match error of PCRE2 as one of ours
int matchError(int rc, const Limits& limits, Fail& f)
{
    switch (rc)
    {
    case PCRE2_ERROR_MATCHLIMIT:
        fail(f, TooComplex, "the search took more than " + std::to_string(limits.match) +
                                " steps (match limit): the pattern backtracks too much on this text");
        break;
    case PCRE2_ERROR_DEPTHLIMIT:
        fail(f, TooComplex, "the search nested deeper than " + std::to_string(limits.depth) + " (depth limit)");
        break;
    case PCRE2_ERROR_HEAPLIMIT:
        fail(f, TooComplex, "the search needed more than " + std::to_string(limits.heapKb) + " KiB (heap limit)");
        break;
    case PCRE2_ERROR_NOMEMORY:
        fail(f, OutOfMemory, "not enough memory");
        break;
    default:
        fail(f, Failed, pcreMessage(rc));
        break;
    }
    return f.code;
}

// One match context per thread, remade when the limits change
struct Context
{
    pcre2_match_context* ctx = nullptr;
    Limits limits;
    bool made = false;
    ~Context()
    {
        if (ctx)
            pcre2_match_context_free(ctx);
    }
};

pcre2_match_context* contextFor(const Limits& limits)
{
    thread_local Context c;
    if (!c.ctx)
    {
        c.ctx = pcre2_match_context_create(nullptr);
        if (!c.ctx)
            return nullptr;
        c.made = false;
    }
    if (!c.made || c.limits.match != limits.match || c.limits.depth != limits.depth || c.limits.heapKb != limits.heapKb)
    {
        pcre2_set_match_limit(c.ctx, limits.match);
        pcre2_set_depth_limit(c.ctx, limits.depth);
        pcre2_set_heap_limit(c.ctx, limits.heapKb);
        c.limits = limits;
        c.made = true;
    }
    return c.ctx;
}

struct MatchData
{
    pcre2_match_data* md = nullptr;
    explicit MatchData(pcre2_code* code) : md(pcre2_match_data_create_from_pattern(code, nullptr)) {}
    ~MatchData()
    {
        if (md)
            pcre2_match_data_free(md);
    }
    MatchData(const MatchData&) = delete;
    MatchData& operator=(const MatchData&) = delete;
};

bool crlfIsNewline(pcre2_code* code)
{
    uint32_t nl = 0;
    pcre2_pattern_info(code, PCRE2_INFO_NEWLINE, &nl);
    return nl == PCRE2_NEWLINE_ANY || nl == PCRE2_NEWLINE_CRLF || nl == PCRE2_NEWLINE_ANYCRLF;
}

// Calls each(md, offset, options, code) for every match from byte `start`, at most max (0: all), the way pcre2demo.c steps over empty matches.
// each returns false to stop. Returns the number of matches or a negative Code.
template <typename Each>
long iterate(const Pattern& p, std::string_view text, std::size_t start, std::size_t max, const Limits& limits,
             Fail& f, Each&& each)
{
    if (!p.valid())
        return fail(f, InvalidHandle, "no such pattern"), InvalidHandle;
    if (start > text.size())
        return 0;
    pcre2_match_context* ctx = contextFor(limits);
    const bool valid = validUtf8(text);
    pcre2_code* code = codeOf(p, valid);
    const uint32_t checked = valid ? PCRE2_NO_UTF_CHECK : 0; // checked once above, not again at every match
    MatchData data(code);
    if (!ctx || !data.md || !code)
        return fail(f, OutOfMemory, "not enough memory"), OutOfMemory;
    const auto* subject = reinterpret_cast<PCRE2_SPTR>(text.data());
    const std::size_t length = text.size();
    const bool crlf = crlfIsNewline(code);
    std::size_t offset = start;
    uint32_t options = 0;
    long count = 0;
    for (;;)
    {
        const int rc = pcre2_match(code, subject, length, offset, options | checked, data.md, ctx);
        if (rc == PCRE2_ERROR_NOMATCH)
        {
            if (options == 0)
                break;
            // No non-empty match at the place of the last empty one: go on one character later
            std::size_t next = offset + 1;
            if (crlf && offset + 1 < length && text[offset] == '\r' && text[offset + 1] == '\n')
                next = offset + 2;
            else
                while (next < length && (static_cast<unsigned char>(text[next]) & 0xC0) == 0x80)
                    next++;
            if (next > length)
                break;
            offset = next;
            options = 0;
            continue;
        }
        if (rc < 0)
            return matchError(rc, limits, f);
        count++;
        if (!each(data.md, offset, options | checked, code))
            break;
        if (max && static_cast<std::size_t>(count) >= max)
            break;
        const PCRE2_SIZE* ov = pcre2_get_ovector_pointer(data.md);
        std::size_t s = ov[0], e = ov[1];
        if (s > e) // \K in a lookaround (not allowed by default): never go backwards
            e = s;
        if (e < offset)
            e = offset;
        if (s == e)
        {
            if (e >= length)
                break;
            options = PCRE2_NOTEMPTY_ATSTART | PCRE2_ANCHORED;
        }
        else
            options = 0;
        offset = e;
    }
    return count;
}

void spans(const Pattern& p, pcre2_match_data* md, std::vector<Span>& out)
{
    const PCRE2_SIZE* ov = pcre2_get_ovector_pointer(md);
    const uint32_t pairs = pcre2_get_ovector_count(md);
    for (int g = 0; g <= p.groups(); g++)
    {
        Span s;
        if (static_cast<uint32_t>(g) < pairs && ov[2 * g] != PCRE2_UNSET)
        {
            s.start = ov[2 * g];
            s.end = ov[2 * g + 1];
            if (s.end < s.start)
                s.end = s.start;
        }
        out.push_back(s);
    }
}

const std::string kEmpty;

} // namespace

// ---------------------------------------------------------------------------------------------------------------------

Pattern::~Pattern() { free(); }

void Pattern::free()
{
    if (code_)
        pcre2_code_free(static_cast<pcre2_code*>(code_));
    if (lenient_)
        pcre2_code_free(static_cast<pcre2_code*>(lenient_));
    code_ = lenient_ = nullptr;
}

void* Pattern::codeFor(bool validText) const
{
    if (validText || !code_)
        return code_;
    if (!lenient_)
    {
        int error = 0;
        PCRE2_SIZE offset = 0;
        lenient_ = compileWith(source_, options_ | PCRE2_MATCH_INVALID_UTF, error, offset);
    }
    return lenient_ ? lenient_ : code_;
}

Pattern::Pattern(Pattern&& o) noexcept
    : code_(o.code_), lenient_(o.lenient_), options_(o.options_), source_(std::move(o.source_)), flags_(o.flags_),
      groups_(o.groups_), names_(std::move(o.names_))
{
    o.code_ = o.lenient_ = nullptr;
}

Pattern& Pattern::operator=(Pattern&& o) noexcept
{
    if (this != &o)
    {
        free();
        code_ = o.code_;
        lenient_ = o.lenient_;
        options_ = o.options_;
        o.code_ = o.lenient_ = nullptr;
        source_ = std::move(o.source_);
        flags_ = o.flags_;
        groups_ = o.groups_;
        names_ = std::move(o.names_);
    }
    return *this;
}

bool Pattern::compile(std::string_view pattern, int flags, Fail& f)
{
    if (flags < 0 || (flags & ~AllFlags) != 0)
        return fail(f, InvalidArgument, "unknown flags " + std::to_string(flags));
    if (flags & Literal) // PCRE2 refuses the options that mean nothing for plain text: leave them out
        flags &= Literal | Caseless | Anchored;
    uint32_t options = PCRE2_UTF | ((flags & Literal) ? 0 : PCRE2_NEVER_BACKSLASH_C);
    if (flags & Caseless)
        options |= PCRE2_CASELESS;
    if (flags & Multiline)
        options |= PCRE2_MULTILINE;
    if (flags & DotAll)
        options |= PCRE2_DOTALL;
    if (flags & Extended)
        options |= PCRE2_EXTENDED;
    if (flags & Unicode)
        options |= PCRE2_UCP;
    if (flags & Ungreedy)
        options |= PCRE2_UNGREEDY;
    if (flags & Anchored)
        options |= PCRE2_ANCHORED;
    if (flags & Literal)
        options |= PCRE2_LITERAL;
    if (flags & NoAutoCapture)
        options |= PCRE2_NO_AUTO_CAPTURE;

    int error = 0;
    PCRE2_SIZE offset = 0;
    pcre2_code* code = compileWith(pattern, options, error, offset);
    if (!code)
    {
        if (error == PCRE2_ERROR_NOMEMORY || error == PCRE2_ERROR_HEAP_FAILED)
            return fail(f, OutOfMemory, "not enough memory");
        fail(f, BadPattern, pcreMessage(error));
        f.offset = offset;
        f.hasOffset = true;
        return false;
    }
    uint32_t captures = 0, nameCount = 0, entrySize = 0;
    PCRE2_SPTR table = nullptr;
    pcre2_pattern_info(code, PCRE2_INFO_CAPTURECOUNT, &captures);
    pcre2_pattern_info(code, PCRE2_INFO_NAMECOUNT, &nameCount);
    pcre2_pattern_info(code, PCRE2_INFO_NAMEENTRYSIZE, &entrySize);
    pcre2_pattern_info(code, PCRE2_INFO_NAMETABLE, &table);
    std::vector<std::string> names(captures + 1);
    for (uint32_t i = 0; i < nameCount; i++)
    {
        const PCRE2_SPTR e = table + i * entrySize;
        const unsigned group = (static_cast<unsigned>(e[0]) << 8) | e[1];
        if (group <= captures && names[group].empty()) // (?| ) or (?J) can give a group two names: the first one
            names[group] = reinterpret_cast<const char*>(e + 2);
    }
    free();
    code_ = code;
    options_ = options;
    source_ = std::string(pattern);
    flags_ = flags;
    groups_ = static_cast<int>(captures);
    names_ = std::move(names);
    return true;
}

const std::string& Pattern::name(int group) const
{
    if (group < 0 || group >= static_cast<int>(names_.size()))
        return kEmpty;
    return names_[static_cast<std::size_t>(group)];
}

int Pattern::indexOf(std::string_view name) const
{
    if (!code_ || name.empty())
        return -1;
    std::string n(name);
    const int r = pcre2_substring_number_from_name(static_cast<pcre2_code*>(code_), reinterpret_cast<PCRE2_SPTR>(n.c_str()));
    return r >= 0 ? r : -1;
}

long find(const Pattern& p, std::string_view text, std::size_t start, std::size_t max, const Limits& limits,
          std::vector<Span>& out, Fail& f)
{
    out.clear();
    return iterate(p, text, start, max, limits, f, [&](pcre2_match_data* md, std::size_t, uint32_t, pcre2_code*) {
        spans(p, md, out);
        return true;
    });
}

int matchWhole(const Pattern& p, std::string_view text, const Limits& limits, Fail& f)
{
    if (!p.valid())
        return fail(f, InvalidHandle, "no such pattern"), InvalidHandle;
    pcre2_match_context* ctx = contextFor(limits);
    const bool valid = validUtf8(text);
    pcre2_code* code = codeOf(p, valid);
    MatchData data(code);
    if (!ctx || !data.md || !code)
        return fail(f, OutOfMemory, "not enough memory"), OutOfMemory;
    const int rc = pcre2_match(code, reinterpret_cast<PCRE2_SPTR>(text.data()), text.size(), 0,
                               PCRE2_ANCHORED | PCRE2_ENDANCHORED | (valid ? PCRE2_NO_UTF_CHECK : 0), data.md, ctx);
    if (rc == PCRE2_ERROR_NOMATCH)
        return 0;
    if (rc < 0)
        return matchError(rc, limits, f);
    return 1;
}

long replace(const Pattern& p, std::string_view text, std::string_view replacement, std::size_t max,
             const Limits& limits, std::string& out, Fail& f)
{
    out.clear();
    if (!validUtf8(replacement))
        return fail(f, BadReplacement, "the replacement is not valid UTF-8"), BadReplacement;
    pcre2_match_context* ctx = contextFor(limits);
    std::size_t copied = 0; // bytes of text already in out
    std::vector<PCRE2_UCHAR> buffer(256);
    int error = 0;
    const auto* subject = reinterpret_cast<PCRE2_SPTR>(text.data());
    const long n = iterate(p, text, 0, max, limits, f, [&](pcre2_match_data* md, std::size_t at, uint32_t how, pcre2_code* code) {
        const PCRE2_SIZE* ov = pcre2_get_ovector_pointer(md);
        const std::size_t s = ov[0], e = ov[1] < ov[0] ? ov[0] : ov[1];
        for (int attempt = 0; attempt < 2; attempt++)
        {
            PCRE2_SIZE size = buffer.size();
            // the same start and options as the match (after an empty match the retry is anchored and not empty)
            const int rc = pcre2_substitute(code, subject, text.size(), at,
                                            PCRE2_SUBSTITUTE_MATCHED | PCRE2_SUBSTITUTE_REPLACEMENT_ONLY |
                                                PCRE2_SUBSTITUTE_UNSET_EMPTY | PCRE2_SUBSTITUTE_OVERFLOW_LENGTH | how,
                                            md, ctx, reinterpret_cast<PCRE2_SPTR>(replacement.data()),
                                            replacement.size(), buffer.data(), &size);
            if (rc == PCRE2_ERROR_NOMEMORY && attempt == 0)
            {
                buffer.resize(size + 1);
                continue;
            }
            if (rc < 0)
            {
                error = rc;
                return false;
            }
            if (s > copied)
                out.append(text.data() + copied, s - copied);
            out.append(reinterpret_cast<const char*>(buffer.data()), size);
            if (e > copied)
                copied = e;
            return true;
        }
        error = PCRE2_ERROR_NOMEMORY;
        return false;
    });
    if (n < 0)
        return n;
    if (error != 0)
    {
        out.clear();
        if (error == PCRE2_ERROR_NOMEMORY)
            return fail(f, OutOfMemory, "not enough memory"), OutOfMemory;
        if (error == PCRE2_ERROR_MATCHLIMIT || error == PCRE2_ERROR_DEPTHLIMIT || error == PCRE2_ERROR_HEAPLIMIT)
            return matchError(error, limits, f);
        return fail(f, BadReplacement, "replacement: " + pcreMessage(error)), BadReplacement;
    }
    if (copied < text.size())
        out.append(text.data() + copied, text.size() - copied);
    return n;
}

long split(const Pattern& p, std::string_view text, std::size_t max, const Limits& limits, std::vector<Span>& pieces,
           Fail& f)
{
    pieces.clear();
    std::size_t from = 0;
    long cuts = 0;
    const long n = iterate(p, text, 0, 0, limits, f, [&](pcre2_match_data* md, std::size_t, uint32_t, pcre2_code*) {
        if (max && pieces.size() + 1 >= max)
            return false;
        const PCRE2_SIZE* ov = pcre2_get_ovector_pointer(md);
        const std::size_t s = ov[0], e = ov[1] < ov[0] ? ov[0] : ov[1];
        if (s == e && (s == 0 || s >= text.size() || s == from))
            return true; // an empty match at the ends or right after the last cut makes no empty piece
        Span piece;
        piece.start = from;
        piece.end = s;
        pieces.push_back(piece);
        from = e;
        cuts++;
        return true;
    });
    if (n < 0)
    {
        pieces.clear();
        return n;
    }
    Span last;
    last.start = from;
    last.end = text.size();
    pieces.push_back(last);
    (void)cuts;
    return static_cast<long>(pieces.size());
}

bool validUtf8(std::string_view text)
{
    const auto* s = reinterpret_cast<const unsigned char*>(text.data());
    const std::size_t n = text.size();
    std::size_t i = 0;
    while (i < n)
    {
        const unsigned c = s[i];
        if (c < 0x80)
        {
            i++;
            continue;
        }
        std::size_t len;
        unsigned cp;
        if (c >= 0xC2 && c <= 0xDF)
            len = 2, cp = c & 0x1F;
        else if (c >= 0xE0 && c <= 0xEF)
            len = 3, cp = c & 0x0F;
        else if (c >= 0xF0 && c <= 0xF4)
            len = 4, cp = c & 0x07;
        else
            return false;
        if (i + len > n)
            return false;
        for (std::size_t k = 1; k < len; k++)
        {
            if ((s[i + k] & 0xC0) != 0x80)
                return false;
            cp = (cp << 6) | (s[i + k] & 0x3F);
        }
        if ((len == 3 && (cp < 0x800 || (cp >= 0xD800 && cp <= 0xDFFF))) || (len == 4 && (cp < 0x10000 || cp > 0x10FFFF)))
            return false;
        i += len;
    }
    return true;
}

std::string escape(std::string_view text)
{
    std::string out;
    out.reserve(text.size() + 8);
    for (const char c : text)
    {
        const auto u = static_cast<unsigned char>(c);
        const bool word = (u >= '0' && u <= '9') || (u >= 'A' && u <= 'Z') || (u >= 'a' && u <= 'z') || u == '_';
        if (u < 0x80 && !word)
            out += '\\';
        out += c;
    }
    return out;
}

std::string libraryVersion()
{
    char buffer[64] = {};
    pcre2_config(PCRE2_CONFIG_VERSION, buffer);
    return buffer;
}

// ---------------------------------------------------------------------------------------------------------------------

std::size_t Positions::width(unsigned char lead) const
{
    if (lead < 0xC0)
        return 1; // ASCII, or a stray continuation byte
    if (lead < 0xE0)
        return 2;
    if (lead < 0xF0)
        return 3;
    if (lead < 0xF8)
        return 4;
    return 1;
}

std::size_t Positions::charOf(std::size_t byte)
{
    if (byte > text_.size())
        byte = text_.size();
    while (byte_ > byte) // step back, character by character
    {
        std::size_t b = byte_ - 1, k = 0;
        while (b > 0 && k < 3 && (static_cast<unsigned char>(text_[b]) & 0xC0) == 0x80)
            b--, k++;
        if (width(static_cast<unsigned char>(text_[b])) != byte_ - b)
            b = byte_ - 1; // not one whole character: one byte, as going forward counts it
        char_ -= (utf16_ && byte_ - b == 4) ? 2 : 1;
        byte_ = b;
    }
    while (byte_ < byte)
    {
        const auto lead = static_cast<unsigned char>(text_[byte_]);
        std::size_t w = width(lead);
        // a broken sequence counts byte by byte
        for (std::size_t k = 1; k < w; k++)
            if (byte_ + k >= text_.size() || (static_cast<unsigned char>(text_[byte_ + k]) & 0xC0) != 0x80)
            {
                w = 1;
                break;
            }
        if (byte_ + w > byte)
            break;
        byte_ += w;
        char_ += (utf16_ && w == 4) ? 2 : 1;
    }
    return char_;
}

std::size_t Positions::byteOf(std::size_t chars)
{
    if (chars < char_)
        byte_ = char_ = 0;
    while (char_ < chars && byte_ < text_.size())
    {
        const auto lead = static_cast<unsigned char>(text_[byte_]);
        std::size_t w = width(lead);
        for (std::size_t k = 1; k < w; k++)
            if (byte_ + k >= text_.size() || (static_cast<unsigned char>(text_[byte_ + k]) & 0xC0) != 0x80)
            {
                w = 1;
                break;
            }
        const std::size_t units = (utf16_ && w == 4) ? 2 : 1;
        if (char_ + units > chars)
            break;
        byte_ += w;
        char_ += units;
    }
    return byte_;
}

} // namespace gmrx
