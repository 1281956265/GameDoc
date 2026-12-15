$ErrorActionPreference='Stop'
$root = (Resolve-Path "$PSScriptRoot/../../..").Path
Push-Location "$root/server/single-boot"
try {
    & java -jar target/single-boot-1.0.jar --generate
    if ($LASTEXITCODE -ne 0) { throw 'Protocol generation failed.' }
    $source = 'target/game1-generated/zfoocs'
    if (!(Test-Path "$source/ProtocolManager.cs")) { throw 'Missing protocol output.' }
    $out = "$root/client/Assets/Generated/Protocol"
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    Copy-Item "$source/*" -Destination $out -Recurse -Force
} finally { Pop-Location }
