@echo off
setlocal
title Athlete Track Scanner - Phone Installer
cd /d "%~dp0"

set "ADB=%~dp0adb.exe"
set "APK=%~dp0AthleteTrackScanner.apk"

echo.
echo ============================================================
echo       ATHLETE TRACK SCANNER - ANDROID PHONE INSTALLER
echo ============================================================
echo.

if not exist "%ADB%" (
    echo ERROR: adb.exe is missing from this folder.
    goto :failed
)

if not exist "%APK%" (
    echo ERROR: AthleteTrackScanner.apk is missing from this folder.
    goto :failed
)

echo Before continuing, make sure:
echo   1. USB debugging is enabled on the phone.
echo   2. The USB connection is set to File Transfer.
echo   3. The phone is unlocked.
echo   4. You tap Allow if the phone asks about USB debugging.
echo.

"%ADB%" start-server >nul 2>&1

:check_phone
set "DEVICE="
set "UNAUTHORIZED="
for /f "skip=1 tokens=1,2" %%A in ('"%ADB%" devices 2^>nul') do (
    if "%%B"=="device" set "DEVICE=%%A"
    if "%%B"=="unauthorized" set "UNAUTHORIZED=%%A"
)

if not defined DEVICE (
    if defined UNAUTHORIZED (
        echo A phone was detected but is NOT authorized: %UNAUTHORIZED%
        echo Look at the phone screen for an "Allow USB debugging" popup
        echo and tap Allow ^(ideally also check "Always allow from this
        echo computer"^), then retry.
    ) else (
        echo No Android phone was detected.
        echo Check the USB cable, make sure the phone is unlocked, and
        echo confirm USB debugging is enabled in Developer Options.
        echo.
        echo If this keeps happening, Windows may be missing the USB
        echo driver for this phone. Open Device Manager and look for
        echo the phone listed under "Other devices" with a yellow
        echo warning icon. If you see that, install the phone's PC
        echo Suite ^(e.g. Mi PC Suite, Samsung Smart Switch^) or the
        echo Google USB Driver, then reconnect the phone.
    )
    echo.
    choice /C RC /M "Press R to retry or C to cancel"
    if errorlevel 2 exit /b 1
    echo.
    goto :check_phone
)

echo Phone detected: %DEVICE%
echo Installing Athlete Track Scanner...
echo.
"%ADB%" install -r "%APK%"
if errorlevel 1 goto :failed

echo.
echo Installation successful.
echo Opening Athlete Track Scanner on the phone...
"%ADB%" shell am start -n com.alfadev.athletetrackscanner/.MainActivity >nul 2>&1
echo.
echo You may now disconnect the cable and disable USB debugging.
echo.
pause
exit /b 0

:failed
echo.
echo Installation failed. Keep this window open and take a photo of
echo the error message if you need help.
echo.
pause
exit /b 1
