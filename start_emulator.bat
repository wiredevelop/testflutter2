@echo off
setlocal

set "EMULATOR_EXE=%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe"
set "ADB_EXE=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
set "AVD_NAME=Medium_Phone_API_36.1"

if not exist "%EMULATOR_EXE%" (
  echo [ERRO] emulator.exe nao encontrado em:
  echo %EMULATOR_EXE%
  exit /b 1
)

if not exist "%ADB_EXE%" (
  echo [ERRO] adb.exe nao encontrado em:
  echo %ADB_EXE%
  exit /b 1
)

echo [1/4] A iniciar emulador com DNS e rede estavel...
start "" "%EMULATOR_EXE%" -avd "%AVD_NAME%" -dns-server 8.8.8.8,1.1.1.1 -netdelay none -netspeed lte

echo [2/4] A aguardar emulador ficar online...
"%ADB_EXE%" wait-for-device >nul 2>&1

echo [3/4] A aplicar perfil de rede...
"%ADB_EXE%" -s emulator-5554 emu network speed lte >nul 2>&1
"%ADB_EXE%" -s emulator-5554 emu network delay none >nul 2>&1

echo [4/4] Estado final:
"%ADB_EXE%" -s emulator-5554 emu network status
"%ADB_EXE%" devices

echo.
echo Emulador pronto.
endlocal
