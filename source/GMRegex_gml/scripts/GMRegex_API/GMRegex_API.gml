// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum RegexError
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
}

enum RegexFlag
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
}

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

// Skipping function regex_get_version (no wrapper is required)


// Skipping function regex_library_version (no wrapper is required)


// Skipping function regex_is_ready (no wrapper is required)


// Skipping function regex_last_error_code (no wrapper is required)


// Skipping function regex_last_error (no wrapper is required)


// Skipping function regex_last_error_offset (no wrapper is required)


// Skipping function regex_set_limits (no wrapper is required)


// Skipping function regex_get_match_limit (no wrapper is required)


// Skipping function regex_get_depth_limit (no wrapper is required)


// Skipping function regex_get_heap_limit (no wrapper is required)


// Skipping function regex_count (no wrapper is required)


// Skipping function regex_free_all (no wrapper is required)


// Skipping function __regex_compile (no wrapper is required)


// Skipping function regex_free (no wrapper is required)


// Skipping function regex_exists (no wrapper is required)


// Skipping function regex_get_pattern (no wrapper is required)


// Skipping function regex_get_flags (no wrapper is required)


// Skipping function regex_group_count (no wrapper is required)


// Skipping function regex_group_name (no wrapper is required)


// Skipping function regex_group_index (no wrapper is required)


// Skipping function __regex_test (no wrapper is required)


// Skipping function __regex_test_full (no wrapper is required)


// Skipping function __regex_exec (no wrapper is required)


// Skipping function regex_result_count (no wrapper is required)


// Skipping function regex_result_groups (no wrapper is required)


// Skipping function regex_result_start (no wrapper is required)


// Skipping function regex_result_length (no wrapper is required)


// Skipping function regex_result_text (no wrapper is required)


// Skipping function regex_result_named (no wrapper is required)


// Skipping function regex_result_before (no wrapper is required)


// Skipping function __regex_replace (no wrapper is required)


// Skipping function regex_replace_count (no wrapper is required)


// Skipping function __regex_split (no wrapper is required)


// Skipping function regex_escape (no wrapper is required)


// Skipping function __regex_set_units (no wrapper is required)


// Skipping function __regex_results_list (no wrapper is required)


// Skipping function __regex_test_many (no wrapper is required)


/// @ignore
function __GMRegex_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMRegex_is_available()
{
    static __available__ = extension_exists("GMRegex");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export RegexError, RegexFlag
