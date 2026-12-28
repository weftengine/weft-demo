# Runs the game with the runtime built by tools/build-engine.sh (on Windows, from Git Bash or a developer prompt: engine\build.ps1 aot), from the game folder.
#   tools\run.ps1 --size 1920x1080     any option of Weft.Runtime --game
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $root 'engine/Bin/publish/runtime/Weft.Runtime.exe'
if (-not (Test-Path $exe)) { throw 'Build the engine first: cd engine; ./build.ps1 aot' }
if (-not (Test-Path (Join-Path $root 'game/imported/index.xml'))) { & (Join-Path $PSScriptRoot 'fetch-assets.ps1') }
& $exe --import (Join-Path $root 'game') # only what has changed, or what another version of the engine made
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& $exe --game (Join-Path $root 'game') @args
exit $LASTEXITCODE
