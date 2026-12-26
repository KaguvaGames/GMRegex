package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMRegexBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMRegexInternal extends RunnerSocial {
    public String __EXT_NATIVE__regex_get_version()
    {
        return __EXT_JNI__regex_get_version();
    }
    public String __EXT_NATIVE__regex_library_version()
    {
        return __EXT_JNI__regex_library_version();
    }
    public double __EXT_NATIVE__regex_is_ready()
    {
        return __EXT_JNI__regex_is_ready();
    }
    public double __EXT_NATIVE__regex_last_error_code()
    {
        return __EXT_JNI__regex_last_error_code();
    }
    public String __EXT_NATIVE__regex_last_error()
    {
        return __EXT_JNI__regex_last_error();
    }
    public double __EXT_NATIVE__regex_last_error_offset()
    {
        return __EXT_JNI__regex_last_error_offset();
    }
    public double __EXT_NATIVE__regex_set_limits(double match_limit, double depth_limit, double heap_limit_kb)
    {
        return __EXT_JNI__regex_set_limits(match_limit, depth_limit, heap_limit_kb);
    }
    public double __EXT_NATIVE__regex_get_match_limit()
    {
        return __EXT_JNI__regex_get_match_limit();
    }
    public double __EXT_NATIVE__regex_get_depth_limit()
    {
        return __EXT_JNI__regex_get_depth_limit();
    }
    public double __EXT_NATIVE__regex_get_heap_limit()
    {
        return __EXT_JNI__regex_get_heap_limit();
    }
    public double __EXT_NATIVE__regex_count()
    {
        return __EXT_JNI__regex_count();
    }
    public double __EXT_NATIVE__regex_free_all()
    {
        return __EXT_JNI__regex_free_all();
    }
    public double __EXT_NATIVE____regex_compile(String pattern, double flags)
    {
        return __EXT_JNI____regex_compile(pattern, flags);
    }
    public double __EXT_NATIVE__regex_free(double re)
    {
        return __EXT_JNI__regex_free(re);
    }
    public double __EXT_NATIVE__regex_exists(double re)
    {
        return __EXT_JNI__regex_exists(re);
    }
    public String __EXT_NATIVE__regex_get_pattern(double re)
    {
        return __EXT_JNI__regex_get_pattern(re);
    }
    public double __EXT_NATIVE__regex_get_flags(double re)
    {
        return __EXT_JNI__regex_get_flags(re);
    }
    public double __EXT_NATIVE__regex_group_count(double re)
    {
        return __EXT_JNI__regex_group_count(re);
    }
    public String __EXT_NATIVE__regex_group_name(double re, double group)
    {
        return __EXT_JNI__regex_group_name(re, group);
    }
    public double __EXT_NATIVE__regex_group_index(double re, String name)
    {
        return __EXT_JNI__regex_group_index(re, name);
    }
    public double __EXT_NATIVE____regex_test(double re, String text, double start)
    {
        return __EXT_JNI____regex_test(re, text, start);
    }
    public double __EXT_NATIVE____regex_test_full(double re, String text)
    {
        return __EXT_JNI____regex_test_full(re, text);
    }
    public double __EXT_NATIVE____regex_exec(double re, String text, double start, double max)
    {
        return __EXT_JNI____regex_exec(re, text, start, max);
    }
    public double __EXT_NATIVE__regex_result_count()
    {
        return __EXT_JNI__regex_result_count();
    }
    public double __EXT_NATIVE__regex_result_groups()
    {
        return __EXT_JNI__regex_result_groups();
    }
    public double __EXT_NATIVE__regex_result_start(double index, double group)
    {
        return __EXT_JNI__regex_result_start(index, group);
    }
    public double __EXT_NATIVE__regex_result_length(double index, double group)
    {
        return __EXT_JNI__regex_result_length(index, group);
    }
    public String __EXT_NATIVE__regex_result_text(double index, double group)
    {
        return __EXT_JNI__regex_result_text(index, group);
    }
    public String __EXT_NATIVE__regex_result_named(double index, String name)
    {
        return __EXT_JNI__regex_result_named(index, name);
    }
    public String __EXT_NATIVE__regex_result_before(double index)
    {
        return __EXT_JNI__regex_result_before(index);
    }
    public String __EXT_NATIVE____regex_replace(double re, String text, String replacement, double max)
    {
        return __EXT_JNI____regex_replace(re, text, replacement, max);
    }
    public double __EXT_NATIVE__regex_replace_count()
    {
        return __EXT_JNI__regex_replace_count();
    }
    public double __EXT_NATIVE____regex_split(double re, String text, double max)
    {
        return __EXT_JNI____regex_split(re, text, max);
    }
    public String __EXT_NATIVE__regex_escape(String text)
    {
        return __EXT_JNI__regex_escape(text);
    }
    public double __EXT_NATIVE____regex_set_units(double units)
    {
        return __EXT_JNI____regex_set_units(units);
    }
    public String __EXT_NATIVE____regex_results_list(double group)
    {
        return __EXT_JNI____regex_results_list(group);
    }
    public String __EXT_NATIVE____regex_test_many(double re, String list, double full)
    {
        return __EXT_JNI____regex_test_many(re, list, full);
    }
}