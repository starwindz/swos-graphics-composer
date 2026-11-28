# Downloads the prebuilt dependencies into <repo>\third_party:
#   slint\  - Slint C++ SDK (MSVC x64)
#   SDL3\   - SDL3 development package (VC)
#
#   powershell -ExecutionPolicy Bypass -File src\scripts\fetch_deps.ps1
param(
    [string]$SlintVersion = "1.17.1",
    [string]$Sdl3Version  = "3.4.20"
)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$root  = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$third = Join-Path $root "third_party"
$tmp   = Join-Path $env:TEMP "swosgc-deps"
New-Item -ItemType Directory -Force -Path $third, $tmp | Out-Null

$slint = Join-Path $third "slint"
if (-not (Test-Path (Join-Path $slint "lib\cmake\Slint\SlintConfig.cmake"))) {
    $name = "Slint-cpp-$SlintVersion-win64-MSVC-AMD64.exe"
    $exe  = Join-Path $tmp $name
    Write-Host "Fetching $name"
    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/slint-ui/slint/releases/download/v$SlintVersion/$name" -OutFile $exe
    # The release is an NSIS installer that asks for administrator rights. It
    # only copies files, so unpack it with 7-Zip instead of running it.
    $sevenZip = @(
        (Join-Path $env:ProgramFiles "7-Zip\7z.exe"),
        (Join-Path $root "sprite-analysis\tools\7z\7z.exe")
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $sevenZip) { throw "7-Zip is required to unpack the Slint SDK." }
    & $sevenZip x $exe "-o$slint" -y -bso0 -bsp0
    if ($LASTEXITCODE -ne 0) { throw "Unpacking the Slint SDK failed." }
}

$sdl = Join-Path $third "SDL3"
if (-not (Test-Path (Join-Path $sdl "cmake"))) {
    $name = "SDL3-devel-$Sdl3Version-VC.zip"
    $zip  = Join-Path $tmp $name
    Write-Host "Fetching $name"
    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/libsdl-org/SDL/releases/download/release-$Sdl3Version/$name" -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    if (Test-Path $sdl) { Remove-Item -Recurse -Force $sdl }
    Move-Item (Join-Path $tmp "SDL3-$Sdl3Version") $sdl
}
Write-Host "Dependencies are ready in $third"
