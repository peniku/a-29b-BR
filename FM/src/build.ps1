# Build script for A29B_EFM.dll (x64 Windows DLL for DCS World 2.9.x)
# Usage: .\FM\src\build.ps1

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$srcFile  = Join-Path $PSScriptRoot "A29B_EFM.cpp"
$outDll   = Join-Path $repoRoot "bin\A29B_EFM.dll"

# Locate DCS World API include directory
$dcsApiInclude = "Y:\DCS World\API\include"
if (-not (Test-Path $dcsApiInclude)) {
    $regPath = (Get-ItemProperty "HKCU:\Software\Eagle Dynamics\DCS World" -ErrorAction SilentlyContinue).Path
    if ($regPath) {
        $dcsApiInclude = Join-Path $regPath "API\include"
    }
}
if (-not (Test-Path $dcsApiInclude)) {
    throw "DCS World API\include not found. Set `$dcsApiInclude manually."
}

# Locate zig compiler
$zig = Get-Command zig -ErrorAction SilentlyContinue
if (-not $zig) {
    $wingetZig = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter "zig.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($wingetZig) { $zig = $wingetZig.FullName }
} else {
    $zig = $zig.Source
}
if (-not $zig) {
    throw "zig.exe not found. Install via: winget install --id zig.zig"
}

Write-Host "Building $outDll using $zig ..."
& $zig c++ `
    -target x86_64-windows-gnu `
    -shared -O2 -std=c++17 `
    -I "$dcsApiInclude" `
    "$srcFile" `
    -o "$outDll" `
    -lkernel32 -luser32

if ($LASTEXITCODE -ne 0) {
    throw "Compilation failed with exit code $LASTEXITCODE"
}

Get-Item $outDll | Select-Object FullName, Length, LastWriteTime
Write-Host "Build succeeded!"
