#!/bin/sh
set -eu

# --- Default Configuration ---
SAVES_DIR="./saves"
FACTORIO_BIN="./bin/x64/factorio"
DATA_DIR="./data"
SERVER_SETTINGS="./data/server-settings.json"
MAP_GEN_SETTINGS="./data/map-gen-settings.json"
USE_MAP_GEN="auto"
THEME_MODE="random"
LOCKED_THEME="1"

C_RESET=$(printf '\033[0m')
C_BOLD=$(printf '\033[1m')
C_DIM=$(printf '\033[2m')
C_GREEN=$(printf '\033[38;2;115;240;155m')
C_RED=$(printf '\033[38;2;255;105;115m')
C_WHITE=$(printf '\033[38;2;245;248;255m')

hex_fg() {
  h=$(printf '%s' "$1" | tr -d '#' | tr '[:upper:]' '[:lower:]')
  r=$(printf '%d' "0x$(printf '%s' "$h" | cut -c1-2)")
  g=$(printf '%d' "0x$(printf '%s' "$h" | cut -c3-4)")
  b=$(printf '%d' "0x$(printf '%s' "$h" | cut -c5-6)")
  printf '\033[38;2;%d;%d;%dm' "$r" "$g" "$b"
}

theme_pair() {
  case "$1" in
    1) printf 'ff930f fff95b Solar Flare' ;;
    2) printf '9bafd9 103783 Deep Cobalt' ;;
    3) printf '38ef7d 11998e Emerald Pulse' ;;
    4) printf 'c471ed f64f59 Neon Violet' ;;
    5) printf '4facfe 00f2fe Cyber Cyan' ;;
    *) printf 'ff930f fff95b Solar Flare' ;;
  esac
}

pick_theme() {
  if [ "$THEME_MODE" = "locked" ]; then
    idx="$LOCKED_THEME"
  else
    seed=$(od -An -N2 -tu2 /dev/urandom 2>/dev/null | tr -d ' ' || date +%s)
    idx=$(( (seed % 5) + 1 ))
  fi

  pair=$(theme_pair "$idx")
  HEX_START=$(printf '%s' "$pair" | awk '{print $1}')
  HEX_END=$(printf '%s' "$pair" | awk '{print $2}')
  THEME_NAME=$(printf '%s' "$pair" | cut -d' ' -f3-)

  C1=$(hex_fg "$HEX_START")
  C2=$(hex_fg "$HEX_END")
}

# Extract a JSON string or scalar value cleanly without external jq dependency
json_get_val() {
  file="$1"
  key="$2"
  [ -f "$file" ] || { printf 'missing'; return; }
  val=$(grep -E "\"${key}\"[[:space:]]*:" "$file" 2>/dev/null | head -n1 | sed -E 's/.*:[[:space:]]*//; s/[[:space:]]*,?[[:space:]]*$//; s/^"//; s/"$//' || true)
  if [ -n "$val" ]; then
    printf '%s' "$val"
  else
    printf 'N/A'
  fi
}

# Update a top-level string or raw JSON literal (number/bool/null) in-place
json_set_val() {
  file="$1"
  key="$2"
  new_val="$3"
  raw_mode="${4:-0}"

  if [ ! -f "$file" ]; then
    printf "%sFile not found: %s%s\n" "$C_RED" "$file" "$C_RESET"
    return 1
  fi

  if [ "$raw_mode" -eq 1 ]; then
    replacement="$new_val"
  else
    escaped=$(printf '%s' "$new_val" | sed 's/[&/\]/\\&/g')
    replacement="\"$escaped\""
  fi

  tmp_json=$(mktemp)
  awk -v k="\"$key\"" -v rep="$replacement" '
    !done && index($0, k) > 0 && $0 ~ /:[[:space:]]*/ {
      sub(/:[[:space:]]*[^,[:space:]]+([[:space:]]*,?[[:space:]]*)$/, ": " rep "\\1")
      done = 1
    }
    { print }
  ' "$file" > "$tmp_json" && mv "$tmp_json" "$file"
}

