// Tests of src/core alone (no GameMaker): fixed cases, then random patterns on random text. Prints one checksum of every
// result, which must be the same on every platform (tests/run.sh; the WebAssembly build runs it in node).
#include "rx_engine.h"

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

using namespace gmrx;

namespace
{
int gChecks = 0, gFailed = 0;
std::uint64_t gHash = 1469598103934665603ull;

void mix(const std::string& s)
{
    for (unsigned char c : s)
    {
        gHash ^= c;
        gHash *= 1099511628211ull;
    }
    gHash ^= 0xFF;
    gHash *= 1099511628211ull;
}

void check(bool ok, const std::string& what)
{
    gChecks++;
    if (!ok)
    {
        gFailed++;
        std::printf("FAIL %s\n", what.c_str());
    }
}

// All matches as "start-end:text|group..." in characters
std::string all(const char* pattern, int flags, const std::string& text, std::size_t max = 0)
{
    Pattern p;
    Fail f;
    if (!p.compile(pattern, flags, f))
        return "E" + std::to_string(f.code) + ":" + f.message;
    std::vector<Span> spans;
    Limits l;
    const long n = find(p, text, 0, max, l, spans, f);
    if (n < 0)
        return "E" + std::to_string(f.code);
    std::string out;
    Positions pos(text, false);
    const std::size_t per = static_cast<std::size_t>(p.groups()) + 1;
    for (long m = 0; m < n; m++)
    {
        if (m)
            out += ";";
        for (std::size_t g = 0; g < per; g++)
        {
            const Span& s = spans[static_cast<std::size_t>(m) * per + g];
            if (g)
                out += "|";
            if (!s.set())
                out += "-";
            else
                out += std::to_string(pos.charOf(s.start)) + "-" + std::to_string(pos.charOf(s.end)) + ":" +
                       text.substr(s.start, s.end - s.start);
        }
    }
    return out;
}

std::string rep(const char* pattern, int flags, const std::string& text, const char* with, std::size_t max = 0)
{
    Pattern p;
    Fail f;
    if (!p.compile(pattern, flags, f))
        return "E" + std::to_string(f.code);
    std::string out;
    Limits l;
    const long n = replace(p, text, with, max, l, out, f);
    if (n < 0)
        return "E" + std::to_string(f.code);
    return std::to_string(n) + ":" + out;
}

std::string cut(const char* pattern, const std::string& text, std::size_t max = 0)
{
    Pattern p;
    Fail f;
    if (!p.compile(pattern, 0, f))
        return "E" + std::to_string(f.code);
    std::vector<Span> pieces;
    Limits l;
    const long n = split(p, text, max, l, pieces, f);
    if (n < 0)
        return "E" + std::to_string(f.code);
    std::string out;
    for (std::size_t i = 0; i < pieces.size(); i++)
        out += (i ? "," : "") + std::string("[") + text.substr(pieces[i].start, pieces[i].end - pieces[i].start) + "]";
    return out;
}

void eq(const std::string& got, const std::string& want, const std::string& what)
{
    mix(got);
    check(got == want, what + ": got \"" + got + "\", want \"" + want + "\"");
}

void fixed()
{
    eq(all("\\d+", 0, "a1b22c333"), "1-2:1;3-5:22;6-9:333", "digits");
    eq(all("(\\w)(\\d)?", 0, "a1b"), "0-2:a1|0-1:a|1-2:1;2-3:b|2-3:b|-", "optional group");
    eq(all("(?<y>\\d{4})-(?<m>\\d\\d)", 0, "on 2026-12-25!"), "3-10:2026-12|3-7:2026|8-10:12", "named");
    eq(all("x*", 0, "axb"), "0-0:;1-2:x;2-2:;3-3:", "empty matches");
    eq(all("", 0, "ab"), "0-0:;1-1:;2-2:", "empty pattern");
    eq(all("^\\w+$", Multiline, "one\ntwo\r\nthree"), "0-3:one;4-7:two;9-14:three", "multiline crlf");
    eq(all("^\\w+$", 0, "one\ntwo"), "", "not multiline");
    eq(all("a.c", 0, "a\nc abc"), "4-7:abc", "dot no newline");
    eq(all("a.c", DotAll, "a\nc abc"), "0-3:a\nc;4-7:abc", "dotall");
    eq(all("hello", Caseless, "HeLLo hello"), "0-5:HeLLo;6-11:hello", "caseless");
    eq(all("é", Caseless, "É é"), "0-1:É;2-3:é", "caseless unicode");
    eq(all("\\w+", 0, "añb"), "0-1:a;2-3:b", "ascii word");
    eq(all("\\w+", Unicode, "añb ü"), "0-3:añb;4-5:ü", "unicode word");
    eq(all(".", 0, "a😀b"), "0-1:a;1-2:😀;2-3:b", "emoji is one character");
    eq(all("[😀-😂]+", 0, "x😀😁😂y"), "1-4:😀😁😂", "emoji range");
    eq(all("a b # comment\n c", Extended, "abc"), "0-3:abc", "extended");
    eq(all("a+", Ungreedy, "aaa"), "0-1:a;1-2:a;2-3:a", "ungreedy");
    eq(all("b", Anchored, "abc"), "", "anchored");
    eq(all("a.c", Literal, "abc a.c"), "4-7:a.c", "literal");
    eq(all("(a)(?<n>b)", NoAutoCapture, "ab"), "0-2:ab|1-2:b", "no auto capture");
    eq(all("(?i)abc", 0, "ABC"), "0-3:ABC", "inline flag");
    eq(all("\\bcat\\b", 0, "cat concat cat."), "0-3:cat;11-14:cat", "word boundary");
    eq(all("(?<=\\$)\\d+", 0, "$10 and $200"), "1-3:10;9-12:200", "lookbehind");
    eq(all("\\d+(?= px)", 0, "10 px 20 em"), "0-2:10", "lookahead");
    eq(all("(a|ab)(c|bcd)(d*)", 0, "abcd"), "0-4:abcd|0-1:a|1-4:bcd|4-4:", "alternation");
    eq(all("(\\w+) \\1", 0, "the the cat"), "0-7:the the|0-3:the", "backreference");
    eq(all("\\p{Greek}+", 0, "abc αβγ"), "4-7:αβγ", "script property");
    eq(all("\\d", 0, "1 2 3 4", 2), "0-1:1;2-3:2", "max 2");
    eq(all("\\x{263A}", 0, "☺"), "0-1:☺", "hex char");
    eq(all("[[:alpha:]]+", Unicode, "über"), "0-4:über", "posix class unicode");
    eq(all("\\R", 0, "a\r\nb\nc"), "1-3:\r\n;4-5:\n", "any newline");

    eq(all("(", 0, "x"), "E-4:missing closing parenthesis", "bad pattern");
    eq(all("a{2,1}", 0, "x"), "E-4:numbers out of order in {} quantifier", "bad quantifier");
    eq(all("[z-a]", 0, "x"), "E-4:range out of order in character class", "bad range");
    eq(all("(?<n>a)(?<n>b)", 0, "x"), "E-4:two named subpatterns have the same name (PCRE2_DUPNAMES not set)", "dup names");
    eq(all("\\C", 0, "x"), "E-4:using \\C is disabled by the application", "\\C refused");
    {
        Pattern p;
        Fail f;
        const bool ok = p.compile("ab(c", 0, f);
        check(!ok && f.hasOffset && f.offset == 4, "offset of the error");
        check(!p.compile("x", 1 << 20, f) && f.code == InvalidArgument, "unknown flag");
        check(p.compile("a.b", Literal | Extended | Multiline, f) && p.flags() == Literal, "literal drops other flags");
    }

    eq(rep("\\d+", 0, "a1b22", "#"), "2:a#b#", "replace all");
    eq(rep("\\d+", 0, "a1b22", "#", 1), "1:a#b22", "replace first");
    eq(rep("(\\w+)@(\\w+)", 0, "me@home", "$2 at $1"), "1:home at me", "groups");
    eq(rep("(?<w>\\w+)", 0, "hi you", "<${w}>"), "2:<hi> <you>", "named group");
    eq(rep("x", 0, "axb", "$$"), "1:a$b", "dollar");
    eq(rep("(a)|b", 0, "ab", "[$1]"), "2:[a][]", "unset group is empty");
    eq(rep("x*", 0, "abc", "-"), "4:-a-b-c-", "empty matches");
    eq(rep("a*?", 0, "aa", "<$0>"), "5:<><a><><a><>", "replace after an empty match, retried at the same place");
    eq(rep("q", 0, "abc", "-"), "0:abc", "no match");
    eq(rep("b", 0, "abc", "$9"), "E-6", "group that doesn't exist");
    eq(rep("b", 0, "abc", "${nope}"), "E-6", "name that doesn't exist");
    eq(rep("b", 0, "abc", "$&$&"), "1:abbc", "whole match");
    eq(rep("ö", 0, "aöb😀", "😀"), "1:a😀b😀", "utf-8");

    eq(cut(",\\s*", "a, b,c"), "[a],[b],[c]", "split");
    eq(cut(",", ",a,"), "[],[a],[]", "split edges");
    eq(cut("", "abc"), "[a],[b],[c]", "split empty pattern");
    eq(cut("x*", "axbc"), "[a],[b],[c]", "split empty matches");
    eq(cut(",", "a,b,c,d", 2), "[a],[b,c,d]", "split max");
    eq(cut(",", ""), "[]", "split empty text");
    eq(cut("q", "abc"), "[abc]", "split no match");

    eq(escape("a.b*c(d)[e]{f}^$|?+\\ #-z_9é"), "a\\.b\\*c\\(d\\)\\[e\\]\\{f\\}\\^\\$\\|\\?\\+\\\\\\ \\#\\-z_9é", "escape");
    {
        Pattern p;
        Fail f;
        const std::string tricky = "1+1=2? (yes) [ok] {x} a.b $5 ^_^ \\o/";
        check(p.compile(escape(tricky), 0, f), "escaped text compiles");
        Limits l;
        check(matchWhole(p, tricky, l, f) == 1, "escaped text matches itself");
    }

    // limits
    {
        Pattern p;
        Fail f;
        check(p.compile("^(a+)+$", 0, f), "catastrophic pattern compiles");
        Limits l;
        std::vector<Span> spans;
        const long n = find(p, std::string(40, 'a') + "!", 0, 0, l, spans, f);
        eq(std::to_string(n) + ":" + std::to_string(f.code), "-5:-5", "match limit stops runaway");
        Limits small;
        small.match = 1000;
        check(find(p, std::string(14, 'a') + "!", 0, 0, small, spans, f) == TooComplex, "small limit");
        Pattern deep;
        check(deep.compile("(?:(a)|b)*", 0, f), "deep compiles");
        Limits shallow;
        shallow.depth = 5;
        check(find(deep, std::string(200, 'a'), 0, 0, shallow, spans, f) == TooComplex, "depth limit");
        check(find(p, "aaa", 0, 0, l, spans, f) == 1, "normal after limit");
    }

    // positions
    {
        const std::string t = "a😀é\xff" "b";
        Positions p8(t, false), p16(t, true);
        eq(std::to_string(p8.charOf(1)) + std::to_string(p8.charOf(5)) + std::to_string(p8.charOf(7)) +
               std::to_string(p8.charOf(8)) + std::to_string(p8.charOf(9)) + std::to_string(p8.charOf(5)),
           "123452", "positions utf-8");
        eq(std::to_string(p16.charOf(5)) + std::to_string(p16.charOf(7)) + std::to_string(p16.byteOf(3)) +
               std::to_string(p16.byteOf(2)) + std::to_string(p16.byteOf(6)),
           "34519", "positions utf-16");
        Positions q(t, false);
        eq(std::to_string(q.byteOf(1)) + std::to_string(q.byteOf(2)) + std::to_string(q.byteOf(4)) + std::to_string(q.byteOf(99)),
           "1589", "byteOf");
    }
    {
        // broken UTF-8 in the text: no failure
        const std::string t = "ab\xc3(\xff" "cd";
        eq(all("\\w+", 0, t), "0-2:ab;5-7:cd", "broken utf-8 text");
        eq(rep("\\d", 0, "1\xff" "2", "#"), "2:#\xff#", "replace in broken utf-8 text");
        eq(rep("\\d", 0, "12", "\xff"), "E-6", "broken utf-8 replacement");
        check(validUtf8("aé😀") && !validUtf8("\xc0\x80") && !validUtf8("\xed\xa0\x80") && !validUtf8("\xf4\x90\x80\x80") && !validUtf8("\xe2\x82"), "validUtf8");
    }
    eq(libraryVersion().substr(0, 5), "10.50", "version");
}

// A small random generator of our own: the same numbers everywhere
std::uint32_t gSeed = 12345;
std::uint32_t rnd(std::uint32_t n)
{
    gSeed ^= gSeed << 13;
    gSeed ^= gSeed >> 17;
    gSeed ^= gSeed << 5;
    return gSeed % n;
}

std::string randomPattern(int depth)
{
    static const char* atoms[] = {"a", "b", "c", ".", "\\d", "\\w", "\\s", "[ab]", "[^a]", "é", "😀", "x", "\\b", "^", "$"};
    static const char* quants[] = {"", "", "", "*", "+", "?", "{1,2}", "*?", "+?", "{2}"};
    std::string s;
    const int n = 1 + static_cast<int>(rnd(4));
    for (int i = 0; i < n; i++)
    {
        const std::uint32_t k = rnd(10);
        std::string atom;
        if (k < 7 || depth > 2)
            atom = atoms[rnd(sizeof atoms / sizeof *atoms)];
        else if (k == 7)
            atom = "(" + randomPattern(depth + 1) + ")";
        else if (k == 8)
            atom = "(?:" + randomPattern(depth + 1) + "|" + randomPattern(depth + 1) + ")";
        else
            atom = "(?<g" + std::to_string(depth) + "_" + std::to_string(i) + ">" + randomPattern(depth + 1) + ")";
        s += atom + quants[rnd(sizeof quants / sizeof *quants)];
    }
    return s;
}

std::string randomText()
{
    static const char* parts[] = {"a", "b", "c", "x", " ", "1", "2", "é", "😀", "\n", "ab", "\r\n", "Z"};
    std::string s;
    const int n = static_cast<int>(rnd(24));
    for (int i = 0; i < n; i++)
        s += parts[rnd(sizeof parts / sizeof *parts)];
    return s;
}

void randomRounds(int rounds)
{
    static const char* withs[] = {"-", "[$0]", "$1", "", "<$&>"};
    for (int r = 0; r < rounds; r++)
    {
        const std::string pattern = randomPattern(0);
        const int flags = static_cast<int>(rnd(32)) & (Caseless | Multiline | DotAll | Unicode | Ungreedy);
        for (int t = 0; t < 4; t++)
        {
            const std::string text = randomText();
            mix(all(pattern.c_str(), flags, text));
            mix(rep(pattern.c_str(), flags, text, withs[rnd(5)]));
            mix(cut(pattern.c_str(), text, rnd(3)));
        }
    }
    gChecks++;
}
} // namespace

int main(int argc, char** argv)
{
    const int rounds = argc > 1 ? std::atoi(argv[1]) : 300;
    fixed();
    randomRounds(rounds);
    std::printf("checks %d, failed %d, rounds %d, checksum %016llx\n", gChecks, gFailed, rounds,
                static_cast<unsigned long long>(gHash));
    return gFailed ? 1 : 0;
}
