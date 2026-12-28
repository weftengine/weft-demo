# Exports the game for Windows as a folder that runs on its own: tools\export.ps1 [out dir]   (default: out\win-x64)
# Cooked, and not encrypted unless $env:WEFT_PACK_KEY is set (64 hexadecimal digits). The credits and licences go next to the program (New Sponza is CC BY 4.0).
param([string] $Out = '')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Out) { $Out = Join-Path $root 'out/win-x64' }
$runtime = Join-Path $root 'engine/Bin/publish/runtime'
$exe = Join-Path $runtime 'Weft.Runtime.exe'
if (-not (Test-Path $exe)) { throw 'Build the engine first: cd engine; ./build.ps1 aot' }
if (-not (Test-Path (Join-Path $root 'game/imported/index.xml'))) { & (Join-Path $PSScriptRoot 'fetch-assets.ps1') }
& $exe --import (Join-Path $root 'game') # only what has changed, or what another version of the engine made
if ($LASTEXITCODE) { exit $LASTEXITCODE }
if (Test-Path $Out) { Remove-Item -Recurse -Force $Out }
& $exe --export (Join-Path $root 'game') $Out --target win-x64 --cooked --runtime $runtime
if ($LASTEXITCODE) { exit $LASTEXITCODE }
Copy-Item (Join-Path $root 'CREDITS.md'), (Join-Path $root 'LICENSE'), (Join-Path $root 'game/models/sponza/credits_license.txt') $Out
Write-Host "Exported to $Out"