read_factorio_configs() {
  SRV_NAME=$(json_get_val "$SERVER_SETTINGS" "name")
  SRV_DESC=$(json_get_val "$SERVER_SETTINGS" "description")
  SRV_VIS=$(json_get_val "$SERVER_SETTINGS" "public")
  SRV_MAXP=$(json_get_val "$SERVER_SETTINGS" "max_players")
  MAP_SEED=$(json_get_val "$MAP_GEN_SETTINGS" "seed")
  MAP_W=$(json_get_val "$MAP_GEN_SETTINGS" "width")
  MAP_H=$(json_get_val "$MAP_GEN_SETTINGS" "height")
  MAP_PEACE=$(json_get_val "$MAP_GEN_SETTINGS" "peaceful_mode")
}

gather_specs() {
  HOST_NAME=$(hostname 2>/dev/null || echo "unknown")
  OS_INFO=$(grep -m1 '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d'"' -f2 || uname -sr)
  KERNEL_VER=$(uname -r 2>/dev/null || echo "N/A")
  CPU_MODEL=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d':' -f2 | sed 's/^[ \t]*//' | cut -c1-44 || echo "Unknown CPU")
  CPU_CORES=$(nproc 2>/dev/null || grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo "?")
  LOAD_AVG=$(awk '{print $1 " " $2 " " $3}' /proc/loadavg 2>/dev/null || echo "N/A")
  RAM_INFO=$(free -h 2>/dev/null | awk '/^Mem:/ {print $3 " / " $2 " used"}' || echo "N/A")
  DISK_INFO=$(df -h . 2>/dev/null | awk 'NR==2 {print $3 " / " $2 " (" $5 ")"}' || echo "N/A")

  PRIMARY_IP=$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' | head -n1 || true)
  ALL_IPS=$(ip -4 -o addr show scope global 2>/dev/null | awk '{split($4, a, "/"); print a[1] " (" $2 ")"}' | paste -sd ', ' - 2>/dev/null || true)

  if [ -z "$ALL_IPS" ]; then
    ALL_IPS=$(hostname -I 2>/dev/null | xargs || echo "N/A")
  fi
  if [ -z "$PRIMARY_IP" ]; then
    PRIMARY_IP=$(printf '%s' "$ALL_IPS" | awk '{print $1}')
  fi

  UP_TIME=$(uptime -p 2>/dev/null | sed 's/^up //' || uptime | awk -F',' '{print $1}')

  SAVE_COUNT=0
  if [ -d "$SAVES_DIR" ]; then
    SAVE_COUNT=$(find "$SAVES_DIR" -maxdepth 1 -type f -name "*.zip" | wc -l)
  fi

  read_factorio_configs
}

edit_server_settings_menu() {
  while true; do
    read_factorio_configs
    clear
    printf "%s%s=== SERVER-SETTINGS.JSON (%s) ===%s\n\n" "$C_BOLD" "$C1" "$SERVER_SETTINGS" "$C_RESET"
    printf "  %s[1]%s Server Name        : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$SRV_NAME" "$C_RESET"
    printf "  %s[2]%s Description        : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$SRV_DESC" "$C_RESET"
    printf "  %s[3]%s Max Players        : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$SRV_MAXP" "$C_RESET"
    printf "  %s[4]%s Public Visibility  : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$SRV_VIS" "$C_RESET"
    printf "  %s[5]%s Open raw file in editor\n" "$C_BOLD" "$C_RESET"
    printf "  %s[b]%s Back\n\n" "$C_BOLD" "$C_RESET"

    printf "%sSelect option: %s" "$C_BOLD" "$C_RESET"
    read -r opt || return

    case "$opt" in
      1)
        printf "New server name: "
        read -r v || true
        [ -n "${v:-}" ] && json_set_val "$SERVER_SETTINGS" "name" "$v" 0
        ;;
      2)
        printf "New description: "
        read -r v || true
        [ -n "${v:-}" ] && json_set_val "$SERVER_SETTINGS" "description" "$v" 0
        ;;
      3)
        printf "New max_players (number, e.g. 8): "
        read -r v || true
        case "$v" in
          ''|*[!0-9]*) printf "%sMust be a number.%s\n" "$C_RED" "$C_RESET"; sleep 1 ;;
          *) json_set_val "$SERVER_SETTINGS" "max_players" "$v" 1 ;;
        esac
        ;;
      4)
        printf "Set public visibility (true or false): "
        read -r v || true
        case "$v" in
          true|false) json_set_val "$SERVER_SETTINGS" "public" "$v" 1 ;;
          *) printf "%sEnter true or false.%s\n" "$C_RED" "$C_RESET"; sleep 1 ;;
        esac
        ;;
      5)
        if [ -f "$SERVER_SETTINGS" ]; then
          ed="${EDITOR:-}"
          [ -z "$ed" ] && { command -v nano >/dev/null 2>&1 && ed="nano" || ed="vi"; }
          "$ed" "$SERVER_SETTINGS"
        fi
        ;;
      b|B) return ;;
    esac
  done
}

