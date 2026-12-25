#!/bin/bash
# From the laptop: sends the C++ sources to the Mac and tests them there
cd "$(dirname "$0")/../.."; S="source/GMRegex_gml/extensions/GMRegex/source/src source/GMRegex_gml/extensions/GMRegex/source/third_party"
tar cf - tests $S | ssh macmini 'mkdir -p ~/Github/GMRegex && cd ~/Github/GMRegex && rm -rf '"$S"' && tar xf -' && ssh macmini "SAN=$SAN bash ~/tools/heavy.sh bash ~/Github/GMRegex/tests/run.sh $*"
