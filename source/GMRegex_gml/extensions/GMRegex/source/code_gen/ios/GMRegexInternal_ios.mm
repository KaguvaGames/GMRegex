// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMRegexInternal_ios.h"
#import "native/GMRegexInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMRegexInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMRegexInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__regex_get_version
{
    return __EXT_NATIVE__regex_get_version();
}
- (char*)__EXT_NATIVE__regex_library_version
{
    return __EXT_NATIVE__regex_library_version();
}
- (double)__EXT_NATIVE__regex_is_ready
{
    return __EXT_NATIVE__regex_is_ready();
}
- (double)__EXT_NATIVE__regex_last_error_code
{
    return __EXT_NATIVE__regex_last_error_code();
}
- (char*)__EXT_NATIVE__regex_last_error
{
    return __EXT_NATIVE__regex_last_error();
}
- (double)__EXT_NATIVE__regex_last_error_offset
{
    return __EXT_NATIVE__regex_last_error_offset();
}
- (double)__EXT_NATIVE__regex_set_limits:(double)match_limit arg1:(double)depth_limit arg2:(double)heap_limit_kb
{
    return __EXT_NATIVE__regex_set_limits(match_limit, depth_limit, heap_limit_kb);
}
- (double)__EXT_NATIVE__regex_get_match_limit
{
    return __EXT_NATIVE__regex_get_match_limit();
}
- (double)__EXT_NATIVE__regex_get_depth_limit
{
    return __EXT_NATIVE__regex_get_depth_limit();
}
- (double)__EXT_NATIVE__regex_get_heap_limit
{
    return __EXT_NATIVE__regex_get_heap_limit();
}
- (double)__EXT_NATIVE__regex_count
{
    return __EXT_NATIVE__regex_count();
}
- (double)__EXT_NATIVE__regex_free_all
{
    return __EXT_NATIVE__regex_free_all();
}
- (double)__EXT_NATIVE____regex_compile:(char*)pattern arg1:(double)flags
{
    return __EXT_NATIVE____regex_compile(pattern, flags);
}
- (double)__EXT_NATIVE__regex_free:(double)re
{
    return __EXT_NATIVE__regex_free(re);
}
- (double)__EXT_NATIVE__regex_exists:(double)re
{
    return __EXT_NATIVE__regex_exists(re);
}
- (char*)__EXT_NATIVE__regex_get_pattern:(double)re
{
    return __EXT_NATIVE__regex_get_pattern(re);
}
- (double)__EXT_NATIVE__regex_get_flags:(double)re
{
    return __EXT_NATIVE__regex_get_flags(re);
}
- (double)__EXT_NATIVE__regex_group_count:(double)re
{
    return __EXT_NATIVE__regex_group_count(re);
}
- (char*)__EXT_NATIVE__regex_group_name:(double)re arg1:(double)group
{
    return __EXT_NATIVE__regex_group_name(re, group);
}
- (double)__EXT_NATIVE__regex_group_index:(double)re arg1:(char*)name
{
    return __EXT_NATIVE__regex_group_index(re, name);
}
- (double)__EXT_NATIVE____regex_test:(double)re arg1:(char*)text arg2:(double)start
{
    return __EXT_NATIVE____regex_test(re, text, start);
}
- (double)__EXT_NATIVE____regex_test_full:(double)re arg1:(char*)text
{
    return __EXT_NATIVE____regex_test_full(re, text);
}
- (double)__EXT_NATIVE____regex_exec:(double)re arg1:(char*)text arg2:(double)start arg3:(double)max
{
    return __EXT_NATIVE____regex_exec(re, text, start, max);
}
- (double)__EXT_NATIVE__regex_result_count
{
    return __EXT_NATIVE__regex_result_count();
}
- (double)__EXT_NATIVE__regex_result_groups
{
    return __EXT_NATIVE__regex_result_groups();
}
- (double)__EXT_NATIVE__regex_result_start:(double)index arg1:(double)group
{
    return __EXT_NATIVE__regex_result_start(index, group);
}
- (double)__EXT_NATIVE__regex_result_length:(double)index arg1:(double)group
{
    return __EXT_NATIVE__regex_result_length(index, group);
}
- (char*)__EXT_NATIVE__regex_result_text:(double)index arg1:(double)group
{
    return __EXT_NATIVE__regex_result_text(index, group);
}
- (char*)__EXT_NATIVE__regex_result_named:(double)index arg1:(char*)name
{
    return __EXT_NATIVE__regex_result_named(index, name);
}
- (char*)__EXT_NATIVE__regex_result_before:(double)index
{
    return __EXT_NATIVE__regex_result_before(index);
}
- (char*)__EXT_NATIVE____regex_replace:(double)re arg1:(char*)text arg2:(char*)replacement arg3:(double)max
{
    return __EXT_NATIVE____regex_replace(re, text, replacement, max);
}
- (double)__EXT_NATIVE__regex_replace_count
{
    return __EXT_NATIVE__regex_replace_count();
}
- (double)__EXT_NATIVE____regex_split:(double)re arg1:(char*)text arg2:(double)max
{
    return __EXT_NATIVE____regex_split(re, text, max);
}
- (char*)__EXT_NATIVE__regex_escape:(char*)text
{
    return __EXT_NATIVE__regex_escape(text);
}
- (double)__EXT_NATIVE____regex_set_units:(double)units
{
    return __EXT_NATIVE____regex_set_units(units);
}
- (char*)__EXT_NATIVE____regex_results_list:(double)group
{
    return __EXT_NATIVE____regex_results_list(group);
}
- (char*)__EXT_NATIVE____regex_test_many:(double)re arg1:(char*)list arg2:(double)full
{
    return __EXT_NATIVE____regex_test_many(re, list, full);
}
@end