edit_map_gen_menu() {
  while true; do
    read_factorio_configs
    clear
    printf "%s%s=== MAP-GEN-SETTINGS.JSON (%s) ===%s\n\n" "$C_BOLD" "$C1" "$MAP_GEN_SETTINGS" "$C_RESET"
    printf "  %s[1]%s Seed               : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$MAP_SEED" "$C_RESET"
    printf "  %s[2]%s Width              : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$MAP_W" "$C_RESET"
    printf "  %s[3]%s Height             : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$MAP_H" "$C_RESET"
    printf "  %s[4]%s Peaceful Mode      : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$MAP_PEACE" "$C_RESET"
    printf "  %s[5]%s Open raw file in editor\n" "$C_BOLD" "$C_RESET"
    printf "  %s[b]%s Back\n\n" "$C_BOLD" "$C_RESET"

    printf "%sSelect option: %s" "$C_BOLD" "$C_RESET"
    read -r opt || return

    case "$opt" in
      1)
        printf "New seed (number or null for random): "
        read -r v || true
        if [ "$v" = "null" ]; then
          json_set_val "$MAP_GEN_SETTINGS" "seed" "null" 1
        else
          case "$v" in
            ''|*[!0-9]*) printf "%sEnter a number or null.%s\n" "$C_RED" "$C_RESET"; sleep 1 ;;
            *) json_set_val "$MAP_GEN_SETTINGS" "seed" "$v" 1 ;;
          esac
        fi
        ;;
      2)
        printf "New width (number, 0 = infinite): "
        read -r v || true
        case "$v" in
          ''|*[!0-9]*) printf "%sMust be a number.%s\n" "$C_RED" "$C_RESET"; sleep 1 ;;
          *) json_set_val "$MAP_GEN_SETTINGS" "width" "$v" 1 ;;
        esac
        ;;
      3)
        printf "New height (number, 0 = infinite): "
        read -r v || true
        case "$v" in
          ''|*[!0-9]*) printf "%sMust be a number.%s\n" "$C_RED" "$C_RESET"; sleep 1 ;;
          *) json_set_val "$MAP_GEN_SETTINGS" "height" "$v" 1 ;;
        esac
        ;;
      4)
        printf "Set peaceful_mode (true or false): "
        read -r v || true
        case "$v" in
          true|false) json_set_val "$MAP_GEN_SETTINGS" "peaceful_mode" "$v" 1 ;;
          *) printf "%sEnter true or false.%s\n" "$C_RED" "$C_RESET"; sleep 1 ;;
        esac
        ;;
      5)
        if [ -f "$MAP_GEN_SETTINGS" ]; then
          ed="${EDITOR:-}"
          [ -z "$ed" ] && { command -v nano >/dev/null 2>&1 && ed="nano" || ed="vi"; }
          "$ed" "$MAP_GEN_SETTINGS"
        fi
        ;;
      b|B) return ;;
    esac
  done
}

