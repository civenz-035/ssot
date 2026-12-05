@echo off
echo ==========================================
echo  SSOT MSYS2 Profile Installer
echo ==========================================
echo.

:: Check for admin rights
net session >nul 2>&1
if %errorLevel% == 0 (
    echo [Admin Mode] Creating real symbolic links...
    set USE_ADMIN=1
) else (
    echo [User Mode] Developer Mode recommended for symlinks
    echo                 Will use copy/hardlink as fallback
    set USE_ADMIN=0
)

echo.

:: Run PowerShell installer
powershell -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*

if %errorLevel% neq 0 (
    echo.
    echo ==========================================
    echo  Installation may have failed!
    echo ==========================================
    pause
    exit /b 1
)

echo.
echo ==========================================
echo  Press any key to close...
echo ==========================================
pause >nul
