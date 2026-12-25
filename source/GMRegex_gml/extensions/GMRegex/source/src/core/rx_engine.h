// GMRegex core: PCRE2 behind a small C++ interface. No GameMaker in it: tests/core_test.cpp uses it alone.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace gmrx
{

// Error codes, the same numbers as the enum RegexError of the spec
enum Code : int
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BadPattern = -4,
    TooComplex = -5,
    BadReplacement = -6,
    NotReady = -7,
    Failed = -8
};

// Flags, the same numbers as the enum RegexFlag of the spec
enum Flag : int
{
    Caseless = 1,
    Multiline = 2,
    DotAll = 4,
    Extended = 8,
    Unicode = 16,
    Ungreedy = 32,
    Anchored = 64,
    Literal = 128,
    NoAutoCapture = 256,
    AllFlags = 511
};

struct Fail
{
    int code = Ok;
    std::string message;
    std::size_t offset = 0; // bytes into the pattern, for BadPattern
    bool hasOffset = false;
};

struct Limits
{
    std::uint32_t match = 1000000;   // steps of the matcher (backtracking) for one search
    std::uint32_t depth = 10000;     // nested backtracking points
    std::uint32_t heapKb = 16384;    // memory for backtracking, in KiB
};

// One group of one match, in bytes of the text. start == npos: the group took no part.
struct Span
{
    std::size_t start = npos;
    std::size_t end = npos;
    static constexpr std::size_t npos = static_cast<std::size_t>(-1);
    bool set() const { return start != npos; }
};

class Pattern
{
  public:
    Pattern() = default;
    ~Pattern();
    Pattern(const Pattern&) = delete;
    Pattern& operator=(const Pattern&) = delete;
    Pattern(Pattern&& o) noexcept;
    Pattern& operator=(Pattern&& o) noexcept;

    // false and f filled when the pattern is wrong
    bool compile(std::string_view pattern, int flags, Fail& f);

    bool valid() const { return code_ != nullptr; }
    const std::string& source() const { return source_; }
    int flags() const { return flags_; }
    int groups() const { return groups_; }                  // capture groups, without group 0
    const std::string& name(int group) const;               // "" when unnamed
    int indexOf(std::string_view name) const;                // -1 when no group has that name
    void* code() const { return code_; }
    // The code for a text: valid UTF-8 uses the fast code (the text is checked once, not at every match); a text with broken
    // UTF-8 uses a second code made on first use, which PCRE2 lets search such text (more slowly)
    void* codeFor(bool validText) const;

  private:
    void free();
    void* code_ = nullptr;            // pcre2_code
    mutable void* lenient_ = nullptr; // pcre2_code with PCRE2_MATCH_INVALID_UTF, made when needed
    std::uint32_t options_ = 0;
    std::string source_;
    int flags_ = 0;
    int groups_ = 0;
    std::vector<std::string> names_; // by group number, [0] unused
};

// Searches text from byte `start`. Fills `out` with (groups + 1) spans per match, for at most `max` matches (0: all).
// Returns the number of matches, or a negative Code with f filled.
long find(const Pattern& p, std::string_view text, std::size_t start, std::size_t max, const Limits& limits,
          std::vector<Span>& out, Fail& f);

// Whole text matches (anchored at both ends): 1, 0 or a negative Code
int matchWhole(const Pattern& p, std::string_view text, const Limits& limits, Fail& f);

// Replaces at most max matches (0: all). $1, ${2}, ${name} and $$ in the replacement. Returns the number replaced or a
// negative Code.
long replace(const Pattern& p, std::string_view text, std::string_view replacement, std::size_t max,
             const Limits& limits, std::string& out, Fail& f);

// Pieces of text between matches, at most max pieces (0: all; the last piece holds the rest). Empty matches at the
// very start or end make no empty pieces. Returns the number of pieces or a negative Code.
long split(const Pattern& p, std::string_view text, std::size_t max, const Limits& limits, std::vector<Span>& pieces,
           Fail& f);

// Is this valid UTF-8 (no overlong forms, no surrogates, nothing above U+10FFFF)?
bool validUtf8(std::string_view text);

// The text with every character that means something in a pattern escaped with a backslash
std::string escape(std::string_view text);

// "10.50 2026-12-15"
std::string libraryVersion();

// Character positions. GameMaker counts characters (code points) on native platforms; a browser counts UTF-16 units,
// so a character above U+FFFF counts 2 there. Moves a cursor, so mostly increasing offsets cost little.
class Positions
{
  public:
    Positions(std::string_view text, bool utf16) : text_(text), utf16_(utf16) {}
    std::size_t charOf(std::size_t byte);    // characters before this byte
    std::size_t byteOf(std::size_t chars);   // the byte where character number `chars` (from 0) starts; size() past the end

  private:
    std::size_t width(unsigned char lead) const;
    std::string_view text_;
    bool utf16_;
    std::size_t byte_ = 0, char_ = 0;
};

} // namespace gmrx
