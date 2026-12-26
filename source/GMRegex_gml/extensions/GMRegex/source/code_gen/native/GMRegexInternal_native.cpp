// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMRegexInternal_native.h"
#include "GMRegexInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

GMEXPORT char* __EXT_NATIVE__regex_get_version()
{
    static std::string __result;
    __result = regex_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__regex_library_version()
{
    static std::string __result;
    __result = regex_library_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__regex_is_ready()
{
    auto&& __result = regex_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_last_error_code()
{
    auto&& __result = regex_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__regex_last_error()
{
    static std::string __result;
    __result = regex_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__regex_last_error_offset()
{
    auto&& __result = regex_last_error_offset();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_set_limits(double match_limit, double depth_limit, double heap_limit_kb)
{
    auto&& __result = regex_set_limits(static_cast<double>(match_limit), static_cast<double>(depth_limit), static_cast<double>(heap_limit_kb));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_get_match_limit()
{
    auto&& __result = regex_get_match_limit();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_get_depth_limit()
{
    auto&& __result = regex_get_depth_limit();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_get_heap_limit()
{
    auto&& __result = regex_get_heap_limit();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_count()
{
    auto&& __result = regex_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_free_all()
{
    regex_free_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE____regex_compile(char* pattern, double flags)
{
    auto&& __result = __regex_compile(pattern, static_cast<double>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_free(double re)
{
    auto&& __result = regex_free(static_cast<double>(re));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_exists(double re)
{
    auto&& __result = regex_exists(static_cast<double>(re));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__regex_get_pattern(double re)
{
    static std::string __result;
    __result = regex_get_pattern(static_cast<double>(re));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__regex_get_flags(double re)
{
    auto&& __result = regex_get_flags(static_cast<double>(re));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_group_count(double re)
{
    auto&& __result = regex_group_count(static_cast<double>(re));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__regex_group_name(double re, double group)
{
    static std::string __result;
    __result = regex_group_name(static_cast<double>(re), static_cast<double>(group));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__regex_group_index(double re, char* name)
{
    auto&& __result = regex_group_index(static_cast<double>(re), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____regex_test(double re, char* text, double start)
{
    auto&& __result = __regex_test(static_cast<double>(re), text, static_cast<double>(start));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____regex_test_full(double re, char* text)
{
    auto&& __result = __regex_test_full(static_cast<double>(re), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____regex_exec(double re, char* text, double start, double max)
{
    auto&& __result = __regex_exec(static_cast<double>(re), text, static_cast<double>(start), static_cast<double>(max));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_result_count()
{
    auto&& __result = regex_result_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_result_groups()
{
    auto&& __result = regex_result_groups();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_result_start(double index, double group)
{
    auto&& __result = regex_result_start(static_cast<double>(index), static_cast<double>(group));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__regex_result_length(double index, double group)
{
    auto&& __result = regex_result_length(static_cast<double>(index), static_cast<double>(group));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__regex_result_text(double index, double group)
{
    static std::string __result;
    __result = regex_result_text(static_cast<double>(index), static_cast<double>(group));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__regex_result_named(double index, char* name)
{
    static std::string __result;
    __result = regex_result_named(static_cast<double>(index), name);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__regex_result_before(double index)
{
    static std::string __result;
    __result = regex_result_before(static_cast<double>(index));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____regex_replace(double re, char* text, char* replacement, double max)
{
    static std::string __result;
    __result = __regex_replace(static_cast<double>(re), text, replacement, static_cast<double>(max));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__regex_replace_count()
{
    auto&& __result = regex_replace_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____regex_split(double re, char* text, double max)
{
    auto&& __result = __regex_split(static_cast<double>(re), text, static_cast<double>(max));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__regex_escape(char* text)
{
    static std::string __result;
    __result = regex_escape(text);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____regex_set_units(double units)
{
    __regex_set_units(static_cast<double>(units));
    return 0;
}

GMEXPORT char* __EXT_NATIVE____regex_results_list(double group)
{
    static std::string __result;
    __result = __regex_results_list(static_cast<double>(group));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____regex_test_many(double re, char* list, double full)
{
    static std::string __result;
    __result = __regex_test_many(static_cast<double>(re), list, static_cast<double>(full));
    return (char*)__result.c_str();
}

