@echo off
setlocal
set "MACROMAN_SOURCE=%~dp0MacroMan"
set "MACROMAN_ADDONS=C:\Games\Blizzard\Games\World of Warcraft\_forever_\Interface\AddOns"
if not "%~1"=="" set "MACROMAN_ADDONS=%~1"
if not exist "%MACROMAN_SOURCE%\MacroMan.toc" (
    echo MacroMan.toc was not found in "%MACROMAN_SOURCE%".
    exit /b 1
)
if not exist "%MACROMAN_ADDONS%\" (
    echo The Forever AddOns folder was not found at "%MACROMAN_ADDONS%".
    exit /b 1
)
if exist "%MACROMAN_ADDONS%\MacroMan" (
    echo "%MACROMAN_ADDONS%\MacroMan" already exists.
    exit /b 1
)
mklink /J "%MACROMAN_ADDONS%\MacroMan" "%MACROMAN_SOURCE%"
