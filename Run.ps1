param([switch]$Background, [switch]$Stop)
$ErrorActionPreference = 'Stop'
$runDir = (New-Item -ItemType Directory -Force -Path "$PSScriptRoot/.run").FullName
$record = "$runDir/server.json"
$runtime = "$runDir/game1-local.jar"
if (Test-Path $record) {
    $saved = Get-Content $record -Raw | ConvertFrom-Json
    $existing = Get-Process -Id $saved.processId -ErrorAction SilentlyContinue
    if ($existing -and $existing.ProcessName -eq 'java' -and $existing.StartTime.ToUniversalTime().Ticks.ToString() -eq $saved.started) {
        $details = Get-CimInstance Win32_Process -Filter "ProcessId=$($existing.Id)"
        if (!$details.CommandLine.Contains($runtime)) { throw 'The running process is not this Game1 server.' }
        if (!$Stop) { Write-Host "Already running on 127.0.0.1:16000 (PID $($existing.Id))"; return }
        $existing.Kill()
        $existing.WaitForExit()
        Write-Host 'Game1 stopped.'
    }
    Remove-Item -LiteralPath $record
}
if ($Stop) { return }
$jar = "$PSScriptRoot/../server/single-boot/target/single-boot-1.0.jar"
if (!(Test-Path $jar)) { & "$PSScriptRoot/Build.ps1" }
if ([Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners().Port -contains 16000) {
    throw 'Port 16000 is occupied. No other process was stopped.'
}
if ($Background) {
    Copy-Item -LiteralPath $jar -Destination $runtime -Force
    $process = Start-Process -FilePath (Get-Command java.exe).Source -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -ArgumentList @('-jar',('"' + $runtime + '"')) -PassThru -RedirectStandardOutput "$runDir/server.out" -RedirectStandardError "$runDir/server.err"
    $deadline = (Get-Date).AddSeconds(45)
    while (!(Select-String -LiteralPath "$runDir/server.out" -Pattern 'GAME1_READY 127.0.0.1:16000' -SimpleMatch -Quiet)) {
        if ($process.HasExited -or (Get-Date) -gt $deadline) {
            if (!$process.HasExited) { $process.Kill() }
            throw "Game1 failed to start. Check $runDir/server.err"
        }
        Start-Sleep -Milliseconds 250
    }
    @{ processId = $process.Id; started = $process.StartTime.ToUniversalTime().Ticks.ToString() } | ConvertTo-Json | Set-Content $record
    Write-Host "Game1 listening on 127.0.0.1:16000 (PID $($process.Id))"
    return
}
Push-Location $PSScriptRoot
try {
    & java -jar $jar
    if ($LASTEXITCODE -ne 0) { throw "Server exited with $LASTEXITCODE" }
} finally { Pop-Location }
