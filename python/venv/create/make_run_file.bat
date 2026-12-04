@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title VENV Runner Generator

for /f %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "CYAN=%ESC%[96m"
set "GREEN=%ESC%[92m"
set "YELLOW=%ESC%[93m"
set "RED=%ESC%[91m"
set "GRAY=%ESC%[90m"
set "WHITE=%ESC%[97m"
set "BOLD=%ESC%[1m"
set "RESET=%ESC%[0m"

:MAIN
cls
echo.
echo  %CYAN%%BOLD%======================================================%RESET%
echo  %WHITE%%BOLD%              VENV RUNNER GENERATOR                   %RESET%
echo  %CYAN%%BOLD%======================================================%RESET%
echo  %GRAY% Working Dir : %CD%%RESET%
echo  %CYAN%------------------------------------------------------%RESET%
echo.

if exist ".venv\Scripts\Activate.ps1" (
    echo   %GREEN%[OK]%RESET% PowerShell script found   (%WHITE%.venv\Scripts\Activate.ps1%RESET%)
) else (
    echo   %YELLOW%[!]%RESET%  PowerShell script missing (%WHITE%.venv\Scripts\Activate.ps1%RESET%)
)

if exist ".venv\Scripts\activate.bat" (
    echo   %GREEN%[OK]%RESET% CMD batch script found    (%WHITE%.venv\Scripts\activate.bat%RESET%)
) else (
    echo   %YELLOW%[!]%RESET%  CMD batch script missing    (%WHITE%.venv\Scripts\activate.bat%RESET%)
)
echo.

set "PY_FILE="
set /p "PY_FILE=  %CYAN%?%RESET% Python file to run %GRAY%[default: main.py]%RESET% : "
if not defined PY_FILE set "PY_FILE=main.py"
if /i not "%PY_FILE:~-3%"==".py" set "PY_FILE=%PY_FILE%.py"

if not exist "%PY_FILE%" (
    echo   %YELLOW%[!]%RESET%  Note: "%PY_FILE%" does not exist in this folder yet.
)

echo.
echo   %WHITE%%BOLD%Select Runner Shell:%RESET%
echo     %CYAN%[1]%RESET% PowerShell %GRAY%(Activate.ps1, freezes reqs, -NoExit)%RESET%
echo     %CYAN%[2]%RESET% Normal CMD %GRAY%(activate.bat, freezes reqs, pause)%RESET%
echo.

set "SHELL_CHOICE="
set /p "SHELL_CHOICE=  %CYAN%?%RESET% Choose shell %GRAY%[1/2, default: 1]%RESET% : "
if not defined SHELL_CHOICE set "SHELL_CHOICE=1"
if /i "%SHELL_CHOICE%"=="ps" set "SHELL_CHOICE=1"
if /i "%SHELL_CHOICE%"=="powershell" set "SHELL_CHOICE=1"
if /i "%SHELL_CHOICE%"=="cmd" set "SHELL_CHOICE=2"

set "SHELL_VALID=0"
if "%SHELL_CHOICE%"=="1" set "SHELL_VALID=1"
if "%SHELL_CHOICE%"=="2" set "SHELL_VALID=1"
if "%SHELL_VALID%"=="0" (
    echo   %RED%[ERROR]%RESET% Invalid choice. Defaulting to "1 (PowerShell)".
    set "SHELL_CHOICE=1"
)

set "BASE_NAME=%PY_FILE:~0,-3%"
if not defined BASE_NAME set "BASE_NAME=script"

if "%SHELL_CHOICE%"=="1" (
    set "DEFAULT_BAT=run_%BASE_NAME%_ps.bat"
    set "SHELL_LABEL=PowerShell"
) else (
    set "DEFAULT_BAT=run_%BASE_NAME%_cmd.bat"
    set "SHELL_LABEL=Normal CMD"
)

set "OUT_BAT="
set /p "OUT_BAT=  %CYAN%?%RESET% Output .bat filename %GRAY%[default: %DEFAULT_BAT%]%RESET% : "
if not defined OUT_BAT set "OUT_BAT=%DEFAULT_BAT%"
if /i not "%OUT_BAT:~-4%"==".bat" set "OUT_BAT=%OUT_BAT%.bat"

setlocal DisableDelayedExpansion
if "%SHELL_CHOICE%"=="1" (
    (
    echo @echo off
    echo cd /d "%%~dp0"
    echo title %PY_FILE% [venv - ps]
    echo.
    echo if not exist ".venv\Scripts\Activate.ps1" ^(
    echo     powershell.exe -NoProfile -Command "Write-Host '[ERROR] .venv\Scripts\Activate.ps1 not found!' -ForegroundColor Red"
    echo     pause
    echo     exit /b 1
    echo ^)
    echo.
    echo powershell.exe -NoExit -ExecutionPolicy Bypass -Command "Write-Host '========================================' -ForegroundColor DarkCyan; Write-Host ' [VENV] Activating .venv environment...' -ForegroundColor Cyan; & '.venv\Scripts\Activate.ps1'; Write-Host ' [REQ]  Updating requirements.txt...' -ForegroundColor Yellow; python -m pip freeze | Out-File -FilePath 'requirements.txt' -Encoding utf8; Write-Host ' [RUN]  Starting %PY_FILE%...' -ForegroundColor Green; Write-Host '========================================' -ForegroundColor DarkCyan; python .\%PY_FILE%"
    ) > "%OUT_BAT%"
) else (
    (
    echo @echo off
    echo cd /d "%%~dp0"
    echo title %PY_FILE% [venv - cmd]
    echo.
    echo if not exist ".venv\Scripts\activate.bat" ^(
    echo     echo [ERROR] .venv\Scripts\activate.bat not found!
    echo     pause
    echo     exit /b 1
    echo ^)
    echo.
    echo echo ========================================
    echo echo  [VENV] Activating .venv environment...
    echo call ".venv\Scripts\activate.bat"
    echo echo  [REQ]  Updating requirements.txt...
    echo python -m pip freeze ^> requirements.txt
    echo echo  [RUN]  Starting %PY_FILE%...
    echo echo ========================================
    echo python "%PY_FILE%"
    echo.
    echo echo.
    echo echo Process finished with exit code %%errorlevel%%.
    echo pause
    ) > "%OUT_BAT%"
)
endlocal

echo.
echo  %CYAN%------------------------------------------------------%RESET%
echo   %GREEN%[SUCCESS]%RESET% Created "%OUT_BAT%"
echo   %GRAY%Target   :%RESET% ".\%PY_FILE%"
echo   %GRAY%Shell    :%RESET% "%SHELL_LABEL%"
echo   %GRAY%Reqs     :%RESET% "requirements.txt (auto-updated)"
echo  %CYAN%------------------------------------------------------%RESET%
echo.

set "AGAIN="
set /p "AGAIN=  %CYAN%?%RESET% Generate another runner? %GRAY%[y/N]%RESET% : "
if /i "%AGAIN%"=="y" goto MAIN