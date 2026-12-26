package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMRegexBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMRegex");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native String __EXT_JNI__regex_get_version();
    public static native String __EXT_JNI__regex_library_version();
    public static native double __EXT_JNI__regex_is_ready();
    public static native double __EXT_JNI__regex_last_error_code();
    public static native String __EXT_JNI__regex_last_error();
    public static native double __EXT_JNI__regex_last_error_offset();
    public static native double __EXT_JNI__regex_set_limits(double match_limit, double depth_limit, double heap_limit_kb);
    public static native double __EXT_JNI__regex_get_match_limit();
    public static native double __EXT_JNI__regex_get_depth_limit();
    public static native double __EXT_JNI__regex_get_heap_limit();
    public static native double __EXT_JNI__regex_count();
    public static native double __EXT_JNI__regex_free_all();
    public static native double __EXT_JNI____regex_compile(String pattern, double flags);
    public static native double __EXT_JNI__regex_free(double re);
    public static native double __EXT_JNI__regex_exists(double re);
    public static native String __EXT_JNI__regex_get_pattern(double re);
    public static native double __EXT_JNI__regex_get_flags(double re);
    public static native double __EXT_JNI__regex_group_count(double re);
    public static native String __EXT_JNI__regex_group_name(double re, double group);
    public static native double __EXT_JNI__regex_group_index(double re, String name);
    public static native double __EXT_JNI____regex_test(double re, String text, double start);
    public static native double __EXT_JNI____regex_test_full(double re, String text);
    public static native double __EXT_JNI____regex_exec(double re, String text, double start, double max);
    public static native double __EXT_JNI__regex_result_count();
    public static native double __EXT_JNI__regex_result_groups();
    public static native double __EXT_JNI__regex_result_start(double index, double group);
    public static native double __EXT_JNI__regex_result_length(double index, double group);
    public static native String __EXT_JNI__regex_result_text(double index, double group);
    public static native String __EXT_JNI__regex_result_named(double index, String name);
    public static native String __EXT_JNI__regex_result_before(double index);
    public static native String __EXT_JNI____regex_replace(double re, String text, String replacement, double max);
    public static native double __EXT_JNI__regex_replace_count();
    public static native double __EXT_JNI____regex_split(double re, String text, double max);
    public static native String __EXT_JNI__regex_escape(String text);
    public static native double __EXT_JNI____regex_set_units(double units);
    public static native String __EXT_JNI____regex_results_list(double group);
    public static native String __EXT_JNI____regex_test_many(double re, String list, double full);
}