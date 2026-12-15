param([string]$EditorData = 'C:/Program Files/Unity/Hub/Editor/2021.3.15f1/Editor/Data', [switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/Tools/Build/Paths.ps1"
if (!$SkipBuild) { & "$PSScriptRoot/Build.ps1" }
& "$PSScriptRoot/Tools/Build/CompileClient.ps1" -EditorData $EditorData
$mono = "$EditorData/MonoBleedingEdge/bin/mono.exe"
$jar = (Resolve-Path "$server/single-boot/target/single-boot-1.0.jar").Path
$tables = (Resolve-Path "$client/Assets/Generated/Resources/Game1Tables").Path
$testDir = New-Item -ItemType Directory -Path "$PSScriptRoot/.cache/tests/$([guid]::NewGuid().ToString('N'))" -Force
foreach ($phase in @('write','restart')) {
    $probe = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0)
    $probe.Start()
    $port = $probe.LocalEndpoint.Port
    $probe.Stop()
    $stdout = "$testDir/$phase.out"
    $stderr = "$testDir/$phase.err"
    $process = Start-Process -FilePath (Get-Command java.exe).Source -WindowStyle Hidden -PassThru -WorkingDirectory $testDir.FullName -ArgumentList @("-Dgame1.port=$port",'-Dgame1.data=players.json','-jar',('"' + $jar + '"')) -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    try {
        $deadline = (Get-Date).AddSeconds(45)
        while (!(Select-String -LiteralPath $stdout -Pattern "GAME1_READY 127.0.0.1:$port" -SimpleMatch -Quiet)) {
            if ($process.HasExited -or (Get-Date) -gt $deadline) {
                Get-Content -LiteralPath $stderr -Tail 20
                throw "Test server startup failed. See $testDir"
            }
            Start-Sleep -Milliseconds 250
        }
        & $mono "$PSScriptRoot/.cache/mono/Smoke.exe" $tables $port $phase
        if ($LASTEXITCODE -ne 0) { throw "Smoke test failed. See $testDir" }
    } finally {
        if (!$process.HasExited) { $process.Kill(); $process.WaitForExit() }
        $process.Dispose()
    }
}
Write-Host "PASS  Game1 TCP and restart tests. Logs in $testDir"
