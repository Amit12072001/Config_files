#!/usr/bin/env sh
set -u

cd "$(dirname "$0")" || exit 1

# ANSI colors (safe fallback if stdout is not a TTY)
if [ -t 1 ]; then
    CYAN=$(printf '\033[96m')
    GREEN=$(printf '\033[92m')
    YELLOW=$(printf '\033[93m')
    RED=$(printf '\033[91m')
    GRAY=$(printf '\033[90m')
    WHITE=$(printf '\033[97m')
    BOLD=$(printf '\033[1m')
    RESET=$(printf '\033[0m')
else
    CYAN=""
    GREEN=""
    YELLOW=""
    RED=""
    GRAY=""
    WHITE=""
    BOLD=""
    RESET=""
fi

escape_single_quotes() {
    # Replaces ' with '\'' for safe embedding inside single-quoted strings
    printf '%s' "$1" | sed "s/'/'\\\\''/g"
}

while true; do
    clear
    printf '\n'
    printf ' %s%s======================================================%s\n' "$CYAN" "$BOLD" "$RESET"
    printf ' %s%s              VENV RUNNER GENERATOR                   %s\n' "$WHITE" "$BOLD" "$RESET"
    printf ' %s%s======================================================%s\n' "$CYAN" "$BOLD" "$RESET"
    printf ' %s Working Dir : %s%s\n' "$GRAY" "$(pwd)" "$RESET"
    printf ' %s------------------------------------------------------%s\n' "$CYAN" "$RESET"
    printf '\n'

    if [ -f ".venv/bin/activate" ]; then
        printf '  %s[OK]%s  venv activate script found (%s.venv/bin/activate%s)\n' "$GREEN" "$RESET" "$WHITE" "$RESET"
    else
        printf '  %s[!]%s   venv activate script missing (%s.venv/bin/activate%s)\n' "$YELLOW" "$RESET" "$WHITE" "$RESET"
    fi

    if [ -x ".venv/bin/python" ]; then
        printf '  %s[OK]%s  venv python binary found   (%s.venv/bin/python%s)\n' "$GREEN" "$RESET" "$WHITE" "$RESET"
    else
        printf '  %s[!]%s   venv python binary missing   (%s.venv/bin/python%s)\n' "$YELLOW" "$RESET" "$WHITE" "$RESET"
    fi
    printf '\n'

    printf '  %s?%s Python file to run %s[default: main.py]%s : ' "$CYAN" "$RESET" "$GRAY" "$RESET"
    IFS= read -r PY_FILE
    [ -z "$PY_FILE" ] && PY_FILE="main.py"

    case "$PY_FILE" in
        *.py) ;;
        *) PY_FILE="${PY_FILE}.py" ;;
    esac

    if [ ! -f "$PY_FILE" ]; then
        printf '  %s[!]%s   Note: "%s" does not exist in this folder yet.\n' "$YELLOW" "$RESET" "$PY_FILE"
    fi

    printf '\n'
    printf '  %s%sSelect Runner Shell:%s\n' "$WHITE" "$BOLD" "$RESET"
    printf '    %s[1]%s Interactive subshell %s(activates .venv, freezes reqs, stays open)%s\n' "$CYAN" "$RESET" "$GRAY" "$RESET"
    printf '    %s[2]%s Non-interactive script %s(activates .venv, freezes reqs, waits for Enter)%s\n' "$CYAN" "$RESET" "$GRAY" "$RESET"
    printf '\n'

    printf '  %s?%s Choose shell %s[1/2, default: 1]%s : ' "$CYAN" "$RESET" "$GRAY" "$RESET"
    IFS= read -r SHELL_CHOICE
    [ -z "$SHELL_CHOICE" ] && SHELL_CHOICE="1"

    case "$SHELL_CHOICE" in
        1|sh|ash|dash)
            SHELL_CHOICE="1"
            TARGET_SHELL="/bin/sh"
            ;;
        2|bash|script)
            SHELL_CHOICE="2"
            TARGET_SHELL="/bin/sh"
            ;;
        *)
            printf '  %s[ERROR]%s Invalid choice. Defaulting to "1 (Interactive subshell)".\n' "$RED" "$RESET"
            SHELL_CHOICE="1"
            TARGET_SHELL="/bin/sh"
            ;;
    esac

    BASE_NAME="${PY_FILE%.py}"
    [ -z "$BASE_NAME" ] && BASE_NAME="script"

    if [ "$SHELL_CHOICE" = "1" ]; then
        DEFAULT_SCRIPT="run_${BASE_NAME}_interactive.sh"
        SHELL_LABEL="Interactive sh"
    else
        DEFAULT_SCRIPT="run_${BASE_NAME}.sh"
        SHELL_LABEL="Standard sh"
    fi

    printf '  %s?%s Output .sh filename %s[default: %s]%s : ' "$CYAN" "$RESET" "$GRAY" "$DEFAULT_SCRIPT" "$RESET"
    IFS= read -r OUT_SCRIPT
    [ -z "$OUT_SCRIPT" ] && OUT_SCRIPT="$DEFAULT_SCRIPT"

    case "$OUT_SCRIPT" in
        *.sh) ;;
        *) OUT_SCRIPT="${OUT_SCRIPT}.sh" ;;
    esac

    ESC_PY_FILE=$(escape_single_quotes "$PY_FILE")

    if [ "$SHELL_CHOICE" = "1" ]; then
        cat <<EOF > "$OUT_SCRIPT"
