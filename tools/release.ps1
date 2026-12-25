param(
    [string]$KeyDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Arma 3 Signing Keys\Betterest_Inventory'),
    [string]$Signer = 'D:\SteamLibrary\steamapps\common\Arma 3 Tools\DSSignFile\DSSignFile.exe'
)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$private = Get-Item -LiteralPath (Join-Path $KeyDirectory 'Betterest_Inventory.biprivatekey')
$public = Get-Item -LiteralPath (Join-Path $KeyDirectory 'Betterest_Inventory.bikey')
if ((Get-FileHash $public.FullName).Hash -ne 'AF250019F972103BF5EA8D8CE483EACA2EE748E7F92FB3918C90881DDB517AC6') {
    throw 'Unexpected public key. Check the signing key directory.'
}
$version = hemtt value project.version.short
if ($LASTEXITCODE -or $version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid project version' }
hemtt release --no-color
if ($LASTEXITCODE) { throw 'HEMTT release failed' }

$release = Get-Item .hemttout/release
$pbos = @(Get-ChildItem .hemttout/release/addons/*.pbo)
if ($pbos.Count -ne 1) { throw 'Unexpected PBO count' }
New-Item -ItemType Directory -Force .hemttout/release/keys | Out-Null
Copy-Item -LiteralPath $public.FullName -Destination .hemttout/release/keys/
foreach ($pbo in $pbos) {
    & $Signer $private.FullName $pbo.FullName
    if ($LASTEXITCODE) { throw "Signing failed for $pbo" }
    hemtt utils verify $pbo.FullName $public.FullName
    if ($LASTEXITCODE) { throw "Signature verification failed for $pbo" }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
New-Item -ItemType Directory -Force releases | Out-Null
$temp = Join-Path $release.Parent.FullName "verified-$([guid]::NewGuid()).zip"
$zip = [IO.Compression.ZipFile]::Open($temp, 'Create')
try {
    foreach ($file in Get-ChildItem $release.FullName -Recurse -File -Force) {
        $path = $file.FullName.Substring($release.FullName.Length + 1).Replace('\','/')
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, "@betterest_inv/$path") | Out-Null
    }
} finally {
    $zip.Dispose()
}
Move-Item -LiteralPath $temp -Destination "releases/betterest_inv-$version.zip" -Force
Get-FileHash "releases/betterest_inv-$version.zip"
