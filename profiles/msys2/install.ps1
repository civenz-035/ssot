#Requires -Version 5.1
# ============================================================
# SSOT MSYS2 Profile Installer for Windows
# ============================================================
# สร้าง Symlink จริงบน Windows ผ่าน PowerShell
# หรือ Copy ถ้าไม่มีสิทธิ์
# ============================================================

param(
    [switch]$CopyMode,  # ใช้ Copy แทน Symlink
    [switch]$Force       # ลบของเก่าทิ้งโดยไม่ถาม
)

$ErrorActionPreference = "Stop"
$SSOT = "$env:USERPROFILE\ssot"
$MSYS2_PROFILE = "$SSOT\profiles\msys2"

Write-Host "🚀 SSOT MSYS2 Profile Installer" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Check if SSOT exists
if (-not (Test-Path $MSYS2_PROFILE)) {
    Write-Error "❌ SSOT not found at: $SSOT"
    Write-Host "Please clone SSOT first:"
    Write-Host "  git clone https://github.com/yourname/ssot %USERPROFILE%\ssot"
    exit 1
}

Write-Host "✓ SSOT found: $SSOT" -ForegroundColor Green
Write-Host ""

# Function to backup existing file
function Backup-File {
    param($Path)
    
    if (Test-Path $Path) {
        $backupName = "$Path.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        
        # Check if it's already a symlink
        $item = Get-Item $Path -ErrorAction SilentlyContinue
        if ($item -and $item.Attributes -match 'ReparsePoint') {
            Write-Host "♻️  Removing old symlink: $Path" -ForegroundColor Yellow
            Remove-Item $Path -Force
        } elseif (-not $Force) {
            Write-Host "💾 Backing up: $Path" -ForegroundColor Yellow
            Copy-Item $Path $backupName -Force
            Write-Host "   → $backupName" -ForegroundColor Gray
            Remove-Item $Path -Force
        } else {
            Remove-Item $Path -Force -Recurse
        }
    }
}

# Function to create link (symlink or copy)
function Create-Link {
    param(
        $Source,
        $Destination,
        $Name
    )
    
    Write-Host "Setting up $Name..." -NoNewline
    
    try {
        if ($CopyMode) {
            # Copy mode (fallback)
            Copy-Item $Source $Destination -Force
            Write-Host " (Copied)" -ForegroundColor Yellow
        } else {
            # Try symbolic link first
            try {
                New-Item -ItemType SymbolicLink -Path $Destination -Target $Source -Force | Out-Null
                Write-Host " (Symlink)" -ForegroundColor Green
            } catch {
                # Fallback to hardlink for files
                if (Test-Path $Source -PathType Leaf) {
                    New-Item -ItemType HardLink -Path $Destination -Target $Source -Force | Out-Null
                    Write-Host " (Hardlink)" -ForegroundColor Yellow
                } else {
                    # Last resort: Copy
                    Copy-Item $Source $Destination -Force -Recurse
                    Write-Host " (Copied)" -ForegroundColor Yellow
                }
            }
        }
        return $true
    } catch {
        Write-Host " ❌ FAILED: $_" -ForegroundColor Red
        return $false
    }
}

# Check Developer Mode or Admin rights
$canCreateSymlink = $false
try {
    # Test creating a temp symlink
    $testLink = "$env:TEMP\ssot_test_$(Get-Random).lnk"
    New-Item -ItemType SymbolicLink -Path $testLink -Target $env:TEMP -ErrorAction Stop | Out-Null
    Remove-Item $testLink -ErrorAction SilentlyContinue
    $canCreateSymlink = $true
    Write-Host "✓ Symlink creation: ENABLED" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Symlink creation: DISABLED" -ForegroundColor Yellow
    Write-Host "   (Need: Developer Mode ON, or Run as Admin)" -ForegroundColor Gray
    Write-Host "   Falling back to: Copy Mode" -ForegroundColor Yellow
    $CopyMode = $true
}

Write-Host ""

# Install .bashrc
$target = "$env:USERPROFILE\.bashrc"
$source = "$MSYS2_PROFILE\.bashrc"
Backup-File -Path $target
Create-Link -Source $source -Destination $target -Name ".bashrc"

# Install .bash_profile
$target = "$env:USERPROFILE\.bash_profile"
$source = "$MSYS2_PROFILE\.bash_profile"
Backup-File -Path $target
Create-Link -Source $source -Destination $target -Name ".bash_profile"

Write-Host ""
Write-Host "🎉 Installation Complete!" -ForegroundColor Green
Write-Host "==============================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Open Windows Terminal (MSYS2)" -ForegroundColor White
Write-Host "  2. You should see a cute banner!" -ForegroundColor White
Write-Host "  3. Try commands: min, std, full, blesh" -ForegroundColor White
Write-Host ""
Write-Host "💡 Tips:" -ForegroundColor Yellow
Write-Host "  • Run this script as Admin for real symlinks" -ForegroundColor Gray
Write-Host "  • Or enable Developer Mode in Windows Settings" -ForegroundColor Gray
Write-Host "  • Use -CopyMode to force copy instead of link" -ForegroundColor Gray
Write-Host ""
