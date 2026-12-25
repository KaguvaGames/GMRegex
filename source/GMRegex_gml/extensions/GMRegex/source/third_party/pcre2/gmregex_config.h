/* GMRegex: settings for our copy of PCRE2, included at the top of config.h (GMRegex patch).
 * - Names of our own: every symbol of this copy starts with gmrx_ or _gmrx_, so another extension with its own PCRE2
 *   can't clash with it in one program (iOS links every extension into the game).
 * - 8-bit code units (UTF-8, as GameMaker's strings), Unicode support, no JIT (not allowed on iOS, not in WebAssembly;
 *   the same engine everywhere gives the same results). */
#ifndef GMREGEX_CONFIG_H
#define GMREGEX_CONFIG_H
#include "gmregex_names.h"
#ifndef PCRE2_CODE_UNIT_WIDTH
#define PCRE2_CODE_UNIT_WIDTH 8
#endif
#ifndef PCRE2_STATIC
#define PCRE2_STATIC 1
#endif
#define SUPPORT_UNICODE 1
#define HAVE_STDINT_H 1
#define HAVE_INTTYPES_H 1
#define HAVE_LIMITS_H 1
#define HAVE_STDLIB_H 1
#define HAVE_STRING_H 1
#define HAVE_ASSERT_H 1
#endif
