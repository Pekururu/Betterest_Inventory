param([switch]$Release)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if ($Release) {
    hemtt release --no-color
    if ($LASTEXITCODE) { throw 'HEMTT release failed' }
    $key = Get-ChildItem .hemttout/release/keys/*.bikey
    if ($key.Count -ne 1) { throw 'Expected one release public key' }
    hemtt utils verify .hemttout/release/addons/betterest_inv_main.pbo $key.FullName
    if ($LASTEXITCODE) { throw 'Release signature verification failed' }
    return
}

hemtt build --no-color
if ($LASTEXITCODE) { throw 'HEMTT build failed' }
New-Item -ItemType Directory -Force '@Betterest_Inventory' | Out-Null
Copy-Item .hemttout/build/* '@Betterest_Inventory/' -Recurse -Force
