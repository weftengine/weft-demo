#!/bin/sh
# Builds the engine's runtime (NativeAOT) from the engine/ submodule into engine/Bin/publish/runtime.
# Needs the .NET 10 SDK, CMake, Ninja, a C and C++ compiler, and Git LFS (see engine/Docs/getting-started/building.md).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
rid=$("$here/rid.sh")
cd "$root/engine"

case "$rid" in
  linux-x64) lfs='ThirdParty/*/lib/linux-x64/*' ;;
  win-x64) lfs='ThirdParty/*/lib/win-x64/*' ;;
  osx-arm64) lfs='ThirdParty/*/lib/osx-universal/*,ThirdParty/*/lib/osx-arm64/*' ;;
  osx-x64) lfs='ThirdParty/*/lib/osx-universal/*,ThirdParty/*/lib/osx-x64/*' ;;
esac
git lfs pull --include="$lfs"
cmake -S Native -B Bin/native-build -DCMAKE_BUILD_TYPE=Release
cmake --build Bin/native-build --config Release
./build.sh aot
