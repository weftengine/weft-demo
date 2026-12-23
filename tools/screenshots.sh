#!/bin/sh
# Renders the pictures of the README into docs/screenshots with the engine's runtime, headless, on Mesa's software rasterizer (lavapipe) unless WEFT_GPU names another GPU (a part of its
# name, `WEFT_GPU=nvidia`): no window and no GPU needed, only the imported game (tools/import.sh) and ImageMagick's `convert`. A picture takes several minutes on lavapipe, seconds on a GPU;
# each is a fresh player (an empty user folder) whose settings say what to show (`demo.view` puts the camera: x y z, then the point it looks at).
#   tools/screenshots.sh              all of them
#   tools/screenshots.sh night balls  only these
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
. "$here/runtime.sh"
[ -f "$root/game/imported/index.xml" ] || "$here/import.sh"
if command -v magick >/dev/null 2>&1; then convert() { magick "$@"; }; fi
command -v convert >/dev/null 2>&1 || { echo "ImageMagick is needed to make the JPEG files." >&2; exit 1; }
out="$root/docs/screenshots"
size=1280x720
gpu=${WEFT_GPU:-llvmpipe}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# shot <name> <frames> <settings...>: each setting is key=value. The frames are the game's own steps (1/60 s each), so 90 are a second and a half of the day.
shot() {
  name=$1
  frames=$2
  shift 2
  user="$work/$name"
  mkdir -p "$user"
  {
    echo '<settings version="1">'
    for setting in "$@"; do
      echo "  <value key=\"${setting%%=*}\">${setting#*=}</value>"
    done
    echo '</settings>'
  } > "$user/settings.xml"
  echo "== $name"
  "$exe" --game "$root/game" --user "$user" --headless --gpu "$gpu" --size "$size" --frames "$frames" --screenshot "$user/$name.png" > "$user/log.txt" 2>&1 \
    || { cat "$user/log.txt" >&2; exit 1; }
  mkdir -p "$out"
  convert "$user/$name.png" -quality 88 "$out/$name.jpg"
}

WANTED="$*"
want() {
  [ -z "$WANTED" ] && return 0
  for candidate in $WANTED; do
    [ "$candidate" = "$1" ] && return 0
  done
  return 1
}

want day && shot day 90 demo.start_hour=12 demo.start_time=26
want dusk && shot dusk 90 demo.start_hour=19.3 demo.start_time=12
want night && shot night 120 demo.start_hour=0 demo.start_time=12 demo.show_hud=false demo.show_help=false
want sky-map && shot sky-map 90 demo.start_hour=12 demo.start_time=40 demo.hdr_sky=true
want balls && shot balls 150 demo.start_hour=15 demo.start_time=8 demo.start_balls=14
want options && shot options 60 demo.start_hour=10 demo.start_time=3 demo.show_options=true
want neutral && shot neutral 120 demo.start_hour=0 demo.start_time=12 demo.show_hud=false demo.show_help=false demo.pbr_neutral=true
want flames && shot flames 120 demo.start_hour=0 demo.start_time=0 demo.show_hud=false demo.show_help=false demo.view="6.1 3.1 1.8 6.14 4 4.74"
want sparks && shot sparks 100 demo.start_hour=0 demo.start_time=0 demo.show_hud=false demo.show_help=false demo.start_balls=8 demo.view="0 1.7 3 0 0 0"
want walkers && shot walkers 240 demo.start_hour=15 demo.start_time=0 demo.show_hud=false demo.show_help=false demo.debug_navigation=true demo.view="-12.5 3.2 0 0 0.4 0"
want chain && shot chain 110 demo.start_hour=0 demo.start_time=0 demo.show_hud=false demo.show_help=false demo.start_balls=3 demo.view="-5 2.2 -0.5 0 3.5 -0.5"
echo "Pictures in $out"
