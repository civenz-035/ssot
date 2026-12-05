#Requires -Version 5.1
<#
.SYNOPSIS
    SSOT Universal Windows Installer
.DESCRIPTION
    ติดตั้ง SSOT บน Windows พร้อม Symlink/Hardlink/Copy
    รองรับ: Git Bash, MSYS2, PowerShell
.PARAMETER Method
    วิธีติดตั้ง: Symlink, Hardlink, Copy
.PARAMETER Profile
    Profile ที่ต้องการ: msys2, git-bash
.EXAMPLE
    .\windows-install.ps1
    .\windows-install.ps1 -Method Copy
    .\windows-install.ps1 -Profile msys2
#>

param(
    [ValidateSet("Symlink", "Hardlink", "Copy", "Auto")]
    [string]$Method = "Auto",
    
    [ValidateSet("msys2", "git-bash", "auto")]
    [string]$Profile = "auto"
)

$ErrorActionPreference = "Stop"

# SSOT Paths
$SSOT_DIR = "$env:USERPROFILE\ssot"
$PROFILES_DIR = "$SSOT_DIR\profiles"

Write-Host @"
╔══════════════════════════════════════╗
║     🚀 SSOT Windows Installer        ║
╚══════════════════════════════════════╝
"@ -ForegroundColor Cyan

# Detect best method
function Get-BestMethod {
    # Try symlink first
    try {
        $testPath = "$env:TEMP\ssot_test_$(Get-Random)"
        $null = New-Item -ItemType SymbolicLink -Path $testPath -Target $env:TEMP -ErrorAction Stop
        Remove-Item $testPath -ErrorAction SilentlyContinue
        return "Symlink"
    } catch {
        # Try hardlink
        try {
            $testFile = "$env:TEMP\ssot_test_$(Get-Random).txt"
            $testLink = "$env:TEMP\ssot_test_link_$(Get-Random).txt"
            $null = New-Item -ItemType File -Path $testFile -Force
            $null = New-Item -ItemType HardLink -Path $testLink -Target $testFile -ErrorAction Stop
            Remove-Item $testFile -ErrorAction SilentlyContinue
            Remove-Item $testLink -ErrorAction SilentlyContinue
            return "Hardlink"
        } catch {
            return "Copy"
        }
    }
}

function Install-Profile {
    param($ProfileName, $InstallMethod)
    
    $profileDir = "$PROFILES_DIR\$ProfileName"
    $installer = "$profileDir\install.ps1"
    
    if (-not (Test-Path $installer)) {
        Write-Warning "Profile installer not found: $installer"
        return $false
    }
    
    Write-Host "`n📦 Installing: $ProfileName" -ForegroundColor Green
    Write-Host "   Method: $InstallMethod" -ForegroundColor Gray
    
    # Run profile's installer
    if ($InstallMethod -eq "Copy") {
        & $installer -CopyMode
    } else {
        & $installer
    }
    
    return $LASTEXITCODE -eq 0
}

# Check SSOT exists
if (-not (Test-Path $SSOT_DIR)) {
    Write-Host "❌ SSOT not found at: $SSOT_DIR" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please clone SSOT first:"
    Write-Host "  git clone https://github.com/yourname/ssot %USERPROFILE%\ssot"
    exit 1
}

Write-Host "✓ SSOT found: $SSOT_DIR" -ForegroundColor Green

# Determine method
if ($Method -eq "Auto") {
    $Method = Get-BestMethod
    Write-Host "✓ Auto-detected method: $Method" -ForegroundColor Green
}

# Determine profile
if ($Profile -eq "auto") {
    # Check for MSYS2
    if ($env:MSYSTEM) {
        $Profile = "msys2"
    } else {
        # Default to MSYS2 if available
        $msys2Path = "C:\msys64\msys2.exe"
        if (Test-Path $msys2Path) {
            $Profile = "msys2"
        } else {
            $Profile = "git-bash"
        }
    }
}

Write-Host "✓ Selected profile: $Profile" -ForegroundColor Green

# Install
$result = Install-Profile -ProfileName $Profile -InstallMethod $Method

if ($result) {
    Write-Host @"

╔══════════════════════════════════════╗
║  🎉 Installation Complete!            ║
╚══════════════════════════════════════╝

Next steps:
  1. Open Windows Terminal
  2. Select your profile (MSYS2/Git Bash)
  3. Enjoy SSOT with cute banner!

Commands to try:
  min    → 🚀 Fast mode
  std    → ⚡ Standard mode  
  full   → 🌟 Full features
  blesh  → ✨ Fancy autocomplete

💡 Tip: Run 'ssot-help' for more info
"@ -ForegroundColor Cyan
} else {
    Write-Host "`n❌ Installation failed!" -ForegroundColor Red
    exit 1
}
