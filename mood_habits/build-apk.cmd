@echo off
chcp 65001 >nul
setlocal
title Building Mood & Habits APK
cd /d "%~dp0"
set "PATH=%LOCALAPPDATA%\FlutterSDK\flutter\bin;%LOCALAPPDATA%\Android\Sdk\platform-tools;%PATH%"

echo === Building release APK (a few minutes) ===
call flutter build apk --release --dart-define=AUTH_HOST=127.0.0.1
if errorlevel 1 goto failed

set "OUT=%USERPROFILE%\Desktop\MoodHabits.apk"
copy /y "build\app\outputs\flutter-apk\app-release.apk" "%OUT%" >nul || goto failed
echo.
echo ============================================================
echo  Done: %OUT%
echo ============================================================
pause
exit /b 0

:failed
echo.
echo *** Build failed (see above). ***
pause
exit /b 1
