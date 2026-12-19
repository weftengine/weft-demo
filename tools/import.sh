#!/bin/sh
# Imports the game's assets (models, textures, the sky) into game/imported: only what changed. The first run takes several minutes (it encodes 72 textures).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
exe="$root/engine/Bin/publish/runtime/Weft.Runtime"
[ -x "$exe" ] || exe="$exe.exe"
[ -x "$exe" ] || { echo "Build the engine first: tools/build-engine.sh" >&2; exit 1; }
[ -f "$root/game/models/sponza/.fetched-ead2744c1d6840e94d88519d6931e2112a8fa85574571cf9f28dcc5ea04d1683" ] || "$here/fetch-assets.sh"
exec "$exe" --import "$root/game" "$@"
