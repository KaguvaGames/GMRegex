#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMRegex.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMRegex/source/GMRegex_gml/extensions/GMRegex
ssh macmini "cd ~/Github && tar cf - GMRegex/docs GMRegex/source/GMRegex_gml/scripts/GMRegex_API GMRegex/source/GMRegex_gml/scripts/ExtensionCore_api \
  $E/GMRegex.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json \
  \$(ls -d $E/libGMRegex.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
