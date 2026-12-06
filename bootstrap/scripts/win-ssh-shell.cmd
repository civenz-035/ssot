@echo off
setlocal
set "TARGET=%~1"
set "SSOT_BASH="

if /I "%TARGET%"=="msys2" (
    set "MSYSTEM=MSYS"
    set "CHERE_INVOKING=1"
    set "SSOT_BASH=C:\msys64\usr\bin\bash.exe"
) else (
    set "SSOT_BASH=C:\Program Files\Git\bin\bash.exe"
)

if defined SSH_ORIGINAL_COMMAND (
    "%SSOT_BASH%" -lc "%SSH_ORIGINAL_COMMAND%"
) else (
    "%SSOT_BASH%" -il
)
