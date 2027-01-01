@echo off
setlocal
set "TARGET=%~1"
set "SSOT_BASH="
if not defined HOME set "HOME=C:\Users\User"
set "MSYS=winsymlinks:nativestrict"

if /I "%TARGET%"=="msys2" (
    set "MSYSTEM=MSYS"
    set "CHERE_INVOKING=1"
    set "JOE_ENV=MSYS2"
    set "MY_DEVICE=msys2"
    set "SSOT_BASH=C:\msys64\usr\bin\bash.exe"
) else if /I "%TARGET%"=="linux" (
    if defined SSH_ORIGINAL_COMMAND (
        wsl.exe -d archlinux -u civenz -- bash -lc "%SSH_ORIGINAL_COMMAND%"
    ) else (
        wsl.exe -d archlinux -u civenz -- bash -il
    )
    exit /b %ERRORLEVEL%
) else (
    set "JOE_ENV=GIT-BASH"
    set "MY_DEVICE=git-bash"
    set "SSOT_BASH=C:\Program Files\Git\bin\bash.exe"
)

if defined SSH_ORIGINAL_COMMAND (
    "%SSOT_BASH%" -lc "%SSH_ORIGINAL_COMMAND%"
) else (
    "%SSOT_BASH%" -il
)
