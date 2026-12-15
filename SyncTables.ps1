[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Tools/Build/Paths.ps1"
$base = "$docs/Generated"
if (!(Test-Path "$base/.game1-export")) { throw 'Run GenerateTables.ps1 first.' }
$plans = @(
    @{ From='server/code'; To="$server/common/src/main/java/cfg"; Filter='*.java' }
    @{ From='server/json'; To="$server/common/src/main/resources/json"; Filter='*.json' }
    @{ From='server/excel'; To="$server/common/src/main/resources/excel"; Filter='*.xlsx' }
    @{ From='client/code'; To="$client/Assets/Generated/Config"; Filter='*.cs' }
    @{ From='client/json'; To="$client/Assets/Generated/Resources/Game1Tables"; Filter='*.json' }
)
$changes = foreach ($plan in $plans) {
    $source = (Resolve-Path -LiteralPath "$base/$($plan.From)").Path
    $inputs = @(Get-ChildItem -LiteralPath $source -Filter $plan.Filter -Recurse -File)
    if (!$inputs.Count) { throw "Empty source: $source" }
    foreach ($file in $inputs) {
        $path = $plan.To + $file.FullName.Substring($source.Length)
        if ((Test-Path -LiteralPath $path) -and (Get-FileHash -LiteralPath $path).Hash -eq (Get-FileHash -LiteralPath $file.FullName).Hash) { continue }
        [pscustomobject]@{ From = $file.FullName; To = $path }
    }
    if (Test-Path -LiteralPath $plan.To) {
        $dir = (Resolve-Path -LiteralPath $plan.To).Path
        foreach ($old in Get-ChildItem -LiteralPath $dir -Filter $plan.Filter -File -Recurse) {
            if (!(Test-Path -LiteralPath ($source + $old.FullName.Substring($dir.Length)))) {
                Write-Warning "Extra file retained for review: $($old.FullName)"
            }
        }
    }
}
foreach ($change in $changes) {
    if ($PSCmdlet.ShouldProcess($change.To, 'Sync generated table')) {
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($change.To)) | Out-Null
        Copy-Item -LiteralPath $change.From -Destination $change.To -Force
    }
}
Write-Host "Table differences: $(@($changes).Count). Client: $client. Server: $server."
