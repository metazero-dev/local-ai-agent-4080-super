@echo off
setlocal EnableExtensions
rem Windows stand-in for: localmaxxing --inkling2mini
rem Models live in models\ next to this file. llama-server.exe comes from PATH,
rem or from this same folder if you dropped the CUDA 12 zip here.

cd /d "%~dp0"

set "PORT=8080"
set "MODEL=%~dp0models\Inkling-2-Mini-pi-adapted-UD-IQ3_XXS.gguf"
set "MMPROJ=%~dp0models\mmproj-Inkling-2-Mini-BF16.gguf"
set "DRAFT=%~dp0models\Inkling-2-Mini-DFlash2-Draft-Q8_0.gguf"
set "QWEN=%~dp0models\Qwen3.8-27B-hermes-Q3_K_XL.gguf"
set "QWEN_MMPROJ=%~dp0models\mmproj-Qwen3.8-27B-hermes-F16.gguf"

if exist "%~dp0llama-server.exe" (
  set "LLAMA=%~dp0llama-server.exe"
) else if defined INKLING_LLAMA (
  set "LLAMA=%INKLING_LLAMA%"
) else (
  set "LLAMA=llama-server.exe"
)

if /I "%~1"=="--inkling2mini" goto launch
if /I "%~1"=="inkling2mini" goto launch
if /I "%~1"=="--qwen38" goto launch_qwen
if /I "%~1"=="qwen38" goto launch_qwen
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
echo Usage: localmaxxing ^<--inkling2mini^|--qwen38^|stop^|status^>
echo.
echo   --inkling2mini   Inkling 2 Mini pi UD-IQ3_XXS, vision, DFlash2, 81920, reasoning high
echo   --qwen38         Qwen3.8 27B Hermes Q3_K_XL, 65536, q8_0 KV, vision on CPU, thinking off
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
if not exist "%DRAFT%" (
  echo missing %DRAFT%
  exit /b 1
)
where "%LLAMA%" >nul 2>&1
if errorlevel 1 if not exist "%LLAMA%" (
  echo missing llama-server.exe
  echo Put the CUDA 12 Windows build on PATH, or drop llama-server.exe next to this file.
  echo DFlash2 needs llama.cpp b12785 or newer. b12611 will abort on the first token.
  exit /b 1
)
call :stop
echo Inkling 2 Mini pi UD-IQ3_XXS  81920  vision  DFlash2  reasoning high  http://127.0.0.1:%PORT%/v1
"%LLAMA%" ^
  -m "%MODEL%" ^
  --mmproj "%MMPROJ%" ^
  --spec-draft-model "%DRAFT%" ^
  --spec-type draft-dflash2 ^
  --spec-draft-n-max 7 --spec-draft-n-min 0 ^
  --alias inkling-2-mini ^
  -ngl 99 ^
  -c 81920 ^
  -fa on ^
  -ctk f8_e4m3 ^
  -ctv f8_e4m3 ^
  --jinja ^
  --reasoning on ^
  --reasoning-effort high ^
  --temp 0.8 --top-p 1 ^
  --host 127.0.0.1 --port %PORT%
exit /b %ERRORLEVEL%

:launch_qwen
if not exist "%QWEN%" (
  echo missing %QWEN%
  exit /b 1
)
if not exist "%QWEN_MMPROJ%" (
  echo missing %QWEN_MMPROJ%
  exit /b 1
)
where "%LLAMA%" >nul 2>&1
if errorlevel 1 if not exist "%LLAMA%" (
  echo missing llama-server.exe
  echo Put the CUDA 12 Windows build on PATH, or drop llama-server.exe next to this file.
  exit /b 1
)
call :stop
echo Qwen3.8 Hermes Q3_K_XL  65536  q8_0 KV  vision on CPU  thinking off  http://127.0.0.1:%PORT%/v1
"%LLAMA%" ^
  -m "%QWEN%" ^
  --mmproj "%QWEN_MMPROJ%" ^
  --no-mmproj-offload ^
  --alias qwen3.8-hermes ^
  --jinja ^
  --reasoning off ^
  -ngl 99 -np 1 -fa on ^
  -c 65536 ^
  -ctk q8_0 -ctv q8_0 ^
  -ub 256 ^
  -fit off ^
  --spec-type draft-mtp ^
  --spec-draft-n-max 2 ^
  --temp 0.8 --top-p 1 ^
  --host 127.0.0.1 --port %PORT%
exit /b %ERRORLEVEL%
