@echo off
setlocal EnableDelayedExpansion

set "FLUTTER_BAT=C:\Users\Win11\flutter\bin\flutter.bat"
set "ADB_EXE=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
set "EMULATOR_EXE=%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe"
set "AVD_NAME=Medium_Phone_API_36.1"
set "DEVICE_ID="

if "%~1"=="" (
  set "BASE_URL=https://nomel.wiredevelop.pt/api"
) else (
  set "BASE_URL=%~1"
)

if not exist "%FLUTTER_BAT%" (
  echo [ERRO] flutter.bat nao encontrado em:
  echo %FLUTTER_BAT%
  exit /b 1
)

if not exist "%ADB_EXE%" (
  echo [ERRO] adb.exe nao encontrado em:
  echo %ADB_EXE%
  exit /b 1
)

call :detect_emulator

if not defined DEVICE_ID (
  if not exist "%EMULATOR_EXE%" (
    echo [ERRO] Nenhum emulador aberto e emulator.exe nao encontrado em:
    echo %EMULATOR_EXE%
    exit /b 1
  )

  echo Nenhum emulador ativo. A iniciar %AVD_NAME%...
  start "" "%EMULATOR_EXE%" -avd "%AVD_NAME%" -dns-server 8.8.8.8,1.1.1.1 -netdelay none -netspeed lte

  echo A aguardar emulador ficar pronto...
  "%ADB_EXE%" wait-for-device >nul 2>&1
  timeout /t 3 >nul

  call :detect_emulator
)

if not defined DEVICE_ID (
  echo [ERRO] Emulador nao ficou disponivel. Tenta correr start_emulator.bat primeiro.
  "%ADB_EXE%" devices
  exit /b 1
)

echo A correr app no Android (%DEVICE_ID%) com BASE_URL=%BASE_URL%
"%FLUTTER_BAT%" run -d %DEVICE_ID% --dart-define=BASE_URL=%BASE_URL%

endlocal
exit /b 0

:detect_emulator
set "DEVICE_ID="
for /f "skip=1 tokens=1,2" %%A in ('%ADB_EXE% devices') do (
  if /I "%%B"=="device" (
    echo %%A | findstr /B /C:"emulator-" >nul
    if not errorlevel 1 if not defined DEVICE_ID set "DEVICE_ID=%%A"
  )
)
exit /b 0
