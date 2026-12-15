$ErrorActionPreference='Stop'
$docs = (Resolve-Path "$PSScriptRoot/../..").Path
$root = Split-Path $docs
$dotnet = (Get-Command dotnet.exe -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (!$dotnet) {
    $dotnet = Get-ChildItem 'D:/application/JetBrains Rider */lib/ReSharperHost/windows-x64/dotnet/dotnet.exe' | Select-Object -Last 1 -ExpandProperty FullName
}
if (!$dotnet) { throw 'Install .NET 8 runtime or newer.' }
$tool = "$docs/Tools/Luban/Luban.dll"
$conf = "$docs/Design/DataTables/luban.conf"
function Export-Tables($target, $format, $code, $data) {
    & $dotnet --roll-forward Major $tool -t $target -c $format -d json --conf $conf -x "outputDataDir=$data" -x "outputCodeDir=$code"
    if ($LASTEXITCODE -ne 0) { throw "Luban failed for $target" }
}
Export-Tables server java-json "$root/server/common/src/main/java/cfg" "$root/server/common/src/main/resources/json"
Export-Tables client cs-simple-json "$root/client/Assets/Generated/Config" "$root/client/Assets/Generated/Resources/Game1Tables"
# The archived tank application uses these spreadsheets via StorageContext.
$excel = "$root/server/common/src/main/resources/excel"
New-Item -ItemType Directory -Force -Path $excel | Out-Null
Copy-Item "$docs/Design/DataTables/excel/*.xlsx" -Destination $excel -Force
