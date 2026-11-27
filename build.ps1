# Builds LIADS Map Reveal and packages the ready-to-install release zip into dist\.
#
# Requirements: .NET SDK 8+ and a copy of the game (for its Managed DLLs).
# Usage:
#   .\build.ps1
#   .\build.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Lovers in a Dangerous Spacetime"
param(
    [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Lovers in a Dangerous Spacetime'
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$version = '1.0.0'

# BepInEx 5 x86 (the game is 32-bit). Downloaded once, checked against a pinned hash.
$bepVersion = '5.4.23.6'
$bepUrl = "https://github.com/BepInEx/BepInEx/releases/download/v$bepVersion/BepInEx_win_x86_$bepVersion.zip"
$bepSha256 = 'A4024DAFACA5D3784097E34B3C2921415030C0B461E52F30053ED8914BE9622D'
$cache = Join-Path $root '.cache'
$bepZip = Join-Path $cache "BepInEx_win_x86_$bepVersion.zip"
$bepDir = Join-Path $cache "BepInEx_win_x86_$bepVersion"

$managed = Join-Path $GameDir 'LoversInADangerousSpacetime_Data\Managed'
if (-not (Test-Path (Join-Path $managed 'Assembly-CSharp.dll'))) {
    throw "Game not found at '$GameDir'. Pass -GameDir with your install folder."
}

New-Item -ItemType Directory -Force $cache | Out-Null
if (-not (Test-Path $bepZip)) {
    Write-Host "Downloading BepInEx $bepVersion..."
    Invoke-WebRequest $bepUrl -OutFile $bepZip -UseBasicParsing
}
if ((Get-FileHash $bepZip -Algorithm SHA256).Hash -ne $bepSha256) {
    Remove-Item $bepZip -Force
    throw "BepInEx zip hash mismatch. Deleted it; run the build again."
}
if (-not (Test-Path $bepDir)) { Expand-Archive $bepZip -DestinationPath $bepDir }

Write-Host 'Building plugin...'
dotnet build (Join-Path $root 'src\LIADS.MapReveal.csproj') -c Release `
    "-p:GameManagedDir=$managed" "-p:BepInExCoreDir=$bepDir\BepInEx\core" -o (Join-Path $root 'src\bin\out')
if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }

Write-Host 'Packaging...'
$stage = Join-Path $root 'dist\stage'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force $stage | Out-Null

# 1. Stock BepInEx (winhttp.dll, doorstop_config.ini, .doorstop_version, BepInEx\core)
Copy-Item (Join-Path $bepDir '*') $stage -Recurse -Force
Remove-Item (Join-Path $stage 'changelog.txt') -ErrorAction SilentlyContinue
# 2. Our files: fixed BepInEx.cfg (entrypoint = GameManager.Awake), plugin, launchers, readme, licenses
Copy-Item (Join-Path $root 'package\*') $stage -Recurse -Force
New-Item -ItemType Directory -Force (Join-Path $stage 'BepInEx\plugins') | Out-Null
Copy-Item (Join-Path $root 'src\bin\out\LIADS.MapReveal.dll') (Join-Path $stage 'BepInEx\plugins\')
Copy-Item (Join-Path $root 'launchers\*.bat') $stage
Copy-Item (Join-Path $root 'README.md') (Join-Path $stage 'LIADS-MapReveal-README.md')
$lic = New-Item -ItemType Directory -Force (Join-Path $stage 'LIADS-MapReveal-licenses')
Copy-Item (Join-Path $root 'LICENSE') (Join-Path $lic 'LIADS-MapReveal-LICENSE.txt')
Copy-Item (Join-Path $root 'THIRD-PARTY-NOTICES.md') $lic
Copy-Item (Join-Path $root 'third-party-licenses\*') $lic

$zip = Join-Path $root "dist\LIADS-MapReveal-v$version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
# Write entries by hand: Windows PowerShell's Compress-Archive/CreateFromDirectory use '\' in entry names,
# which non-Windows unzip tools mishandle. This also includes dot-files such as .doorstop_version.
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::Open($zip, [IO.Compression.ZipArchiveMode]::Create)
try {
    Get-ChildItem $stage -Recurse -File -Force | ForEach-Object {
        $name = $_.FullName.Substring($stage.Length + 1).Replace('\', '/')
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $_.FullName, $name, [IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
} finally { $archive.Dispose() }

Remove-Item $stage -Recurse -Force
Write-Host "Done: $zip"
Write-Host ("SHA256: " + (Get-FileHash $zip -Algorithm SHA256).Hash)
