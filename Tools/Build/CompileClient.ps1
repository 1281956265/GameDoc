param([string]$EditorData = 'C:/Program Files/Unity/Hub/Editor/2021.3.15f1/Editor/Data')
$ErrorActionPreference = 'Stop'
$docs = (Resolve-Path "$PSScriptRoot/../..").Path
. "$PSScriptRoot/Paths.ps1"
$out = "$docs/.cache/mono"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$mono = "$EditorData/MonoBleedingEdge/bin/mono.exe"
$csc = "$EditorData/MonoBleedingEdge/lib/mono/4.5/csc.exe"
$json = "$env:LOCALAPPDATA/Unity/cache/packages/packages.unity.com/com.unity.nuget.newtonsoft-json@3.0.2/Runtime/Newtonsoft.Json.dll"
if (!(Test-Path $json)) { $json = "$EditorData/Managed/Newtonsoft.Json.dll" }
Copy-Item -LiteralPath $json -Destination $out -Force
$uiDll = "$client/Library/ScriptAssemblies/UnityEngine.UI.dll"
if (!(Test-Path $uiDll)) { throw 'Open the Game1 client once in Unity Hub to import the built-in UGUI package.' }
$framework = @((Get-ChildItem "$client/Assets/Framework" -Recurse -Filter *.cs).FullName)
& $mono $csc /nologo /langversion:9 /target:library "/out:$out/Game1.Framework.dll" @framework
if ($LASTEXITCODE) { throw 'Framework must compile without game or Unity dependencies.' }
$src = @((Get-ChildItem "$client/Assets/Generated","$client/Assets/Game" -Recurse -Filter *.cs | Where-Object { !$_.FullName.StartsWith("$client\Assets\Game\UI\") -and $_.Name -ne 'GameBootstrap.cs' }).FullName)
$game = @((Get-ChildItem "$client/Assets/Game/UI","$client/Assets/Editor" -Recurse -Filter *.cs).FullName) + "$client/Assets/Game/Core/GameBootstrap.cs"
$refs = @('CoreModule','IMGUIModule','TextRenderingModule','InputLegacyModule','UIModule','ImageConversionModule','PhysicsModule','Physics2DModule') | ForEach-Object { "/r:$EditorData/Managed/UnityEngine/UnityEngine.$_.dll" }
& $mono $csc /nologo "/r:$EditorData/MonoBleedingEdge/lib/mono/4.5/Facades/netstandard.dll" /langversion:9 /target:library "/out:$out/Client.dll" "/r:$EditorData/Managed/UnityEngine/UnityEditor.CoreModule.dll" "/r:$uiDll" "/r:$json" "/r:$out/Game1.Framework.dll" @refs @src @game
if ($LASTEXITCODE) { throw 'Client compile failed.' }
$tests = @((Get-ChildItem "$client/Tests" -Filter '*.cs').FullName)
& $mono $csc /nologo "/r:$EditorData/MonoBleedingEdge/lib/mono/4.5/Facades/netstandard.dll" /langversion:9 "/out:$out/Smoke.exe" "/r:$json" "/r:$out/Game1.Framework.dll" @src @tests
if ($LASTEXITCODE) { throw 'Smoke compile failed.' }
