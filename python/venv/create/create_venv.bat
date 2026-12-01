@echo off
setlocal enabledelayedexpansion
for /f %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set "RED=%ESC%[91m"
set "GREEN=%ESC%[92m"
set "YELLOW=%ESC%[93m"
set "CYAN=%ESC%[36m"
set "BLUE=%ESC%[34m"
set "RESET=%ESC%[0m"


REM --------------
REM ERM


echo %RESET%Looking for ".venv" folder...%RESET%

if not exist ".venv" (
	echo %YELLOW%Could Not Find ".venv" %RESET%
	echo %CYAN%Would you like to create Python Virtual Environment%RESET%
	set "install_response="
	set /p install_response=[Y/n]:: 
	if /i "!install_response!"=="n" (
		pause
		exit
	)

	echo %CYAN%Creating Python Virtual Environment Folder ".venv" ....%RESET%
	python -m venv .venv
	
	if exist ".venv" (
		echo %GREEN%Python Virtual Environment has been created in .venv%RESET%
	) else (
		echo %RED%Failed to create virtual environment.%RESET%
	)
) else (
	echo %YELLOW%Virtual environment already exists.
	echo Would you like to reinstall the virtual environment?%YELLOW%
	
	set "Response="
	set /p Response=[Y/n]:: 
	
	set "reinstallVenv=0"
	if /i "!Response!"=="Y" set "reinstallVenv=1"
	if "!Response!"=="" set "reinstallVenv=1"
	
	if "!reinstallVenv!"=="1" (
		echo %CYAN%Reinstalling python venv...%RESET%
		rmdir /s /q ".venv"
		python -m venv .venv
		if exist ".venv" (
			echo %GREEN%Python Virtual Environment is reinstalled.%RESET%
		) else (
		
			echo %RED% Could not reinstall Virtual Environment%RESET%
		)
	) else (
		echo %GREEN%Keeping existing virtual environment.
	)
)

pause
