@echo off
REM Run from repo root: flutter.cmd build apk
set "ROOT=%~dp0"
call "%ROOT%.sdk\flutter\bin\flutter.bat" %*