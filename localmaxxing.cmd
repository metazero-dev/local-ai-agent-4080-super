@echo off
setlocal EnableExtensions
rem Windows stand-in for: localmaxxing --inkling2mini
rem Models live in models\ next to this file. llama-server.exe comes from PATH,
rem or from this same folder if you dropped the CUDA 12 zip here.

cd /d "%~dp0"

set "PORT=8080"
set "MODEL=%~dp0models\Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf"
set "MMPROJ=%~dp0models\mmproj-Inkling-2-Mini-BF16.gguf"

if exist "%~dp0llama-server.exe" (
  set "LLAMA=%~dp0llama-server.exe"
) else if defined INKLING_LLAMA (
  set "LLAMA=%INKLING_LLAMA%"
) else (
  set "LLAMA=llama-server.exe"
)

if /I "%~1"=="--inkling2mini" goto launch
if /I "%~1"=="inkling2mini" goto launch
if /I "%~1"=="stop" goto stop
if /I "%~1"=="status" goto status
if /I "%~1"=="-h" goto usage
if /I "%~1"=="--help" goto usage
if /I "%~1"=="help" goto usage
if "%~1"=="" goto usage

echo unknown option: %~1
echo.
goto usage

:usage
echo Usage: localmaxxing ^<--inkling2mini^|stop^|status^>
echo.
echo   --inkling2mini   Inkling 2 Mini IQ3_S, vision, 64k, reasoning high
echo   stop             Free whatever is listening on port %PORT%
echo   status           Show the listener on port %PORT%
exit /b 0

:status
set "FOUND="
for /f "tokens=5" %%P in ('netstat -ano ^| findstr ":%PORT%" ^| findstr "LISTENING"') do (
  echo llama listener pid %%P on 127.0.0.1:%PORT%
  set "FOUND=1"
)
if not defined FOUND echo nothing is listening on 127.0.0.1:%PORT%
exit /b 0

:stop
set "FOUND="
for /f "tokens=5" %%P in ('netstat -ano ^| findstr ":%PORT%" ^| findstr "LISTENING"') do (
  echo stopping pid %%P on port %PORT%
  taskkill /PID %%P /F >nul 2>&1
  set "FOUND=1"
)
if not defined FOUND echo nothing is listening on 127.0.0.1:%PORT%
exit /b 0

:launch
if not exist "%MODEL%" (
  echo missing %MODEL%
  exit /b 1
)
if not exist "%MMPROJ%" (
  echo missing %MMPROJ%
  exit /b 1
)
where "%LLAMA%" >nul 2>&1
if errorlevel 1 if not exist "%LLAMA%" (
  echo missing llama-server.exe
  echo Put the CUDA 12 Windows build on PATH, or drop llama-server.exe next to this file.
  exit /b 1
)
call :stop
echo Inkling 2 Mini IQ3_S  64k  vision  reasoning high  http://127.0.0.1:%PORT%/v1
"%LLAMA%" ^
  -m "%MODEL%" ^
  --mmproj "%MMPROJ%" ^
  --alias inkling-2-mini ^
  -ngl 99 ^
  -c 65536 ^
  -ctk f8_e4m3 ^
  -ctv f8_e4m3 ^
  --reasoning on ^
  --reasoning-effort high ^
  --temp 0.8 --top-p 1 ^
  --host 127.0.0.1 --port %PORT%
exit /b %ERRORLEVEL%
