// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMRegexInternal : NSObject
- (char*)__EXT_NATIVE__regex_get_version;
- (char*)__EXT_NATIVE__regex_library_version;
- (double)__EXT_NATIVE__regex_is_ready;
- (double)__EXT_NATIVE__regex_last_error_code;
- (char*)__EXT_NATIVE__regex_last_error;
- (double)__EXT_NATIVE__regex_last_error_offset;
- (double)__EXT_NATIVE__regex_set_limits:(double)match_limit arg1:(double)depth_limit arg2:(double)heap_limit_kb;
- (double)__EXT_NATIVE__regex_get_match_limit;
- (double)__EXT_NATIVE__regex_get_depth_limit;
- (double)__EXT_NATIVE__regex_get_heap_limit;
- (double)__EXT_NATIVE__regex_count;
- (double)__EXT_NATIVE__regex_free_all;
- (double)__EXT_NATIVE____regex_compile:(char*)pattern arg1:(double)flags;
- (double)__EXT_NATIVE__regex_free:(double)re;
- (double)__EXT_NATIVE__regex_exists:(double)re;
- (char*)__EXT_NATIVE__regex_get_pattern:(double)re;
- (double)__EXT_NATIVE__regex_get_flags:(double)re;
- (double)__EXT_NATIVE__regex_group_count:(double)re;
- (char*)__EXT_NATIVE__regex_group_name:(double)re arg1:(double)group;
- (double)__EXT_NATIVE__regex_group_index:(double)re arg1:(char*)name;
- (double)__EXT_NATIVE____regex_test:(double)re arg1:(char*)text arg2:(double)start;
- (double)__EXT_NATIVE____regex_test_full:(double)re arg1:(char*)text;
- (double)__EXT_NATIVE____regex_exec:(double)re arg1:(char*)text arg2:(double)start arg3:(double)max;
- (double)__EXT_NATIVE__regex_result_count;
- (double)__EXT_NATIVE__regex_result_groups;
- (double)__EXT_NATIVE__regex_result_start:(double)index arg1:(double)group;
- (double)__EXT_NATIVE__regex_result_length:(double)index arg1:(double)group;
- (char*)__EXT_NATIVE__regex_result_text:(double)index arg1:(double)group;
- (char*)__EXT_NATIVE__regex_result_named:(double)index arg1:(char*)name;
- (char*)__EXT_NATIVE__regex_result_before:(double)index;
- (char*)__EXT_NATIVE____regex_replace:(double)re arg1:(char*)text arg2:(char*)replacement arg3:(double)max;
- (double)__EXT_NATIVE__regex_replace_count;
- (double)__EXT_NATIVE____regex_split:(double)re arg1:(char*)text arg2:(double)max;
- (char*)__EXT_NATIVE__regex_escape:(char*)text;
- (double)__EXT_NATIVE____regex_set_units:(double)units;
- (char*)__EXT_NATIVE____regex_results_list:(double)group;
- (char*)__EXT_NATIVE____regex_test_many:(double)re arg1:(char*)list arg2:(double)full;
@end

