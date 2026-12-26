/**
 * @function_partial regex_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_library_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial regex_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_last_error_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_set_limits
 * @param {Real} match_limit
 * @param {Real} depth_limit
 * @param {Real} heap_limit_kb
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_get_match_limit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_get_depth_limit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_get_heap_limit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_free_all
 * @function_end
 */

/**
 * @function_partial __regex_compile
 * @param {String} pattern
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_free
 * @param {Real} re
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_exists
 * @param {Real} re
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial regex_get_pattern
 * @param {Real} re
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_get_flags
 * @param {Real} re
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_group_count
 * @param {Real} re
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_group_name
 * @param {Real} re
 * @param {Real} group
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_group_index
 * @param {Real} re
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __regex_test
 * @param {Real} re
 * @param {String} text
 * @param {Real} start
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __regex_test_full
 * @param {Real} re
 * @param {String} text
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __regex_exec
 * @param {Real} re
 * @param {String} text
 * @param {Real} start
 * @param {Real} max
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_result_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_result_groups
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_result_start
 * @param {Real} index
 * @param {Real} group
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_result_length
 * @param {Real} index
 * @param {Real} group
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_result_text
 * @param {Real} index
 * @param {Real} group
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_result_named
 * @param {Real} index
 * @param {String} name
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_result_before
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __regex_replace
 * @param {Real} re
 * @param {String} text
 * @param {String} replacement
 * @param {Real} max
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial regex_replace_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __regex_split
 * @param {Real} re
 * @param {String} text
 * @param {Real} max
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial regex_escape
 * @param {String} text
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __regex_set_units
 * @param {Real} units
 * @function_end
 */

/**
 * @function_partial __regex_results_list
 * @param {Real} group
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __regex_test_many
 * @param {Real} re
 * @param {String} list
 * @param {Real} full
 * @returns {String}
 * @function_end
 */

/**
 * @enum_partial RegexError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member BadPattern
 * @member TooComplex
 * @member BadReplacement
 * @member NotReady
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial RegexFlag
 * @member None
 * @member Caseless
 * @member Multiline
 * @member DotAll
 * @member Extended
 * @member Unicode
 * @member Ungreedy
 * @member Anchored
 * @member Literal
 * @member NoAutoCapture
 * @enum_end
 */

