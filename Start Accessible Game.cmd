@echo off
setlocal
title Courtside College Basketball - Accessible Mode
pushd "%~dp0bin" || goto missing
if not exist "HELLO.exe" (
    popd
    goto missing
)
echo Starting Courtside College Basketball in accessible mode.
"%~dp0bin\HELLO.exe" --accessible
set "result=%errorlevel%"
popd
if "%result%"=="0" exit /b 0
echo The game stopped with error code %result%.
pause
exit /b %result%

:missing
echo Cannot find "%~dp0bin\HELLO.exe". Build the game first.
pause
exit /b 1
