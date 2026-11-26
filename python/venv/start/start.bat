@echo off
REM Try common virtual environment folder names: .venv and venv

if exist ".venv\Scripts\activate.bat" (
    echo Activating .venv...
    cmd /k ".venv\Scripts\activate.bat"
    exit /b
)

if exist "venv\Scripts\activate.bat" (
    echo Activating venv...
    cmd /k "venv\Scripts\activate.bat"
    exit /b
)

echo Error: Could not find a virtual environment (.venv or venv) in %cd%.
pause
