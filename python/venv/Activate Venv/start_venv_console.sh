#!/usr/bin/env sh
set -u

# Resolve the script's directory safely even if sourced
if [ -n "${BASH_SOURCE:-}" ]; then
    SCRIPT_PATH="${BASH_SOURCE[0]}"
elif [ -n "${ZSH_EVAL_CONTEXT:-}" ]; then
    SCRIPT_PATH="${(%):-%x}"
else
    SCRIPT_PATH="$0"
fi

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd) || exit 1
cd -- "$SCRIPT_DIR" || exit 1

start_shell_with_venv() {
    venv_dir="$1"
    venv_abs="$SCRIPT_DIR/$venv_dir"
    activate_script="$venv_abs/bin/activate"

    if [ ! -f "$activate_script" ]; then
        printf 'Error: %s not found.\n' "$activate_script"
        exit 1
    fi

    # If the user's shell is bash, use a temporary rcfile so ~/.bashrc loads first
    # and the virtualenv activate script sets (.venv) in PS1 afterward.
    case "${SHELL:-/bin/sh}" in
        */bash|bash)
            tmp_rc=$(mktemp "${TMPDIR:-/tmp}/venv_rc.XXXXXX") || exit 1
            cat <<EOF > "$tmp_rc"
if [ -f "\$HOME/.bashrc" ]; then
    . "\$HOME/.bashrc"
fi
. "$activate_script"
rm -f "$tmp_rc"
EOF
            printf 'Activating %s and opening console...\n' "$venv_dir"
            exec bash --rcfile "$tmp_rc" -i
            ;;
        *)
            printf 'Activating %s and opening console...\n' "$venv_dir"
            exec sh -i -c ". \"$activate_script\"; exec \"\${SHELL:-/bin/sh}\" -i"
            ;;
    esac
}

# If a virtual environment is already active, just open the console
if [ -n "${VIRTUAL_ENV:-}" ]; then
    printf 'Already inside an active virtual environment (%s). Opening console...\n' "$VIRTUAL_ENV"
    exec "${SHELL:-/bin/sh}" -i
fi

# Try common virtual environment folder names: .venv and venv
if [ -f ".venv/bin/activate" ]; then
    start_shell_with_venv ".venv"
fi

if [ -f "venv/bin/activate" ]; then
    start_shell_with_venv "venv"
fi

printf 'Error: Could not find a virtual environment (.venv or venv) in %s.\n' "$(pwd)"
printf 'Press Enter to continue...'
IFS= read -r _
exit 1