$docs = (Resolve-Path "$PSScriptRoot/../..").Path
$settings = "$docs/Paths.local.json"
if (!(Test-Path -LiteralPath $settings)) {
    if ($WhatIfPreference) {
        $settings = "$docs/Paths.example.json"
        Write-Host "Preview using defaults from $settings"
    } else {
        Copy-Item -LiteralPath "$docs/Paths.example.json" -Destination $settings
    }
}
$paths = Get-Content -Raw -Encoding UTF8 -LiteralPath $settings | ConvertFrom-Json
function Resolve-GameProject([string]$value, [string]$marker) {
    if ([string]::IsNullOrWhiteSpace($value)) { throw "Missing path in $settings" }
    if (![IO.Path]::IsPathRooted($value)) { $value = Join-Path $docs $value }
    $path = (Resolve-Path -LiteralPath $value).Path
    if (!(Test-Path -LiteralPath "$path/$marker" -PathType Leaf)) { throw "Not a Game1 project: $path" }
    return $path
}
$client = Resolve-GameProject $paths.client 'Assets/Game/Scenes/Bootstrap.unity'
$server = Resolve-GameProject $paths.server 'single-boot/src/main/java/com/game1/Game1Application.java'
