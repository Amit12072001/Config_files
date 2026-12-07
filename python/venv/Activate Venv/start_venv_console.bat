@echo off
REM Try common virtual environment folder names: .venv and venv

if exist ".venv\Scripts\Activate.ps1" (
    echo Activating .venv in PowerShell...
    start "Input-Name" powershell.exe -NoExit -ExecutionPolicy Bypass -Command "& '.\.venv\Scripts\Activate.ps1'"
    exit /b
)

if exist "venv\Scripts\Activate.ps1" (
    echo Activating venv in PowerShell...
    start "Input-Name" powershell.exe -NoExit -ExecutionPolicy Bypass -Command "& '.\venv\Scripts\Activate.ps1'"
    exit /b
)

echo Error: Could not find a virtual environment (.venv or venv) in %cd%.
pause