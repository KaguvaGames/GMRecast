#!/bin/bash
# Builds libGMRecast.so on the Ubuntu VM (ssh ubuntuvm) in its 22.04 area, so it also loads on 22.04, and copies it
# back into the extension folder. Then: bash $GM_LINUX source/GMRecast_gml/GMRecast.yyp gmrecast
#                                       ssh ubuntuvm 'lxrun gmrecast GMRECAST_AUTOTEST=1'
set -e
cd "$(dirname "$0")/.."
E=source/GMRecast_gml/extensions/GMRecast
tar cf - --exclude=out $E/source | ssh -o BatchMode=yes ubuntuvm 'mkdir -p ~/Github/GMRecast && tar xf - -C ~/Github/GMRecast'
ssh -o BatchMode=yes ubuntuvm "cd ~/Github/GMRecast/$E/source && jammy cmake --preset linux-clang-x64-release </dev/null 2>&1 | tail -4 \
  && jammy cmake --build --preset linux-clang-x64-release -j2 </dev/null 2>&1 | grep -E 'error|warning|FAILED|Linking' ; ls -l ../*.so"
scp -q "ubuntuvm:Github/GMRecast/$E/libGMRecast.so" $E/
ls -l $E/libGMRecast.so
