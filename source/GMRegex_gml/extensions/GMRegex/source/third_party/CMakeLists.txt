cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: PCRE2 10.50 (BSD-3-Clause with the PCRE2 exception), with the small patches listed in VERSION.txt.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the static
#    libraries they link. pcre2/gmregex_names.h gives every PCRE2 symbol a name of our own, so another extension's copy can't clash.
#  - 8-bit, Unicode, no JIT: the same engine on every platform.
# =============================================================================

enable_language(C) # extgen's project() enables only C++: without this, the .c files would be left out without a warning

add_library(ext_third_party INTERFACE)

set(RX_ROOT "${CMAKE_CURRENT_LIST_DIR}")
file(GLOB RX_FILES "${RX_ROOT}/pcre2/*.c")
add_library(tp_pcre2 OBJECT ${RX_FILES})
set_target_properties(tp_pcre2 PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden C_STANDARD 99)
target_include_directories(tp_pcre2 PRIVATE "${RX_ROOT}/pcre2")
target_compile_definitions(tp_pcre2 PRIVATE HAVE_CONFIG_H $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
if(MSVC)
  target_compile_options(tp_pcre2 PRIVATE /W0 /O2)
else()
  target_compile_options(tp_pcre2 PRIVATE -w -O2 "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=.")
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_pcre2>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${RX_ROOT}")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()