#!/usr/bin/env sh
set -u

SCRIPT_DIR="\$(CDPATH= cd -- "\$(dirname -- "\$0")" && pwd)"
cd "\$SCRIPT_DIR" || exit 1
printf '\033]2;%s [venv - sh]\007' '$ESC_PY_FILE'

if [ ! -f ".venv/bin/activate" ]; then
    printf '\033[91m[ERROR] .venv/bin/activate not found!\033[0m\n'
    printf 'Press Enter to exit...'
    IFS= read -r _
    exit 1
fi

printf '\033[36m========================================\033[0m\n'
printf '\033[96m [VENV] Activating .venv environment...\033[0m\n'
. ".venv/bin/activate"
printf '\033[93m [REQ]  Updating requirements.txt...\033[0m\n'
python -m pip freeze > requirements.txt
printf '\033[92m [RUN]  Starting %s...\033[0m\n' '$ESC_PY_FILE'
printf '\033[36m========================================\033[0m\n'
python "./$ESC_PY_FILE"
EXIT_CODE=\$?

printf '\nProcess finished with exit code %s.\n' "\$EXIT_CODE"
printf 'Dropping into activated .venv shell (type exit to leave)...\n'
exec "\${SHELL:-/bin/sh}" -i
EOF
    else
        cat <<EOF > "$OUT_SCRIPT"
#!/usr/bin/env sh
set -u

SCRIPT_DIR="\$(CDPATH= cd -- "\$(dirname -- "\$0")" && pwd)"
cd "\$SCRIPT_DIR" || exit 1
printf '\033]2;%s [venv - sh]\007' '$ESC_PY_FILE'

if [ ! -f ".venv/bin/activate" ]; then
    printf '\033[91m[ERROR] .venv/bin/activate not found!\033[0m\n'
    printf 'Press Enter to exit...'
    IFS= read -r _
    exit 1
fi

printf '\033[36m========================================\033[0m\n'
printf '\033[96m [VENV] Activating .venv environment...\033[0m\n'
. ".venv/bin/activate"
printf '\033[93m [REQ]  Updating requirements.txt...\033[0m\n'
python -m pip freeze > requirements.txt
printf '\033[92m [RUN]  Starting %s...\033[0m\n' '$ESC_PY_FILE'
printf '\033[36m========================================\033[0m\n'
python "./$ESC_PY_FILE"
EXIT_CODE=\$?

printf '\nProcess finished with exit code %s.\n' "\$EXIT_CODE"
printf 'Press Enter to continue...'
IFS= read -r _
exit "\$EXIT_CODE"
EOF
    fi

    chmod +x "$OUT_SCRIPT"

    printf '\n'
    printf ' %s------------------------------------------------------%s\n' "$CYAN" "$RESET"
    printf '  %s[SUCCESS]%s Created "%s" (executable)\n' "$GREEN" "$RESET" "$OUT_SCRIPT"
    printf '  %sTarget   :%s "./%s"\n' "$GRAY" "$RESET" "$PY_FILE"
    printf '  %sShell    :%s "%s"\n' "$GRAY" "$RESET" "$SHELL_LABEL"
    printf '  %sReqs     :%s "requirements.txt (auto-updated)"\n' "$GRAY" "$RESET"
    printf ' %s------------------------------------------------------%s\n' "$CYAN" "$RESET"
    printf '\n'

    printf '  %s?%s Generate another runner? %s[y/N]%s : ' "$CYAN" "$RESET" "$GRAY" "$RESET"
    IFS= read -r AGAIN
    case "$AGAIN" in
        y|Y|yes|YES|Yes) ;;
        *) break ;;
    esac
done