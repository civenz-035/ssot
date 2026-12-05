@echo off
echo ==========================================
echo  SSOT MSYS2 Profile - Windows Setup
echo ==========================================
echo.

set SSOT=%USERPROFILE%\ssot
set PROFILE=%SSOT%\profiles\msys2

echo SSOT: %SSOT%
echo Profile: %PROFILE%
echo.

:: Backup existing
if exist "%USERPROFILE%\.bashrc" (
    echo Backing up .bashrc...
    copy "%USERPROFILE%\.bashrc" "%USERPROFILE%\.bashrc.backup-%date:~-4,4%%date:~-10,2%%date:~-7,2%"
)
if exist "%USERPROFILE%\.bash_profile" (
    echo Backing up .bash_profile...
    copy "%USERPROFILE%\.bash_profile" "%USERPROFILE%\.bash_profile.backup-%date:~-4,4%%date:~-10,2%%date:~-7,2%"
)

:: Remove old files/links
if exist "%USERPROFILE%\.bashrc" del /F "%USERPROFILE%\.bashrc"
if exist "%USERPROFILE%\.bash_profile" del /F "%USERPROFILE%\.bash_profile"

echo.
echo Installing files...

:: Try symlink first (requires admin)
mklink "%USERPROFILE%\.bashrc" "%PROFILE%\.bashrc" >nul 2>&1
if errorlevel 1 (
    echo   .bashrc - Copying (symlink requires Admin)
    copy "%PROFILE%\.bashrc" "%USERPROFILE%\.bashrc" >nul
) else (
    echo   .bashrc - Symlink created
)

mklink "%USERPROFILE%\.bash_profile" "%PROFILE%\.bash_profile" >nul 2>&1
if errorlevel 1 (
    echo   .bash_profile - Copying (symlink requires Admin)
    copy "%PROFILE%\.bash_profile" "%USERPROFILE%\.bash_profile" >nul
) else (
    echo   .bash_profile - Symlink created
)

echo.
echo ==========================================
echo  Setup Complete!
echo ==========================================
echo.
echo Open Windows Terminal and select MSYS2
echo.
pause
