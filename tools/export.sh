#!/bin/sh
# Exports the game as a folder that runs on its own: tools/export.sh [rid] [out dir]
#   rid       linux-x64, win-x64, osx-arm64 or osx-x64 (default: this machine). The runtime of that platform must have been built (tools/build-engine.sh on that
#             operating system) and, for another platform than this machine's, be given with WEFT_RUNTIME=<dir of its Bin/publish/runtime>.
#   out dir   default: out/<rid>
# The export is cooked (textures in the GPU's form) and not encrypted, unless WEFT_PACK_KEY is set (64 hexadecimal digits: the pack is encrypted with it).
# The credits and licences go next to the program: New Sponza is CC BY 4.0 and must be credited wherever it goes.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
rid=${1:-$("$here/rid.sh")}
out=${2:-$root/out/$rid}
runtime=${WEFT_RUNTIME:-$root/engine/Bin/publish/runtime}
exe="$runtime/Weft.Runtime"
[ -x "$exe" ] || exe="$runtime/Weft.Runtime.exe"
[ -x "$exe" ] || { echo "Build the engine first: tools/build-engine.sh" >&2; exit 1; }
[ -f "$root/game/imported/index.xml" ] || "$here/import.sh"
rm -rf "$out"
"$exe" --export "$root/game" "$out" --target "$rid" --cooked --runtime "$runtime"
cp "$root/CREDITS.md" "$root/LICENSE" "$root/game/models/sponza/credits_license.txt" "$out/"
echo "Exported to $out"