open_settings() {
  while true; do
    read_factorio_configs
    clear
    printf "%s%s=== LAUNCHER SETTINGS ===%s %s(Theme: #%s / #%s - %s)%s\n\n" \
      "$C_BOLD" "$C1" "$C_RESET" "$C_DIM" "$HEX_START" "$HEX_END" "$THEME_NAME" "$C_RESET"

    printf "  %s[1]%s Edit server-settings.json  (%sName:%s %s | %sMax:%s %s)\n" \
      "$C_BOLD" "$C_RESET" "$C1" "$C_RESET" "$SRV_NAME" "$C2" "$C_RESET" "$SRV_MAXP"
    printf "  %s[2]%s Edit map-gen-settings.json (%sSeed:%s %s | %sPeaceful:%s %s)\n" \
      "$C_BOLD" "$C_RESET" "$C1" "$C_RESET" "$MAP_SEED" "$C2" "$C_RESET" "$MAP_PEACE"
    printf "  %s[3]%s Saves Folder               : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$SAVES_DIR" "$C_RESET"
    printf "  %s[4]%s Data Folder                  : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$DATA_DIR" "$C_RESET"
    printf "  %s[5]%s Factorio Binary            : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$FACTORIO_BIN" "$C_RESET"
    printf "  %s[6]%s Theme Roll Mode            : %s%s%s\n" "$C_BOLD" "$C_RESET" "$C2" "$THEME_MODE" "$C_RESET"
    printf "  %s[7]%s Reroll Theme Now           : %s#%s -> #%s%s\n" "$C_BOLD" "$C_RESET" "$C1" "$HEX_START" "$HEX_END" "$C_RESET"
    printf "  %s[b]%s Back to Launcher\n\n" "$C_BOLD" "$C_RESET"

    printf "%sChoose an option: %s" "$C_BOLD" "$C_RESET"
    read -r s_choice || return

    case "$s_choice" in
      1) edit_server_settings_menu ;;
      2) edit_map_gen_menu ;;
      3)
        printf "New saves folder [%s]: " "$SAVES_DIR"
        read -r val || true
        [ -n "${val:-}" ] && SAVES_DIR="$val"
        ;;
      4)
        printf "New data folder [%s]: " "$DATA_DIR"
        read -r val || true
        if [ -n "${val:-}" ]; then
          DATA_DIR="$val"
          SERVER_SETTINGS="$DATA_DIR/server-settings.json"
          MAP_GEN_SETTINGS="$DATA_DIR/map-gen-settings.json"
        fi
        ;;
      5)
        printf "New Factorio binary path [%s]: " "$FACTORIO_BIN"
        read -r val || true
        [ -n "${val:-}" ] && FACTORIO_BIN="$val"
        ;;
      6)
        if [ "$THEME_MODE" = "random" ]; then
          printf "Pick theme to lock (1=ff930f/fff95b, 2=9bafd9/103783, 3=38ef7d/11998e, 4=c471ed/f64f59, 5=4facfe/00f2fe): "
          read -r t_pick || true
          case "$t_pick" in
            1|2|3|4|5) LOCKED_THEME="$t_pick"; THEME_MODE="locked"; pick_theme ;;
            *) printf "%sInvalid theme number.%s\n" "$C_RED" "$C_RESET"; sleep 1 ;;
          esac
        else
          THEME_MODE="random"
          pick_theme
        fi
        ;;
      7)
        THEME_MODE="random"
        pick_theme
        ;;
      b|B) return ;;
      *)
        printf "%sInvalid option.%s\n" "$C_RED" "$C_RESET"
        sleep 1
        ;;
    esac
  done
}

pick_theme

