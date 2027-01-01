# ============================================================
# setup-win-sshd-ports.ps1 — Configure Windows OpenSSH for
#   Port 22 -> PowerShell (default)
#   Port 23 -> Git Bash
#   Port 24 -> MSYS2
#   Port 25 -> Linux (WSL archlinux)
# ============================================================
$ErrorActionPreference = "Stop"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Requesting Administrator privileges..." -ForegroundColor Yellow
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Wait
    exit $LASTEXITCODE
}

$sshdConfig = "C:\ProgramData\ssh\sshd_config"
$shellWrapper = "C:\Users\User\projects\ssot\bootstrap\scripts\win-ssh-shell.cmd"
$backup = "$sshdConfig.bak.$(Get-Date -Format 'yyyyMMdd_HHmmss')"

Copy-Item $sshdConfig $backup -Force
Write-Host "Backed up $sshdConfig -> $backup" -ForegroundColor Cyan

$raw = Get-Content $sshdConfig -Raw
# Strip any previous SSOT multi-port block
$markerStart = "# >>> SSOT_MULTI_PORT_START >>>"
$markerEnd = "# <<< SSOT_MULTI_PORT_END <<<"
$pattern = "(?s)\r?\n?$([regex]::Escape($markerStart)).*?$([regex]::Escape($markerEnd))\r?\n?"
$raw = [regex]::Replace($raw, $pattern, "")

# Ensure Port 22, 23, 24, 25 are configured (remove standalone Port line if present to avoid duplicates)
$raw = [regex]::Replace($raw, "(?m)^Port\s+(22|23|24|25)\r?\n?", "")
$raw = $raw.TrimEnd()

$block = @"
$markerStart
Port 22
Port 23
Port 24

Match LocalPort 23
    ForceCommand $shellWrapper git-bash

Match LocalPort 24
    ForceCommand $shellWrapper msys2
$markerEnd
"@

$newContent = "Port 22`r`nPort 23`r`nPort 24`r`n" + ($raw -replace "(?s)$([regex]::Escape($markerStart)).*$", "").Trim()
# Actually put Port 22/23/24 at top (before Match) and Match blocks at bottom!
$cleanBody = ($raw -replace "(?m)^Port\s+\d+\r?\n?", "").Trim()
$finalConfig = @"
Port 22
Port 23
Port 24
Port 25
$cleanBody

$markerStart
Match LocalPort 23
    ForceCommand $shellWrapper git-bash

Match LocalPort 24
    ForceCommand $shellWrapper msys2

Match LocalPort 25
    ForceCommand $shellWrapper linux
$markerEnd
"@

Set-Content -Path $sshdConfig -Value $finalConfig -Encoding ASCII

# Validate sshd_config
& "C:\Windows\System32\OpenSSH\sshd.exe" -t
if ($LASTEXITCODE -ne 0) {
    Write-Host "sshd -t failed! Restoring backup..." -ForegroundColor Red
    Copy-Item $backup $sshdConfig -Force
    exit 1
}

# Open Windows Firewall for ports 23, 24, and 25
foreach ($p in @(23, 24, 25)) {
    $ruleName = "OpenSSH-Server-In-TCP-$p"
    if (-not (Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -Name $ruleName -DisplayName "OpenSSH SSH Server (Port $p)" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort $p | Out-Null
        Write-Host "Added firewall rule for TCP port $p" -ForegroundColor Green
    }
}

Restart-Service sshd -Force
Write-Host "Windows sshd restarted successfully on ports 22, 23, 24, 25!" -ForegroundColor Green
netstat -ano | Select-String ":(22|23|24|25)\s"
