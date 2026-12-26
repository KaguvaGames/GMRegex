// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class RegexError : std::int32_t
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

    enum class RegexFlag : std::int32_t
    {
        None = 0,
        Caseless = 1,
        Multiline = 2,
        DotAll = 4,
        Extended = 8,
        Unicode = 16,
        Ungreedy = 32,
        Anchored = 64,
        Literal = 128,
        NoAutoCapture = 256
    };

}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

std::string regex_get_version();
std::string regex_library_version();
bool regex_is_ready();
std::int32_t regex_last_error_code();
std::string regex_last_error();
std::int32_t regex_last_error_offset();
std::int32_t regex_set_limits(double match_limit, double depth_limit, double heap_limit_kb);
double regex_get_match_limit();
double regex_get_depth_limit();
double regex_get_heap_limit();
std::int32_t regex_count();
void regex_free_all();
double __regex_compile(std::string_view pattern, double flags);
std::int32_t regex_free(double re);
bool regex_exists(double re);
std::string regex_get_pattern(double re);
std::int32_t regex_get_flags(double re);
std::int32_t regex_group_count(double re);
std::string regex_group_name(double re, double group);
std::int32_t regex_group_index(double re, std::string_view name);
bool __regex_test(double re, std::string_view text, double start);
bool __regex_test_full(double re, std::string_view text);
std::int32_t __regex_exec(double re, std::string_view text, double start, double max);
std::int32_t regex_result_count();
std::int32_t regex_result_groups();
double regex_result_start(double index, double group);
double regex_result_length(double index, double group);
std::string regex_result_text(double index, double group);
std::string regex_result_named(double index, std::string_view name);
std::string regex_result_before(double index);
std::string __regex_replace(double re, std::string_view text, std::string_view replacement, double max);
std::int32_t regex_replace_count();
std::int32_t __regex_split(double re, std::string_view text, double max);
std::string regex_escape(std::string_view text);
void __regex_set_units(double units);
std::string __regex_results_list(double group);
std::string __regex_test_many(double re, std::string_view list, double full);
