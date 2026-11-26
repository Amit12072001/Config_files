@echo off
setlocal enabledelayedexpansion

color 09
echo Looking for ".venv" folder...

if not exist ".venv" (
	echo Could Not Find ".venv"
	echo Creating Python Virtual Environment Folder ".venv" ....
	python -m venv .venv
	
	if exist ".venv" (
		color 0A
		echo Python Virtual Environment has been created in .venv
	) else (
		color 0C
		echo Failed to create virtual environment.
	)
) else (
	echo Virtual environment already exists.
	echo Would you like to reinstall the virtual environment?
	color 0B
	
	set "Response="
	set /p Response=[Y/n]: 
	
	set "reinstallVenv=0"
	if /i "!Response!"=="Y" set "reinstallVenv=1"
	if "!Response!"=="" set "reinstallVenv=1"
	
	if "!reinstallVenv!"=="1" (
		echo Reinstalling python venv...
		rmdir /s /q ".venv"
		python -m venv .venv
		color 0A
		echo Python Virtual Environment is reinstalled.
	) else (
		echo Keeping existing virtual environment.
	)
)

pause
