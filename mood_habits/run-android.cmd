@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
set "PATH=%LOCALAPPDATA%\FlutterSDK\flutter\bin;%LOCALAPPDATA%\Android\Sdk\platform-tools;%APPDATA%\npm;%PATH%"

where adb >nul 2>&1
if errorlevel 1 (
  echo adb not found.
  echo LOCALAPPDATA=%LOCALAPPDATA%
  echo USERNAME=%USERNAME%
  echo --- Local AppData:
  dir /b "%LOCALAPPDATA%"
  echo --- C:\Users\User\AppData\Local\Android:
  dir /b "C:\Users\User\AppData\Local\Android"
  echo --- C:\Users\User\AppData\Local\FlutterSDK:
  dir /b "C:\Users\User\AppData\Local\FlutterSDK"
  echo --- where flutter / adb / firebase:
  where flutter
  where firebase
  echo.
  echo === flutter doctor ===
  call flutter doctor -v
  goto failed
)

echo === 1. Checking connected Android devices ===
adb start-server >nul 2>&1
adb devices
adb get-state >nul 2>&1
if errorlevel 1 (
  echo.
  echo No Android device found.
  echo Phone: enable USB debugging, connect by USB and allow debugging on the phone.
  echo Emulator: start it first, then run this script again.
  goto failed
)

echo.
echo === 2. Starting Firebase Auth emulator in a separate window ===
set "load="
if exist ".firebase-data\firebase-export-metadata.json" set "load=--import=.firebase-data"
netstat -ano | findstr ":9099" | findstr "LISTENING" >nul
if errorlevel 1 (
  start "Firebase Auth Emulator" cmd /k firebase.cmd emulators:start --project demo-mood-habits --only auth %load% --export-on-exit=.firebase-data
  echo Waiting 15 seconds for the emulator...
  ping -n 16 127.0.0.1 >nul
) else (
  echo Emulator is already running.
)

echo.
echo === 3. Forwarding port 9099 from the device to this PC ===
adb reverse tcp:9099 tcp:9099
if errorlevel 1 goto failed

echo.
set "SDK=%LOCALAPPDATA%\Android\Sdk"
set "NDK_VER=28.2.13676358"
if not exist "%SDK%\ndk\%NDK_VER%\source.properties" (
  echo === Installing Android NDK %NDK_VER% (about 1 GB, one time only^) ===
  set "NDKTMP=%LOCALAPPDATA%\Temp\mh-setup"
  if not exist "!NDKTMP!" mkdir "!NDKTMP!"
  curl.exe -L --fail -C - -o "!NDKTMP!\ndk.zip" https://dl.google.com/android/repository/android-ndk-r28c-windows.zip || goto failed
  echo Unpacking NDK, this takes a few minutes...
  if exist "!NDKTMP!\ndk" rmdir /s /q "!NDKTMP!\ndk"
  mkdir "!NDKTMP!\ndk"
  tar -xf "!NDKTMP!\ndk.zip" -C "!NDKTMP!\ndk" || goto failed
  if not exist "%SDK%\ndk" mkdir "%SDK%\ndk"
  if exist "%SDK%\ndk\%NDK_VER%" rmdir /s /q "%SDK%\ndk\%NDK_VER%"
  move "!NDKTMP!\ndk\android-ndk-r28c" "%SDK%\ndk\%NDK_VER%" || goto failed
  del "!NDKTMP!\ndk.zip"
  if not exist "%SDK%\ndk\%NDK_VER%\source.properties" goto failed
)

echo === 4. Building and running the app on the device ===
echo Hot reload: press r in this window. Quit: press q.
call flutter run --dart-define=AUTH_HOST=127.0.0.1
exit /b 0

:failed
pause
exit /b 1
