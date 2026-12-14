#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMRecast.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMRecast/source/GMRecast_gml/extensions/GMRecast
ssh macmini "cd ~/Github && tar cf - GMRecast/docs GMRecast/source/GMRecast_gml/scripts/GMRecast_API GMRecast/source/GMRecast_gml/scripts/ExtensionCore_api \
  $E/GMRecast.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMRecast_native.h \
  \$(ls -d $E/libGMRecast.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
