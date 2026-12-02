@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
set "BASE=%LOCALAPPDATA%"
set "FLUTTER_DIR=%BASE%\FlutterSDK"
set "SDK=%BASE%\Android\Sdk"
set "JAVA_DIR=%BASE%\Java"
set "TMPD=%BASE%\Temp\mh-setup"
if not exist "%TMPD%" mkdir "%TMPD%"

echo ============================================================
echo  Installing Flutter SDK, Java 21 and Android SDK
echo  Everything goes to %BASE%
echo  This takes 15-40 minutes depending on internet speed.
echo ============================================================

rem ---------- 1. Java (Microsoft OpenJDK 21) ----------
echo.
echo === 1/4 Java 21 ===
set "JDK="
for /d %%D in ("%JAVA_DIR%\jdk-21*") do set "JDK=%%~fD"
if not defined JDK (
  echo Downloading Microsoft OpenJDK 21...
  curl.exe -L --fail -o "%TMPD%\jdk.zip" https://aka.ms/download-jdk/microsoft-jdk-21-windows-x64.zip || goto failed
  if not exist "%JAVA_DIR%" mkdir "%JAVA_DIR%"
  tar -xf "%TMPD%\jdk.zip" -C "%JAVA_DIR%" || goto failed
  del "%TMPD%\jdk.zip"
  for /d %%D in ("%JAVA_DIR%\jdk-21*") do set "JDK=%%~fD"
)
if not defined JDK goto failed
set "JAVA_HOME=%JDK%"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo Java: %JAVA_HOME%

rem ---------- 2. Flutter SDK ----------
echo.
echo === 2/4 Flutter SDK ===
if not exist "%FLUTTER_DIR%\flutter\bin\flutter.bat" (
  echo Looking up the latest stable Flutter release...
  powershell -NoProfile -Command "$j=Invoke-RestMethod 'https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json'; $h=$j.current_release.stable; $r=$j.releases | Where-Object { $_.hash -eq $h } | Select-Object -First 1; $j.base_url + '/' + $r.archive" > "%TMPD%\flutter_url.txt" || goto failed
  set /p FURL=<"%TMPD%\flutter_url.txt"
  echo Downloading !FURL!
  curl.exe -L --fail -o "%TMPD%\flutter.zip" "!FURL!" || goto failed
  if not exist "%FLUTTER_DIR%" mkdir "%FLUTTER_DIR%"
  echo Unpacking Flutter, this takes a few minutes...
  tar -xf "%TMPD%\flutter.zip" -C "%FLUTTER_DIR%" || goto failed
  del "%TMPD%\flutter.zip"
)
set "PATH=%FLUTTER_DIR%\flutter\bin;%PATH%"
echo Flutter: %FLUTTER_DIR%\flutter

rem ---------- 3. Android SDK command-line tools ----------
echo.
echo === 3/4 Android SDK ===
if not exist "%SDK%\cmdline-tools\latest\bin\sdkmanager.bat" (
  echo Looking up the latest Android command-line tools...
  powershell -NoProfile -Command "$x=(Invoke-WebRequest -UseBasicParsing 'https://dl.google.com/android/repository/repository2-3.xml').Content; $m=[regex]::Matches($x,'commandlinetools-win-(\d+)_latest\.zip') | Sort-Object { [int]$_.Groups[1].Value } | Select-Object -Last 1; 'https://dl.google.com/android/repository/' + $m.Value" > "%TMPD%\cmdline_url.txt" || goto failed
  set /p CURL_URL=<"%TMPD%\cmdline_url.txt"
  echo Downloading !CURL_URL!
  curl.exe -L --fail -o "%TMPD%\cmdline.zip" "!CURL_URL!" || goto failed
  if exist "%TMPD%\cmdline" rmdir /s /q "%TMPD%\cmdline"
  mkdir "%TMPD%\cmdline"
  tar -xf "%TMPD%\cmdline.zip" -C "%TMPD%\cmdline" || goto failed
  if not exist "%SDK%\cmdline-tools" mkdir "%SDK%\cmdline-tools"
  move "%TMPD%\cmdline\cmdline-tools" "%SDK%\cmdline-tools\latest" || goto failed
  del "%TMPD%\cmdline.zip"
)
set "ANDROID_HOME=%SDK%"
set "PATH=%SDK%\cmdline-tools\latest\bin;%SDK%\platform-tools;%PATH%"

echo Accepting Android SDK licenses...
(for /l %%i in (1,1,30) do @echo y) | sdkmanager.bat --sdk_root="%SDK%" --licenses >nul
echo Installing platform-tools (adb), Android platform and build-tools...
call sdkmanager.bat --sdk_root="%SDK%" "platform-tools" "platforms;android-36" "build-tools;36.0.0" || goto failed

rem ---------- 4. Connect Flutter to Java and Android SDK ----------
echo.
echo === 4/4 Configuring Flutter ===
call flutter config --no-analytics >nul
call flutter config --android-sdk "%SDK%" --jdk-dir "%JAVA_HOME%" || goto failed
(for /l %%i in (1,1,30) do @echo y) | flutter doctor --android-licenses >nul
cd /d "%~dp0"
call flutter pub get
echo.
call flutter doctor

echo.
echo ============================================================
echo  Done. Now connect the phone and run run-android.cmd
echo ============================================================
exit /b 0

:failed
echo.
echo *** Setup stopped with an error (see above). ***
exit /b 1
