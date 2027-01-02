$root = Split-Path (Split-Path $PSScriptRoot)
$dll = Join-Path $root "bin\A29B_server.dll"
zig c++ -target x86_64-windows-gnu -shared -O2 -s -std=c++17 -Wall (Join-Path $PSScriptRoot "A29B_server.cpp") -o $dll -lkernel32 -lwinhttp
if ($LASTEXITCODE -ne 0) { throw "Compilation failed with exit code $LASTEXITCODE" }
Get-ChildItem (Split-Path $dll) -Filter "A29B_server.*" | Where-Object Extension -in ".lib", ".pdb" | Remove-Item
