// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

GMEXPORT char* __EXT_NATIVE__regex_get_version();
GMEXPORT char* __EXT_NATIVE__regex_library_version();
GMEXPORT double __EXT_NATIVE__regex_is_ready();
GMEXPORT double __EXT_NATIVE__regex_last_error_code();
GMEXPORT char* __EXT_NATIVE__regex_last_error();
GMEXPORT double __EXT_NATIVE__regex_last_error_offset();
GMEXPORT double __EXT_NATIVE__regex_set_limits(double match_limit, double depth_limit, double heap_limit_kb);
GMEXPORT double __EXT_NATIVE__regex_get_match_limit();
GMEXPORT double __EXT_NATIVE__regex_get_depth_limit();
GMEXPORT double __EXT_NATIVE__regex_get_heap_limit();
GMEXPORT double __EXT_NATIVE__regex_count();
GMEXPORT double __EXT_NATIVE__regex_free_all();
GMEXPORT double __EXT_NATIVE____regex_compile(char* pattern, double flags);
GMEXPORT double __EXT_NATIVE__regex_free(double re);
GMEXPORT double __EXT_NATIVE__regex_exists(double re);
GMEXPORT char* __EXT_NATIVE__regex_get_pattern(double re);
GMEXPORT double __EXT_NATIVE__regex_get_flags(double re);
GMEXPORT double __EXT_NATIVE__regex_group_count(double re);
GMEXPORT char* __EXT_NATIVE__regex_group_name(double re, double group);
GMEXPORT double __EXT_NATIVE__regex_group_index(double re, char* name);
GMEXPORT double __EXT_NATIVE____regex_test(double re, char* text, double start);
GMEXPORT double __EXT_NATIVE____regex_test_full(double re, char* text);
GMEXPORT double __EXT_NATIVE____regex_exec(double re, char* text, double start, double max);
GMEXPORT double __EXT_NATIVE__regex_result_count();
GMEXPORT double __EXT_NATIVE__regex_result_groups();
GMEXPORT double __EXT_NATIVE__regex_result_start(double index, double group);
GMEXPORT double __EXT_NATIVE__regex_result_length(double index, double group);
GMEXPORT char* __EXT_NATIVE__regex_result_text(double index, double group);
GMEXPORT char* __EXT_NATIVE__regex_result_named(double index, char* name);
GMEXPORT char* __EXT_NATIVE__regex_result_before(double index);
GMEXPORT char* __EXT_NATIVE____regex_replace(double re, char* text, char* replacement, double max);
GMEXPORT double __EXT_NATIVE__regex_replace_count();
GMEXPORT double __EXT_NATIVE____regex_split(double re, char* text, double max);
GMEXPORT char* __EXT_NATIVE__regex_escape(char* text);
GMEXPORT double __EXT_NATIVE____regex_set_units(double units);
GMEXPORT char* __EXT_NATIVE____regex_results_list(double group);
GMEXPORT char* __EXT_NATIVE____regex_test_many(double re, char* list, double full);

