$ErrorActionPreference = 'Stop'
$docs = $PSScriptRoot
$dotnet = (Get-Command dotnet.exe -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (!$dotnet) {
    $dotnet = Get-ChildItem 'D:/application/JetBrains Rider */lib/ReSharperHost/windows-x64/dotnet/dotnet.exe' | Select-Object -Last 1 -ExpandProperty FullName
}
if (!$dotnet) { throw 'Install .NET 8 runtime or newer.' }
$tool = "$docs/Tools/Luban/Luban.dll"
$conf = "$docs/Design/DataTables/luban.conf"
$stage = (New-Item -ItemType Directory -Force -Path "$docs/.cache/tables/$([guid]::NewGuid().ToString('N'))").FullName
foreach ($target in @('server','client')) {
    $format = if ($target -eq 'server') { 'java-json' } else { 'cs-simple-json' }
    & $dotnet --roll-forward Major $tool -t $target -c $format -d json --conf $conf -x "outputDataDir=$stage/$target/json" -x "outputCodeDir=$stage/$target/code"
    if ($LASTEXITCODE -ne 0) { throw "Luban failed for $target" }
}
Copy-Item -LiteralPath "$docs/Design/DataTables/excel" -Destination "$stage/server/excel" -Recurse
foreach ($expected in 'server/code/Tables.java','client/code/Tables.cs','server/json/item_tbitem.json','client/json/item_tbitem.json') {
    if (!(Test-Path -LiteralPath "$stage/$expected")) { throw "Missing $expected" }
}
# Publish only after both exports succeeded. Keep previous exports in the local cache.
$dest = Join-Path $docs 'Generated'
if (Test-Path -LiteralPath $dest) {
    if (!(Test-Path -LiteralPath "$dest/.game1-export")) { throw "Unmanaged folder: $dest" }
    Move-Item -LiteralPath $dest -Destination "$stage-previous"
}
Set-Content -LiteralPath "$stage/.game1-export" -Value 'Game1 Luban'
Move-Item -LiteralPath $stage -Destination $dest
Write-Host "Generated in $dest. Run SyncTables.ps1 to publish."
