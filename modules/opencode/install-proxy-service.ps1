<#
  install-proxy-service.ps1 — register the Bedrock Mantle proxy as an auto-start
  background service (Task Scheduler, at logon).

  Usage:
    powershell -NoProfile -ExecutionPolicy Bypass -File install-proxy-service.ps1
    powershell ... -File install-proxy-service.ps1 -Remove
    powershell ... -File install-proxy-service.ps1 -Status

  Task: "BedrockMantleProxy" -> wscript //B //Nologo proxy-service.vbs
#>

param(
    [switch]$Remove,
    [switch]$Status
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$TaskName = 'BedrockMantleProxy'
$Dir      = Split-Path -Parent $MyInvocation.MyCommand.Path
$VbsPath  = Join-Path $Dir 'proxy-service.vbs'

function Ok   { param([string]$m) Write-Host $m -ForegroundColor Green }
function Warn { param([string]$m) Write-Host $m -ForegroundColor Yellow }
function Bad  { param([string]$m) Write-Host $m -ForegroundColor Red }

if ($Status) {
    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($task) { Ok "task '$TaskName': $($task.State)" } else { Warn "task '$TaskName': NOT INSTALLED" }
    $sup = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
           Where-Object { $_.CommandLine -like '*proxy-service.ps1*' }
    if ($sup) { Ok "supervisor: RUNNING (pid $($sup[0].ProcessId))" } else { Warn "supervisor: STOPPED" }
    return
}

if ($Remove) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
        Where-Object { $_.CommandLine -like '*proxy-service.ps1*' } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Ok "removed task '$TaskName' (and stopped its supervisor)"
    return
}

if (-not (Test-Path $VbsPath)) { Bad "missing $VbsPath"; exit 1 }

$action    = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument "//B //Nologo `"$VbsPath`""
$trigger   = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$trigger.Delay = 'PT10S'
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
             -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Seconds 0) `
             -MultipleInstances IgnoreNew -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings `
    -Principal $principal -Description 'Bedrock Mantle SigV4 proxy (127.0.0.1:4098) - auto-start at logon' -Force | Out-Null
Ok "installed task '$TaskName' (at logon, +10s)"

Start-Process -FilePath 'wscript.exe' -ArgumentList "//B //Nologo `"$VbsPath`"" -WindowStyle Hidden
Write-Host "starting proxy supervisor..."
for ($i = 0; $i -lt 10; $i++) {
    Start-Sleep -Seconds 2
    try {
        $r = Invoke-WebRequest -Uri 'http://127.0.0.1:4098/health' -TimeoutSec 2 -UseBasicParsing
        if ($r.StatusCode -eq 200) { Ok "proxy healthy: http://127.0.0.1:4098/health"; exit 0 }
    } catch { }
}
Warn "proxy did not answer yet — check $env:USERPROFILE\.aws\bedrock_proxy_supervisor.log"
