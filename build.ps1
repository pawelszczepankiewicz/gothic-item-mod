# Builds ItemHighlight for Gothic II NotR (G2A), packs it into a VDF and prepares the Workshop content folder.
#   .\build.ps1            -> Release build + workshop\content\Data\ItemHighlight.vdf
#   .\build.ps1 -Install   -> additionally copies the VDF into the game's Data folder for testing
param(
    [string] $Preset = 'G2A-Release',
    [switch] $Install,
    [string] $GameDir = 'E:\SteamLibrary\steamapps\common\Gothic II'
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

# Load the MSVC x86 environment (cl.exe, cmake, ninja from VS Build Tools)
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vs) { throw 'Visual Studio C++ Build Tools not found.' }
$env:Path = "$(Split-Path $vswhere);$env:Path"
$envDump = cmd /c "`"$vs\VC\Auxiliary\Build\vcvarsall.bat`" x86 >nul && set"
foreach ($line in $envDump) { if ($line -match '^([^=]+)=(.*)$') { Set-Item "env:$($Matches[1])" $Matches[2] } }

$ErrorActionPreference = 'Continue'   # cmake prints warnings to stderr
cmake --preset $Preset
if ($LASTEXITCODE) { throw 'CMake configure failed' }
cmake --build --preset $Preset
if ($LASTEXITCODE) { throw 'Build failed' }

$dll = "out\build\$Preset\ItemHighlight.dll"
$vdf = "workshop\content\Data\ItemHighlight.vdf"
& "$PSScriptRoot\tools\Pack-Vdf.ps1" -Files "menu\ItemHighlight.d", $dll -Output $vdf

if ($Install) {
    Copy-Item $vdf "$GameDir\Data\ItemHighlight.vdf" -Force
    Write-Host "Installed to $GameDir\Data\ItemHighlight.vdf"
}
