#!/bin/sh
# Downloads Intel's "New Sponza" (CC BY 4.0) and unpacks the files the demo uses into game/models/sponza.
#
#   tools/fetch-assets.sh            download (if needed), verify the checksum, extract
#   WEFT_DEMO_CACHE=<dir>            where the 3.9 GB zip is kept (default: ~/.cache/weft-demo; CI caches the extracted folder instead)
#   WEFT_DEMO_ZIP=<file>             use this zip and never download (offline use)
#
# The assets are never committed (see README.md, "Credits"). Needs: curl, unzip, sha256sum or shasum.
set -eu

URL="https://cdrdv2.intel.com/v1/dl/getContent/830833?fileName=main1_sponza.zip"
SHA256="ead2744c1d6840e94d88519d6931e2112a8fa85574571cf9f28dcc5ea04d1683"
SIZE=3866607332

here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
dest="$root/game/models/sponza"
marker="$dest/.fetched-$SHA256"
cache="${WEFT_DEMO_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/weft-demo}"
zip="${WEFT_DEMO_ZIP:-$cache/downloads/main1_sponza.zip}"

if [ -f "$marker" ]; then
  echo "New Sponza is already in $dest"
  exit 0
fi

sha() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

if [ -z "${WEFT_DEMO_ZIP:-}" ] && { [ ! -f "$zip" ] || [ "$(wc -c < "$zip" | tr -d ' ')" != "$SIZE" ]; }; then
  mkdir -p "$(dirname "$zip")"
  echo "Downloading New Sponza (3.9 GB) to $zip"
  curl --fail --location --retry 5 --retry-delay 10 --continue-at - --output "$zip" "$URL"
fi

echo "Checking the checksum of $zip"
actual=$(sha "$zip")
if [ "$actual" != "$SHA256" ]; then
  echo "The checksum is $actual, expected $SHA256: delete $zip and try again." >&2
  exit 1
fi

tmp="$dest/.extract"
rm -rf "$tmp"
mkdir -p "$tmp"
echo "Extracting the glTF, its buffer and its textures (2.1 GB)"
# The list is the files the glTF refers to, its licence, and the sky picture: not the 3ds Max, FBX and USD copies (6 GB).
list=$(sed 's#^#main1_sponza/#' "$here/sponza-files.txt")
# shellcheck disable=SC2086
unzip -q -o "$zip" -d "$tmp" $list
cp -R "$tmp/main1_sponza/." "$dest/"
rm -rf "$tmp"
: > "$marker"
echo "Done: $dest"
