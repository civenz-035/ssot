<#
  proxy-service.ps1 — keep the Bedrock Mantle SigV4 proxy running on Windows.

  - Syncs the proxy script from SSOT (modules/opencode) -> ~/.aws
  - Runs `python ~/.aws/bedrock_mantle_proxy.py` hidden, appends to ~/.aws/bedrock_proxy.log
  - Restarts automatically if it exits (exponential backoff, max 5 min)
  - Single instance (named mutex); never fights another listener on the same port

  Started at logon by Task Scheduler task "BedrockMantleProxy"
  (wscript -> proxy-service.vbs -> this script).

  Manual: cupid proxy   (in the whatsapp-gateway project)
#>

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

# ── Config (SSOT env first, then defaults) ───────────────────────────────
$Port        = if ($env:BEDROCK_PROXY_PORT) { [int]$env:BEDROCK_PROXY_PORT } else { 4098 }
$HomeDir     = $env:USERPROFILE
$AwsDir      = Join-Path $HomeDir '.aws'
$SsotDir     = if ($env:SSOT) { $env:SSOT } else { Join-Path $HomeDir 'ssot' }
$ModuleDir   = Join-Path $SsotDir 'modules\opencode'
$ModuleScript= Join-Path $ModuleDir 'bedrock_mantle_proxy.py'
$CachedScript= Join-Path $AwsDir 'bedrock_mantle_proxy.py'
$ProxyLog    = Join-Path $AwsDir 'bedrock_proxy.log'
$SupLog      = Join-Path $AwsDir 'bedrock_proxy_supervisor.log'
$MaxLogBytes = 5MB
$MaxBackoff  = 300

if (-not (Test-Path $AwsDir)) { New-Item -ItemType Directory -Path $AwsDir -Force | Out-Null }

function Write-Sup {
    param([string]$Message)
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -Path $SupLog -Value $line -Encoding UTF8
}

function Rotate-Log {
    param([string]$Path)
    if ((Test-Path $Path) -and ((Get-Item $Path).Length -gt $MaxLogBytes)) {
        Move-Item -Path $Path -Destination "$Path.1" -Force
    }
}

function Sync-ProxyScript {
    if (Test-Path $ModuleScript) {
        Copy-Item $ModuleScript $CachedScript -Force
        return $true
    }
    return (Test-Path $CachedScript)
}

function Test-PortListener {
    $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    return [bool]$conn
}

# ── Single instance guard ────────────────────────────────────────────────
$mutex = New-Object System.Threading.Mutex($false, 'BedrockMantleProxySupervisor')
if (-not $mutex.WaitOne(0)) {
    Write-Sup 'another proxy supervisor holds the lock -> exiting'
    exit 0
}

$python = (Get-Command python.exe -ErrorAction SilentlyContinue).Source
if (-not $python) { $python = (Get-Command python3.exe -ErrorAction SilentlyContinue).Source }
if (-not $python) {
    Write-Sup 'FATAL: python.exe not found in PATH'
    exit 1
}

Write-Sup "proxy supervisor started (pid $PID) — python: $python"

$backoff = 5

while ($true) {
    if (-not (Sync-ProxyScript)) {
        Write-Sup "FATAL: proxy script not found in $ModuleDir or $AwsDir"
        exit 1
    }

    # Someone else already serves the port (manual start / another tool) — stand by.
    if (Test-PortListener) {
        Start-Sleep -Seconds 15
        continue
    }

    Rotate-Log $ProxyLog
    $startedAt = Get-Date
    $cmdLine = '/c ""{0}" "{1}" >> "{2}" 2>&1"' -f $python, $CachedScript, $ProxyLog
    Write-Sup "starting proxy on 127.0.0.1:$Port (backoff ${backoff}s)"
    Add-Content -Path $ProxyLog -Value ("[{0}] proxy start" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) -Encoding UTF8

    $proc = Start-Process -FilePath 'cmd.exe' -ArgumentList $cmdLine `
                          -WorkingDirectory $AwsDir -WindowStyle Hidden -PassThru
    $proc.WaitForExit()

    $ranFor = [int]((Get-Date) - $startedAt).TotalSeconds
    Write-Sup "proxy exited after ${ranFor}s (code $($proc.ExitCode))"
    if ($ranFor -ge 120) { $backoff = 5 }
    Start-Sleep -Seconds $backoff
    $backoff = [Math]::Min($backoff * 2, $MaxBackoff)
}
