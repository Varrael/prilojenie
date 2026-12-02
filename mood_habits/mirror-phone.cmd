@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Phone screen (scrcpy)
set "DEST=%LOCALAPPDATA%\scrcpy"
set "TMPD=%LOCALAPPDATA%\Temp\mh-setup"
rem Use the same adb as Flutter so the running app session is not disturbed
set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"

set "EXE="
for /r "%DEST%" %%F in (scrcpy.exe) do if exist "%%F" set "EXE=%%F"
if not defined EXE (
  echo Downloading scrcpy from GitHub...
  if not exist "%TMPD%" mkdir "%TMPD%"
  powershell -NoProfile -Command "$r=Invoke-RestMethod 'https://api.github.com/repos/Genymobile/scrcpy/releases/latest'; ($r.assets | Where-Object { $_.name -like 'scrcpy-win64-*.zip' } | Select-Object -First 1).browser_download_url" > "%TMPD%\scrcpy_url.txt" || goto failed
  set /p SURL=<"%TMPD%\scrcpy_url.txt"
  echo !SURL!
  curl.exe -L --fail -o "%TMPD%\scrcpy.zip" "!SURL!" || goto failed
  if not exist "%DEST%" mkdir "%DEST%"
  tar -xf "%TMPD%\scrcpy.zip" -C "%DEST%" || goto failed
  del "%TMPD%\scrcpy.zip"
  for /r "%DEST%" %%F in (scrcpy.exe) do if exist "%%F" set "EXE=%%F"
)
if not defined EXE goto failed

echo Starting phone screen mirror. Close the window to stop.
"%EXE%" --window-title="Phone - Mood & Habits" --stay-awake
exit /b 0

:failed
echo.
echo *** Something went wrong (see above). ***
pause
exit /b 1
