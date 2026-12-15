$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/Tools/Build/GenerateTables.ps1"
& "$PSScriptRoot/Tools/Build/Maven.ps1" -pl :single-boot -am '-DskipTests' '-Dmaven.javadoc.skip=true' package
& "$PSScriptRoot/Tools/Build/GenerateProtocols.ps1"
Write-Host 'Game1 build and protocol export completed.'
