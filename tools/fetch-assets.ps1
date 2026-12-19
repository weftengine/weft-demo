# Downloads Intel's "New Sponza" (CC BY 4.0) and unpacks the files the demo uses into game\models\sponza.
#
#   tools\fetch-assets.ps1           download (if needed), verify the checksum, extract
#   $env:WEFT_DEMO_CACHE = <dir>     where the 3.9 GB zip is kept (default: %LOCALAPPDATA%\weft-demo; CI caches the extracted folder instead)
#   $env:WEFT_DEMO_ZIP = <file>      use this zip and never download (offline use)
#
# The assets are never committed (see README.md, "Credits").
$ErrorActionPreference = 'Stop'

$Url = 'https://cdrdv2.intel.com/v1/dl/getContent/830833?fileName=main1_sponza.zip'
$Sha256 = 'ead2744c1d6840e94d88519d6931e2112a8fa85574571cf9f28dcc5ea04d1683'
$Size = 3866607332

$root = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $root 'game/models/sponza'
$marker = Join-Path $dest ".fetched-$Sha256"
$cache = if ($env:WEFT_DEMO_CACHE) { $env:WEFT_DEMO_CACHE } else { Join-Path $env:LOCALAPPDATA 'weft-demo' }
$zip = if ($env:WEFT_DEMO_ZIP) { $env:WEFT_DEMO_ZIP } else { Join-Path $cache 'downloads/main1_sponza.zip' }

New-Item -ItemType Directory -Force -Path $dest | Out-Null
if (Test-Path $marker) {
    Write-Host "New Sponza is already in $dest"
    exit 0
}

if (-not $env:WEFT_DEMO_ZIP -and (-not (Test-Path $zip) -or (Get-Item $zip).Length -ne $Size)) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $zip) | Out-Null
    Write-Host "Downloading New Sponza (3.9 GB) to $zip"
    # curl.exe ships with Windows 10 and later; unlike Invoke-WebRequest it resumes and does not hold the file in memory.
    & curl.exe --fail --location --retry 5 --retry-delay 10 --continue-at - --output $zip $Url
    if ($LASTEXITCODE -ne 0) { throw 'The download failed.' }
}

Write-Host "Checking the checksum of $zip"
$actual = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLowerInvariant()
if ($actual -ne $Sha256) { throw "The checksum is $actual, expected $Sha256: delete $zip and try again." }

Write-Host 'Extracting the glTF, its buffer and its textures (2.1 GB)'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$wanted = @{}
Get-Content (Join-Path $PSScriptRoot 'sponza-files.txt') | Where-Object { $_ } | ForEach-Object { $wanted["main1_sponza/$_"] = $true }
$archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
try {
    foreach ($entry in $archive.Entries) {
        if (-not $wanted.ContainsKey($entry.FullName)) { continue }
        $target = Join-Path $dest $entry.FullName.Substring('main1_sponza/'.Length)
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
    }
}
finally { $archive.Dispose() }
New-Item -ItemType File -Force -Path $marker | Out-Null
Write-Host "Done: $dest"
