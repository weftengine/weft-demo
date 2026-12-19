#!/bin/sh
# Runs the game with the runtime built by tools/build-engine.sh, from the game folder (a development run: it reloads scripts with --watch).
#   tools/run.sh                      fly through New Sponza
#   tools/run.sh --size 1920x1080     any option of Weft.Runtime --game
# The assets are fetched and imported the first time.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
exe="$root/engine/Bin/publish/runtime/Weft.Runtime"
[ -x "$exe" ] || exe="$exe.exe"
[ -x "$exe" ] || { echo "Build the engine first: tools/build-engine.sh" >&2; exit 1; }
[ -f "$root/game/imported/index.xml" ] || "$here/import.sh"
exec "$exe" --game "$root/game" --watch "$@"
