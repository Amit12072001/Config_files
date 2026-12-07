#!/usr/bin/env sh
set -u

cd "$(dirname "$0")" || exit 1

if [ -t 1 ]; then
    RED=$(printf '\033[91m')
    GREEN=$(printf '\033[92m')
    YELLOW=$(printf '\033[93m')
    CYAN=$(printf '\033[36m')
    BLUE=$(printf '\033[34m')
    RESET=$(printf '\033[0m')
else
    RED=""
    GREEN=""
    YELLOW=""
    CYAN=""
    BLUE=""
    RESET=""
fi

pause_enter() {
    printf 'Press Enter to continue...'
    IFS= read -r _
}

# --------------
# ERM

printf '%sLooking for ".venv" folder...%s\n' "$RESET" "$RESET"

if [ ! -d ".venv" ]; then
    printf '%sCould Not Find ".venv" %s\n' "$YELLOW" "$RESET"
    printf '%sWould you like to create Python Virtual Environment%s\n' "$CYAN" "$RESET"
    printf '[Y/n]:: '
    IFS= read -r install_response

    case "$install_response" in
        n|N)
            pause_enter
            exit 0
            ;;
    esac

    printf '%sCreating Python Virtual Environment Folder ".venv" ....%s\n' "$CYAN" "$RESET"
    python3 -m venv .venv

    if [ -d ".venv" ]; then
        printf '%sPython Virtual Environment has been created in .venv%s\n' "$GREEN" "$RESET"
    else
        printf '%sFailed to create virtual environment.%s\n' "$RED" "$RESET"
    fi
else
    printf '%sVirtual environment already exists.\n' "$YELLOW"
    printf 'Would you like to reinstall the virtual environment?%s\n' "$YELLOW"

    printf '[Y/n]:: '
    IFS= read -r response

    reinstall_venv=0
    case "$response" in
        ""|y|Y) reinstall_venv=1 ;;
    esac

    if [ "$reinstall_venv" -eq 1 ]; then
        printf '%sReinstalling python venv...%s\n' "$CYAN" "$RESET"
        rm -rf -- ".venv"
        python3 -m venv .venv
        if [ -d ".venv" ]; then
            printf '%sPython Virtual Environment is reinstalled.%s\n' "$GREEN" "$RESET"
        else
            printf '%sCould not reinstall Virtual Environment%s\n' "$RED" "$RESET"
        fi
    else
        printf '%sKeeping existing virtual environment.\n' "$GREEN"
    fi
fi

printf '%s' "$RESET"
pause_enter