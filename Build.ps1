$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/Tools/Build/Paths.ps1"
& "$PSScriptRoot/GenerateTables.ps1"
& "$PSScriptRoot/SyncTables.ps1"
& "$server/GenerateProtocols.ps1"
Write-Host 'Game1 full build complete.'