while true; do
  gather_specs
  clear

  # --- Gradient ASCII Banner ---
  printf "%s%s  _____  _    ____ _____ ___  ____  ___ ___%s\n" "$C_BOLD" "$C1" "$C_RESET"
  printf "%s%s |  ___|/ \\  / ___|_   _/ _ \\|  _ \\|_ _/ _ \\%s\n" "$C_BOLD" "$C1" "$C_RESET"
  printf "%s%s | |_  / _ \\| |     | || | | | |_) || | | | |%s\n" "$C_BOLD" "$C2" "$C_RESET"
  printf "%s%s |  _|/ ___ \\ |___  | || |_| |  _ < | | |_| |%s\n" "$C_BOLD" "$C2" "$C_RESET"
  printf "%s%s |_| /_/   \\_\\____| |_| \\___/|_| \\_\\___\\___/%s\n" "$C_BOLD" "$C2" "$C_RESET"
  printf "%s%s   [ DEDICATED SERVER LAUNCHER | %s (#%s -> #%s) ]%s\n\n" \
    "$C_BOLD" "$C1" "$THEME_NAME" "$HEX_START" "$HEX_END" "$C_RESET"

  # --- Dedicated Big Bold Local IP Box ---
  ALL_IPS_TRIM=$(printf '%s' "$ALL_IPS" | cut -c1-44)
  printf "%s%s+==========================================================================+%s\n" "$C_BOLD" "$C1" "$C_RESET"
  printf "%s%s|%s  %s%sPRIMARY IP  >>%s   %s%s%-16s%s   %sALL:%s %-25s %s%s|%s\n" \
    "$C_BOLD" "$C1" "$C_RESET" \
    "$C_BOLD" "$C_WHITE" "$C_RESET" \
    "$C_BOLD" "$C2" "$PRIMARY_IP" "$C_RESET" \
    "$C_BOLD" "$C_WHITE" "$ALL_IPS_TRIM" \
    "$C_BOLD" "$C1" "$C_RESET"
  printf "%s%s+==========================================================================+%s\n\n" "$C_BOLD" "$C1" "$C_RESET"

  # --- Server Specs & Config Panel ---
  printf "%s%s+-[ SERVER TELEMETRY & DATA CONFIG ]---------------------------------------+%s\n" "$C_DIM" "$C2" "$C_RESET"
  printf "%s|%s  %sHOST:%s     %-24s %sUPTIME:%s   %-23s %s|%s\n" \
    "$C_DIM" "$C_RESET" "$C1" "$C_RESET" "$HOST_NAME" "$C2" "$C_RESET" "$UP_TIME" "$C_DIM" "$C_RESET"
  printf "%s|%s  %sOS:%s       %-24s %sKERNEL:%s   %-23s %s|%s\n" \
    "$C_DIM" "$C_RESET" "$C1" "$C_RESET" "$OS_INFO" "$C2" "$C_RESET" "$KERNEL_VER" "$C_DIM" "$C_RESET"
  printf "%s|%s  %sCPU:%s      %-58s %s|%s\n" \
    "$C_DIM" "$C_RESET" "$C1" "$C_RESET" "${CPU_MODEL} (${CPU_CORES} cores)" "$C_DIM" "$C_RESET"
  printf "%s|%s  %sRAM:%s      %-24s %sDISK:%s     %-23s %s|%s\n" \
    "$C_DIM" "$C_RESET" "$C1" "$C_RESET" "$RAM_INFO" "$C2" "$C_RESET" "$DISK_INFO" "$C_DIM" "$C_RESET"
  printf "%s|%s  %sSRV NAME:%s %-24s %sMAX PLR:%s  %-23s %s|%s\n" \
    "$C_DIM" "$C_RESET" "$C1" "$C_RESET" "$(printf '%s' "$SRV_NAME" | cut -c1-24)" "$C2" "$C_RESET" "$SRV_MAXP" "$C_DIM" "$C_RESET"
  printf "%s|%s  %sMAP SEED:%s %-24s %sPEACEFUL:%s %-23s %s|%s\n" \
    "$C_DIM" "$C_RESET" "$C1" "$C_RESET" "$MAP_SEED" "$C2" "$C_RESET" "$MAP_PEACE" "$C_DIM" "$C_RESET"
  printf "%s%s+--------------------------------------------------------------------------+%s\n\n" "$C_DIM" "$C2" "$C_RESET"

  if [ ! -d "$SAVES_DIR" ]; then
    printf "%sError:%s Saves directory '%s' not found.\n" "$C_RED" "$C_RESET" "$SAVES_DIR"
    printf "Press %ss%s to open settings and fix the path, or %sq%s to quit: " "$C_BOLD" "$C_RESET" "$C_BOLD" "$C_RESET"
    read -r err_choice || exit 1
    case "$err_choice" in
      s|S) open_settings; continue ;;
      *) exit 1 ;;
    esac
  fi

  TMP_LIST=$(mktemp)
  find "$SAVES_DIR" -maxdepth 1 -type f -name "*.zip" -exec basename {} \; | sort -V > "$TMP_LIST"
  COUNT=$(wc -l < "$TMP_LIST")

  if [ "$COUNT" -eq 0 ]; then
    rm -f "$TMP_LIST"
    printf "%sNo .zip save files found in '%s'.%s\n" "$C_RED" "$SAVES_DIR" "$C_RESET"
    printf "Press %ss%s to open settings, or %sq%s to quit: " "$C_BOLD" "$C_RESET" "$C_BOLD" "$C_RESET"
    read -r empty_choice || exit 1
    case "$empty_choice" in
      s|S) open_settings; continue ;;
      *) exit 1 ;;
    esac
  fi

  printf "%s%s%-5s %-36s %-20s %s%s\n" "$C1" "$C_BOLD" "#" "SAVE FILE" "MODIFIED" "SIZE" "$C_RESET"
  printf "%s----------------------------------------------------------------------------%s\n" "$C_DIM" "$C_RESET"

  idx=0
  while IFS= read -r fname; do
    idx=$((idx + 1))
    fullpath="$SAVES_DIR/$fname"
    mod_date=$(stat -c "%y" "$fullpath" | cut -d'.' -f1)
    size_hr=$(numfmt --to=iec-i --suffix=B "$(stat -c "%s" "$fullpath")" 2>/dev/null || stat -c "%s" "$fullpath")
    printf "%s%-5s%s %s%-36s%s %s%-20s%s %s%s%s\n" \
      "$C1" "[$idx]" "$C_RESET" \
      "$C_BOLD" "$fname" "$C_RESET" \
      "$C_DIM" "$mod_date" "$C_RESET" \
      "$C2" "$size_hr" "$C_RESET"
  done < "$TMP_LIST"

  printf "%s----------------------------------------------------------------------------%s\n\n" "$C_DIM" "$C_RESET"

  while true; do
    printf "%sSelect a save [1-%s], %ss%s for settings, or %sq%s to quit: %s" \
      "$C_BOLD" "$COUNT" "$C1" "$C_RESET" "$C2" "$C_RESET" "$C_RESET"
    read -r choice || { rm -f "$TMP_LIST"; exit 1; }

    case "$choice" in
      s|S)
        rm -f "$TMP_LIST"
        open_settings
        break
        ;;
      q|Q)
        rm -f "$TMP_LIST"
        printf "%sExiting launcher.%s\n" "$C_DIM" "$C_RESET"
        exit 0
        ;;
      *[!0-9]*|"")
        printf "%sInvalid selection. Enter 1-%s, 's' for settings, or 'q' to quit.%s\n" "$C_RED" "$COUNT" "$C_RESET"
        ;;
      *)
        if [ "$choice" -ge 1 ] && [ "$choice" -le "$COUNT" ]; then
          selected=$(sed -n "${choice}p" "$TMP_LIST")
          rm -f "$TMP_LIST"
          save_path="$SAVES_DIR/$selected"

          if [ -f "$MAP_GEN_SETTINGS" ]; then
            printf "\n%s%sLaunching server with:%s %s%s%s\n" "$C_GREEN" "$C_BOLD" "$C_RESET" "$C2" "$save_path" "$C_RESET"
            printf "%sCommand: %s --start-server %s --server-settings %s --map-gen-settings %s%s\n\n" \
              "$C_DIM" "$FACTORIO_BIN" "$save_path" "$SERVER_SETTINGS" "$MAP_GEN_SETTINGS" "$C_RESET"
            exec "$FACTORIO_BIN" --start-server "$save_path" --server-settings "$SERVER_SETTINGS" --map-gen-settings "$MAP_GEN_SETTINGS"
          else
            printf "\n%s%sLaunching server with:%s %s%s%s\n" "$C_GREEN" "$C_BOLD" "$C_RESET" "$C2" "$save_path" "$C_RESET"
            printf "%sCommand: %s --start-server %s --server-settings %s%s\n\n" \
              "$C_DIM" "$FACTORIO_BIN" "$save_path" "$SERVER_SETTINGS" "$C_RESET"
            exec "$FACTORIO_BIN" --start-server "$save_path" --server-settings "$SERVER_SETTINGS"
          fi
        fi
        printf "%sInvalid selection. Enter a number between 1 and %s.%s\n" "$C_RED" "$COUNT" "$C_RESET"
        ;;
    esac
  done
done