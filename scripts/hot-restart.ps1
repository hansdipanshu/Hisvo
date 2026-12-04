# Attach to flutter run on device or start one, then send hot restart (R).
param([string]$Device = "b895bd44")

Set-Location $PSScriptRoot\..
. "$PSScriptRoot\flutter-env.ps1"
Remove-Item Env:ALL_PROXY, Env:HTTP_PROXY, Env:HTTPS_PROXY -ErrorAction SilentlyContinue
$env:JAVA_TOOL_OPTIONS = "-Djava.net.useSystemProxies=false"

$flutter = Join-Path $PSScriptRoot "..\flutter.cmd"
$log = Join-Path $env:TEMP "hisvo-flutter-run.log"
if (Test-Path $log) { Remove-Item $log -Force }

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $flutter
$psi.Arguments = "run -d $Device"
$psi.RedirectStandardInput = $true
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true
$psi.WorkingDirectory = (Join-Path $PSScriptRoot "..")

$proc = [System.Diagnostics.Process]::Start($psi)
$ready = $false
$deadline = (Get-Date).AddMinutes(4)

while ((Get-Date) -lt $deadline) {
    if ($proc.HasExited) { break }
    while (-not $proc.StandardOutput.EndOfStream) {
        $line = $proc.StandardOutput.ReadLine()
        if ($line) {
            Add-Content -Path $log -Value $line
            Write-Host $line
            if ($line -match "Flutter run key commands" -or $line -match "To hot restart") {
                $ready = $true
            }
            if ($line -match "Syncing files to device") {
                $ready = $true
            }
        }
        if ($ready) { break }
    }
    if ($ready) { break }
    Start-Sleep -Milliseconds 500
}

if ($proc.HasExited) {
    while (-not $proc.StandardError.EndOfStream) {
        $e = $proc.StandardError.ReadLine()
        if ($e) { Write-Host $e -ForegroundColor Red }
    }
    throw "flutter run exited before ready (exit $($proc.ExitCode)). See $log"
}

Start-Sleep -Seconds 2
$proc.StandardInput.WriteLine("R")
$proc.StandardInput.Flush()
Write-Host "`nHot restart (R) sent to Flutter on $Device." -ForegroundColor Green
Write-Host "Leaving flutter run attached — stop with Ctrl+C in that terminal or close the process (PID $($proc.Id))."