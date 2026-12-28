#!/bin/sh
# Runs the game with the runtime built by tools/build-engine.sh, from the game folder (a development run: it reloads scripts with --watch).
#   tools/run.sh                      fly through New Sponza
#   tools/run.sh --size 1920x1080     any option of Weft.Runtime --game
# The assets are fetched the first time, and imported when they or the engine have changed (nothing to do takes a moment).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
. "$here/runtime.sh"
"$here/import.sh"
exec "$exe" --game "$root/game" --watch "$@"
