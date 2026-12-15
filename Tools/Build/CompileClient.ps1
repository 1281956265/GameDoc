param([string]$EditorData = 'C:/Program Files/Unity/Hub/Editor/2021.3.15f1/Editor/Data')
$ErrorActionPreference = 'Stop'
$docs = (Resolve-Path "$PSScriptRoot/../..").Path
$client = (Resolve-Path "$docs/../client").Path
$out = "$docs/.cache/mono"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$mono = "$EditorData/MonoBleedingEdge/bin/mono.exe"
$csc = "$EditorData/MonoBleedingEdge/lib/mono/4.5/csc.exe"
$json = "$env:LOCALAPPDATA/Unity/cache/packages/packages.unity.com/com.unity.nuget.newtonsoft-json@3.0.2/Runtime/Newtonsoft.Json.dll"
if (!(Test-Path $json)) { $json = "$EditorData/Managed/Newtonsoft.Json.dll" }
Copy-Item -LiteralPath $json -Destination $out -Force
$src = (Get-ChildItem "$client/Assets/Framework","$client/Assets/Generated" -Recurse -Filter *.cs).FullName
$game = @((Get-ChildItem "$client/Assets/Game","$client/Assets/Editor" -Recurse -Filter *.cs).FullName)
$refs = @('CoreModule','IMGUIModule','TextRenderingModule','InputLegacyModule') | ForEach-Object { "/r:$EditorData/Managed/UnityEngine/UnityEngine.$_.dll" }
& $mono $csc /nologo "/r:$EditorData/MonoBleedingEdge/lib/mono/4.5/Facades/netstandard.dll" /langversion:9 /target:library "/out:$out/Client.dll" "/r:$EditorData/Managed/UnityEngine/UnityEditor.CoreModule.dll" "/r:$json" @refs @src @game
if ($LASTEXITCODE) { throw 'Client compile failed.' }
& $mono $csc /nologo "/r:$EditorData/MonoBleedingEdge/lib/mono/4.5/Facades/netstandard.dll" /langversion:9 "/out:$out/Smoke.exe" "/r:$json" @src "$client/Tests/Smoke.cs"
if ($LASTEXITCODE) { throw 'Smoke compile failed.' }
