@echo off
setlocal
cd /d "%~dp0"
set "PATH=%LOCALAPPDATA%\FlutterSDK\flutter\bin;%APPDATA%\npm;%PATH%"
if exist build\web\main.dart.js goto serve
call flutter build web --no-web-resources-cdn
if errorlevel 1 goto failed
:serve
echo Open http://127.0.0.1:8765 when Firebase shows "All emulators ready".
echo Press Ctrl+C to stop the server and save local accounts.
set "load="
if exist ".firebase-data\firebase-export-metadata.json" set "load=--import=.firebase-data"
call firebase.cmd emulators:start --project demo-mood-habits --only auth,hosting %load% --export-on-exit=.firebase-data
if errorlevel 1 goto failed
exit /b 0
:failed
pause
exit /b 1
