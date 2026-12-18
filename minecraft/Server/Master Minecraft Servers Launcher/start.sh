#!/usr/bin/env bash

# ==========================================
# Multi-Server Launcher & Installer (POSIX)
# ==========================================

ROOT_DIR="."
GLOBAL_CONF="./.launcher_global.conf"
ACTIVE_SERVER_DIR=""
CONFIG_FILE=""
PROPS_FILE=""
EULA_FILE=""

# Global Launcher Defaults
THEME="cyber"
SHOW_SPECS="true"
SHOW_BORDERS="true"

# Theme Color Slots (set by apply_theme)
C_RESET="\033[0m"
C_DIM=""
C_WHITE=""
C_PRIMARY=""
C_SECONDARY=""
C_ACCENT=""
C_OK=""
C_WARN=""
C_ERR=""
G1="" G2="" G3="" G4="" G5="" G6=""

load_global_conf() {
  if [ -f "$GLOBAL_CONF" ]; then
    . "$GLOBAL_CONF"
  fi
  : "${THEME:=cyber}"
  : "${SHOW_SPECS:=true}"
  : "${SHOW_BORDERS:=true}"
  apply_theme "$THEME"
}

save_global_conf() {
  cat <<EOF >"$GLOBAL_CONF"
THEME="$THEME"
SHOW_SPECS="$SHOW_SPECS"
SHOW_BORDERS="$SHOW_BORDERS"
EOF
}

apply_theme() {
  THEME="$1"
  case "$THEME" in
  ocean)
    C_DIM="\033[38;2;95;120;145m"
    C_WHITE="\033[38;2;230;244;255m"
    C_PRIMARY="\033[38;2;0;220;255m"
    C_SECONDARY="\033[38;2;75;155;255m"
    C_ACCENT="\033[38;2;120;255;225m"
    C_OK="\033[38;2;80;245;175m"
    C_WARN="\033[38;2;255;220;110m"
    C_ERR="\033[38;2;255;95;110m"
    G1="\033[38;2;0;255;235m"
    G2="\033[38;2;0;225;255m"
    G3="\033[38;2;35;190;255m"
    G4="\033[38;2;65;155;255m"
    G5="\033[38;2;95;120;255m"
    G6="\033[38;2;130;90;245m"
    ;;
  sunset)
    C_DIM="\033[38;2;135;110;120m"
    C_WHITE="\033[38;2;255;240;235m"
    C_PRIMARY="\033[38;2;255;140;65m"
    C_SECONDARY="\033[38;2;255;90;110m"
    C_ACCENT="\033[38;2;255;205;90m"
    C_OK="\033[38;2;120;240;140m"
    C_WARN="\033[38;2;255;215;95m"
    C_ERR="\033[38;2;255;75;85m"
    G1="\033[38;2;255;220;90m"
    G2="\033[38;2;255;180;70m"
    G3="\033[38;2;255;135;75m"
    G4="\033[38;2;255;95;95m"
    G5="\033[38;2;235;70;125m"
    G6="\033[38;2;185;55;155m"
    ;;
  matrix)
    C_DIM="\033[38;2;75;120;85m"
    C_WHITE="\033[38;2;225;255;230m"
    C_PRIMARY="\033[38;2;0;255;115m"
    C_SECONDARY="\033[38;2;45;210;95m"
    C_ACCENT="\033[38;2;140;255;165m"
    C_OK="\033[38;2;0;255;120m"
    C_WARN="\033[38;2;210;255;95m"
    C_ERR="\033[38;2;255;85;85m"
    G1="\033[38;2;180;255;185m"
    G2="\033[38;2;115;255;140m"
    G3="\033[38;2;55;240;110m"
    G4="\033[38;2;25;205;85m"
    G5="\033[38;2;15;165;65m"
    G6="\033[38;2;10;125;50m"
    ;;
  blood)
    C_DIM="\033[38;2;130;95;100m"
    C_WHITE="\033[38;2;255;235;238m"
    C_PRIMARY="\033[38;2;255;75;90m"
    C_SECONDARY="\033[38;2;215;45;75m"
    C_ACCENT="\033[38;2;255;145;120m"
    C_OK="\033[38;2;95;235;140m"
    C_WARN="\033[38;2;255;195;90m"
    C_ERR="\033[38;2;255;60;75m"
    G1="\033[38;2;255;165;135m"
    G2="\033[38;2;255;115;110m"
    G3="\033[38;2;255;75;90m"
    G4="\033[38;2;225;45;70m"
    G5="\033[38;2;180;28;55m"
    G6="\033[38;2;135;18;45m"
    ;;
  mono)
    C_DIM="\033[38;2;120;125;135m"
    C_WHITE="\033[38;2;245;247;250m"
    C_PRIMARY="\033[38;2;225;230;238m"
    C_SECONDARY="\033[38;2;175;182;194m"
    C_ACCENT="\033[38;2;255;255;255m"
    C_OK="\033[38;2;215;225;220m"
    C_WARN="\033[38;2;235;230;205m"
    C_ERR="\033[38;2;255;115;115m"
    G1="\033[38;2;255;255;255m"
    G2="\033[38;2;225;228;234m"
    G3="\033[38;2;195;200;210m"
    G4="\033[38;2;165;170;182m"
    G5="\033[38;2;135;140;154m"
    G6="\033[38;2;105;112;126m"
    ;;
  *)
    THEME="cyber"
    C_DIM="\033[38;2;115;124;142m"
    C_WHITE="\033[38;2;240;244;250m"
    C_PRIMARY="\033[38;2;0;240;255m"
    C_SECONDARY="\033[38;2;180;105;255m"
    C_ACCENT="\033[38;2;255;85;185m"
    C_OK="\033[38;2;75;245;145m"
    C_WARN="\033[38;2;255;215;95m"
    C_ERR="\033[38;2;255;80;95m"
    G1="\033[38;2;0;245;255m"
    G2="\033[38;2;55;200;255m"
    G3="\033[38;2;120;150;255m"
    G4="\033[38;2;175;105;245m"
    G5="\033[38;2;220;85;215m"
    G6="\033[38;2;255;80;180m"
    ;;
  esac
}

prompt_input() {
  printf "%s" "$1"
  IFS= read -r REPLY
}

pause_key() {
  printf "\n"
  prompt_input "  Press Enter to continue..."
}

master_quit() {
  printf "\n  %bGoodbye!%b\n" "$C_PRIMARY" "$C_RESET"
  exit 0
}

invalid_choice() {
  printf "\n  %b[!] Invalid option '%s'. Please choose a valid option.%b\n" "$C_ERR" "$1" "$C_RESET"
  sleep 1
}

fetch_url() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$1"
  else
    return 1
  fi
}

download_file() {
  url="$1"
  dest="$2"
  if command -v wget >/dev/null 2>&1; then
    wget -O "$dest" "$url"
  elif command -v curl >/dev/null 2>&1; then
    curl -fL -o "$dest" "$url"
  else
    printf "  %b[!] Neither 'wget' nor 'curl' is installed.%b\n" "$C_ERR" "$C_RESET"
    return 1
  fi
}

# Box helpers (75 chars inner width)
box_top() {
  [ "$SHOW_BORDERS" = "true" ] && printf "  %b┌───────────────────────────────────────────────────────────────────────────┐%b\n" "$C_DIM" "$C_RESET"
}

box_mid() {
  [ "$SHOW_BORDERS" = "true" ] && printf "  %b├───────────────────────────────────────────────────────────────────────────┤%b\n" "$C_DIM" "$C_RESET"
}

box_bot() {
  [ "$SHOW_BORDERS" = "true" ] && printf "  %b└───────────────────────────────────────────────────────────────────────────┘%b\n" "$C_DIM" "$C_RESET"
}

# Live System Specs & All Network IPs
SYS_CPU=""
SYS_RAM=""
SYS_DISK=""
SYS_IPS=""

collect_sys_info() {
  if [ -z "$SYS_CPU" ]; then
    if [ -r /proc/cpuinfo ]; then
      SYS_CPU=$(grep -m 1 "model name" /proc/cpuinfo | cut -d':' -f2- | sed 's/^[[:space:]]*//')
    fi
    [ -z "$SYS_CPU" ] && SYS_CPU=$(uname -m)
  fi

  if command -v free >/dev/null 2>&1; then
    SYS_RAM=$(free -h | awk '/^Mem:/ { printf "%s / %s", $3, $2 }')
  else
    SYS_RAM="N/A"
  fi

  SYS_DISK=$(df -h "$ROOT_DIR" 2>/dev/null | awk 'NR==2 { printf "%s / %s (%s)", $3, $2, $5 }')
  [ -z "$SYS_DISK" ] && SYS_DISK="N/A"

  if command -v ip >/dev/null 2>&1; then
    SYS_IPS=$(ip -4 -o addr show scope global 2>/dev/null | awk '{ split($4, a, "/"); printf "%s:%s  ", $2, a[1] }' | sed 's/[[:space:]]*$//')
  fi
  if [ -z "$SYS_IPS" ] && command -v hostname >/dev/null 2>&1; then
    SYS_IPS=$(hostname -I 2>/dev/null | tr -s ' ' | sed 's/[[:space:]]*$//')
  fi
  [ -z "$SYS_IPS" ] && SYS_IPS="none"
}

print_art() {
  clear
  printf "%b  ███╗   ███╗██╗███╗   ██╗███████╗ ██████╗██████╗  █████╗ ███████╗████████╗%b\n" "$G1" "$C_RESET"
  printf "%b  ████╗ ████║██║████╗  ██║██╔════╝██╔════╝██╔══██╗██╔══██╗██╔════╝╚══██╔══╝%b\n" "$G2" "$C_RESET"
  printf "%b  ██╔████╔██║██║██╔██╗ ██║█████╗  ██║     ██████╔╝███████║█████╗     ██║   %b\n" "$G3" "$C_RESET"
  printf "%b  ██║╚██╔╝██║██║██║╚██╗██║██╔══╝  ██║     ██╔══██╗██╔══██║██╔══╝     ██║   %b\n" "$G4" "$C_RESET"
  printf "%b  ██║ ╚═╝ ██║██║██║ ╚████║███████╗╚██████╗██║  ██║██║  ██║██║        ██║   %b\n" "$G5" "$C_RESET"
  printf "%b  ╚═╝     ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝ ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝        ╚═╝   %b\n" "$G6" "$C_RESET"
}

print_specs_panel() {
  [ "$SHOW_SPECS" != "true" ] && return
  collect_sys_info
  cpu_short=$(printf "%.58s" "$SYS_CPU")
  ip_short=$(printf "%.63s" "$SYS_IPS")
  if [ "$SHOW_BORDERS" = "true" ]; then
    printf "  %b│%b %bCPU :%b %b%-67s%b %b│%b\n" "$C_DIM" "$C_RESET" "$C_DIM" "$C_RESET" "$C_PRIMARY" "$cpu_short" "$C_RESET" "$C_DIM" "$C_RESET"
    printf "  %b│%b %bRAM :%b %b%-26s%b  %bDisk :%b %b%-31s%b %b│%b\n" "$C_DIM" "$C_RESET" "$C_DIM" "$C_RESET" "$C_OK" "$SYS_RAM" "$C_RESET" "$C_DIM" "$C_RESET" "$C_WARN" "$SYS_DISK" "$C_RESET" "$C_DIM" "$C_RESET"
    printf "  %b│%b %bIPs :%b %b%-67s%b %b│%b\n" "$C_DIM" "$C_RESET" "$C_DIM" "$C_RESET" "$C_ACCENT" "$ip_short" "$C_RESET" "$C_DIM" "$C_RESET"
  else
    printf "  %bCPU:%b %b%s%b\n" "$C_DIM" "$C_RESET" "$C_PRIMARY" "$cpu_short" "$C_RESET"
    printf "  %bRAM:%b %b%s%b   %bDisk:%b %b%s%b\n" "$C_DIM" "$C_RESET" "$C_OK" "$SYS_RAM" "$C_RESET" "$C_DIM" "$C_RESET" "$C_WARN" "$SYS_DISK" "$C_RESET"
    printf "  %bIPs:%b %b%s%b\n" "$C_DIM" "$C_RESET" "$C_ACCENT" "$ip_short" "$C_RESET"
  fi
}

print_selector_banner() {
  print_art
  box_top
  if [ "$SHOW_BORDERS" = "true" ]; then
    printf "  %b│%b                         %b▸ SERVER FOLDER SELECTOR%b                        %b│%b\n" "$C_DIM" "$C_RESET" "$C_PRIMARY" "$C_RESET" "$C_DIM" "$C_RESET"
  else
    printf "  %b▸ SERVER FOLDER SELECTOR%b\n" "$C_PRIMARY" "$C_RESET"
  fi
  if [ "$SHOW_SPECS" = "true" ]; then
    box_mid
    print_specs_panel
  fi
  box_bot
  printf "\n"
}

print_banner() {
  print_art
  srv_short=$(printf "%.17s" "${ACTIVE_SERVER_DIR##*/}")
  jar_short=$(printf "%.14s" "$JAR_FILE")
  ram_short=$(printf "%.11s" "${MIN_RAM}..${MAX_RAM}")

  box_top
  if [ "$SHOW_BORDERS" = "true" ]; then
    printf "  %b│%b %bSrv:%b %b%-17s%b  %bJAR:%b %b%-14s%b  %bAlloc:%b %b%-13s%b %b│%b\n" \
      "$C_DIM" "$C_RESET" \
      "$C_DIM" "$C_RESET" "$C_SECONDARY" "$srv_short" "$C_RESET" \
      "$C_DIM" "$C_RESET" "$C_PRIMARY" "$jar_short" "$C_RESET" \
      "$C_DIM" "$C_RESET" "$C_OK" "$ram_short" "$C_RESET" \
      "$C_DIM" "$C_RESET"
  else
    printf "  %bSrv:%b %b%s%b  %bJAR:%b %b%s%b  %bAlloc:%b %b%s%b\n" \
      "$C_DIM" "$C_RESET" "$C_SECONDARY" "$srv_short" "$C_RESET" \
      "$C_DIM" "$C_RESET" "$C_PRIMARY" "$jar_short" "$C_RESET" \
      "$C_DIM" "$C_RESET" "$C_OK" "$ram_short" "$C_RESET"
  fi
  if [ "$SHOW_SPECS" = "true" ]; then
    box_mid
    print_specs_panel
  fi
  box_bot
  printf "\n"
}

# ==========================================
# Launcher Settings Menu
# ==========================================

launcher_settings_menu() {
  while true; do
    print_art
    box_top
    if [ "$SHOW_BORDERS" = "true" ]; then
      printf "  %b│%b                           %b▸ LAUNCHER SETTINGS%b                           %b│%b\n" "$C_DIM" "$C_RESET" "$C_SECONDARY" "$C_RESET" "$C_DIM" "$C_RESET"
    else
      printf "  %b▸ LAUNCHER SETTINGS%b\n" "$C_SECONDARY" "$C_RESET"
    fi
    box_bot
    printf "\n"

    printf "  %b 1)%b Theme                    : %b%s%b\n" "$C_OK" "$C_RESET" "$C_PRIMARY" "$THEME" "$C_RESET"
    printf "  %b 2)%b Always Show Specs & IPs  : %b%s%b\n" "$C_OK" "$C_RESET" "$C_WARN" "$SHOW_SPECS" "$C_RESET"
    printf "  %b 3)%b Show Box Borders         : %b%s%b\n" "$C_OK" "$C_RESET" "$C_ACCENT" "$SHOW_BORDERS" "$C_RESET"
    printf "  %b b)%b Back\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b q)%b Quit Launcher\n\n" "$C_ERR" "$C_RESET"

    prompt_input "  Select option > "
    case "$REPLY" in
    1)
      printf "\n  %bAvailable Themes:%b\n" "$C_PRIMARY" "$C_RESET"
      printf "    1) cyber   (Cyan / Purple / Pink)\n"
      printf "    2) ocean   (Aqua / Blue / Indigo)\n"
      printf "    3) sunset  (Gold / Orange / Rose)\n"
      printf "    4) matrix  (Neon Green Shades)\n"
      printf "    5) blood   (Coral / Crimson / Dark Red)\n"
      printf "    6) mono    (Clean Grayscale)\n\n"
      prompt_input "  Choose theme # (or 'b' to cancel): "
      case "$REPLY" in
      1)
        apply_theme "cyber"
        save_global_conf
        ;;
      2)
        apply_theme "ocean"
        save_global_conf
        ;;
      3)
        apply_theme "sunset"
        save_global_conf
        ;;
      4)
        apply_theme "matrix"
        save_global_conf
        ;;
      5)
        apply_theme "blood"
        save_global_conf
        ;;
      6)
        apply_theme "mono"
        save_global_conf
        ;;
      b | B) ;;
      q | Q) master_quit ;;
      *) invalid_choice "$REPLY" ;;
      esac
      ;;
    2)
      [ "$SHOW_SPECS" = "true" ] && SHOW_SPECS="false" || SHOW_SPECS="true"
      save_global_conf
      ;;
    3)
      [ "$SHOW_BORDERS" = "true" ] && SHOW_BORDERS="false" || SHOW_BORDERS="true"
      save_global_conf
      ;;
    b | B) return ;;
    q | Q) master_quit ;;
    *) invalid_choice "$REPLY" ;;
    esac
  done
}

# ==========================================
# Per-Server Config & Folder Helpers
# ==========================================

load_server_config() {
  CONFIG_FILE="${ACTIVE_SERVER_DIR}/server_launcher.conf"
  PROPS_FILE="${ACTIVE_SERVER_DIR}/server.properties"
  EULA_FILE="${ACTIVE_SERVER_DIR}/eula.txt"

  JAR_FILE="server.jar"
  MIN_RAM="2G"
  MAX_RAM="6G"
  USE_AIKAR_FLAGS="true"
  AUTO_RESTART="true"
  GUI_MODE="nogui"

  if [ -f "$CONFIG_FILE" ]; then
    . "$CONFIG_FILE"
  fi
}

save_server_config() {
  [ -z "$CONFIG_FILE" ] && return
  cat <<EOF >"$CONFIG_FILE"
JAR_FILE="$JAR_FILE"
MIN_RAM="$MIN_RAM"
MAX_RAM="$MAX_RAM"
USE_AIKAR_FLAGS="$USE_AIKAR_FLAGS"
AUTO_RESTART="$AUTO_RESTART"
GUI_MODE="$GUI_MODE"
EOF
}

get_folder_stats() {
  srv_dir="$1"
  lvl_name="world"
  if [ -f "${srv_dir}/server.properties" ]; then
    parsed_lvl=$(grep "^level-name=" "${srv_dir}/server.properties" | head -n 1 | cut -d'=' -f2-)
    [ -n "$parsed_lvl" ] && lvl_name="$parsed_lvl"
  fi

  save_path="${srv_dir}/${lvl_name}"
  if [ -d "$save_path" ]; then
    save_size=$(du -sh "$save_path" 2>/dev/null | awk '{ print $1 }')
    [ -z "$save_size" ] && save_size="0B"
    target_file="$save_path"
    [ -f "${save_path}/level.dat" ] && target_file="${save_path}/level.dat"
    last_played=$(date -r "$target_file" "+%Y-%m-%d %H:%M" 2>/dev/null || echo "unknown")
  else
    save_size="0B"
    last_played="never"
  fi
}

list_server_folders() {
  idx=0
  printf "  %b%-4s  %-24s  %-9s  %-9s  %-16s%b\n" \
    "$C_DIM" "#" "SERVER FOLDER" "JAR" "SAVE SIZE" "LAST PLAYED" "$C_RESET"
  printf "  %b───────────────────────────────────────────────────────────────────────────%b\n" "$C_DIM" "$C_RESET"

  for entry in "$ROOT_DIR"/*; do
    if [ -d "$entry" ]; then
      name="${entry%/}"
      name="${name##*/}"
      case "$name" in
      .* | "") continue ;;
      esac
      idx=$((idx + 1))

      status="missing"
      status_col="$C_DIM"
      if ls "$entry"/*.jar >/dev/null 2>&1; then
        status="ready"
        status_col="$C_PRIMARY"
      fi

      get_folder_stats "$entry"
      disp_name=$(printf "%.24s" "$name")
      disp_size=$(printf "%.9s" "$save_size")
      disp_date=$(printf "%.16s" "$last_played")

      printf "  %b%2d)%b  %-24s  %b%-9s%b  %b%-9s%b  %b%-16s%b\n" \
        "$C_OK" "$idx" "$C_RESET" \
        "$disp_name" \
        "$status_col" "$status" "$C_RESET" \
        "$C_WARN" "$disp_size" "$C_RESET" \
        "$C_ACCENT" "$disp_date" "$C_RESET"
    fi
  done
  return "$idx"
}

get_folder_by_index() {
  target="$1"
  idx=0
  for entry in "$ROOT_DIR"/*; do
    if [ -d "$entry" ]; then
      name="${entry%/}"
      name="${name##*/}"
      case "$name" in
      .* | "") continue ;;
      esac
      idx=$((idx + 1))
      if [ "$idx" -eq "$target" ] 2>/dev/null; then
        printf "%s" "$entry"
        return 0
      fi
    fi
  done
  return 1
}

delete_server_folder_prompt() {
  prompt_input "  Enter server # to DELETE permanently (or 'b' to cancel): "
  del_idx="$REPLY"
  case "$del_idx" in
  b | B | "") return ;;
  q | Q) master_quit ;;
  *[!0-9]*)
    invalid_choice "$del_idx"; return
    ;;
  esac

  target_dir=$(get_folder_by_index "$del_idx")
  if [ -z "$target_dir" ]; then
    invalid_choice "$del_idx"
    return
  fi

  del_name="${target_dir##*/}"
  printf "\n  %b[!] WARNING: Permanently deleting '%s' and its world save!%b\n" "$C_ERR" "$del_name" "$C_RESET"
  prompt_input "  Type 'DELETE' to confirm: "
  if [ "$REPLY" = "DELETE" ]; then
    rm -rf "$target_dir"
    printf "  %b[✓] Deleted '%s'.%b\n" "$C_OK" "$del_name" "$C_RESET"
    sleep 1
  else
    printf "  %bCancelled.%b\n" "$C_WARN" "$C_RESET"
    sleep 1
  fi
}

select_server_menu() {
  while true; do
    print_selector_banner
    list_server_folders
    count=$?
    if [ "$count" -eq 0 ]; then
      printf "\n  %b[!] No server folders found in this directory.%b\n" "$C_WARN" "$C_RESET"
    fi

    printf "\n  %b───────────────────────────────────────────────────────────────────────────%b\n" "$C_DIM" "$C_RESET"
    printf "  %b n)%b Create New Server Folder\n" "$C_OK" "$C_RESET"
    printf "  %b d)%b Delete Server Folder\n" "$C_ERR" "$C_RESET"
    printf "  %b l)%b Launcher Settings (Themes / Specs / Borders)\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b q)%b Quit Launcher\n\n" "$C_ERR" "$C_RESET"

    prompt_input "  Choose server # or option > "
    sel="$REPLY"

    case "$sel" in
    n | N)
      prompt_input "  New folder name (or 'b' to cancel): "
      case "$REPLY" in
      "" | b | B) ;;
      q | Q) master_quit ;;
      *)
        mkdir -p "${ROOT_DIR}/${REPLY}"
        ACTIVE_SERVER_DIR="${ROOT_DIR}/${REPLY}"
        load_server_config
        return 0
        ;;
      esac
      ;;
    d | D) delete_server_folder_prompt ;;
    l | L) launcher_settings_menu ;;
    q | Q) master_quit ;;
    *[!0-9]* | "") invalid_choice "$sel" ;;
    *)
      chosen=$(get_folder_by_index "$sel")
      if [ -n "$chosen" ]; then
        ACTIVE_SERVER_DIR="$chosen"
        load_server_config
        return 0
      else
        invalid_choice "$sel"
      fi
      ;;
    esac
  done
}

# ==========================================
# Mods & Plugins Manager
# ==========================================

mods_menu() {
  mods_dir="${ACTIVE_SERVER_DIR}/mods"
  if [ -d "${ACTIVE_SERVER_DIR}/plugins" ] && [ ! -d "$mods_dir" ]; then
    mods_dir="${ACTIVE_SERVER_DIR}/plugins"
  fi

  while true; do
    print_banner
    printf "  %b▸ MODS / PLUGINS MANAGER%b\n" "$C_SECONDARY" "$C_RESET"
    printf "  %bFolder: %b%s%b\n" "$C_DIM" "$C_PRIMARY" "$mods_dir" "$C_RESET"
    printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

    mkdir -p "$mods_dir"
    mod_count=0
    for f in "$mods_dir"/*.jar "$mods_dir"/*.jar.disabled; do
      [ -f "$f" ] || continue
      mod_count=$((mod_count + 1))
      fname="${f##*/}"
      fsize=$(du -h "$f" 2>/dev/null | awk '{ print $1 }')
      disp_mod=$(printf "%.38s" "$fname")
      case "$fname" in
      *.disabled)
        printf "  %b%2d)%b %b[OFF]%b %-38s %b(%s)%b\n" "$C_DIM" "$mod_count" "$C_RESET" "$C_ERR" "$C_RESET" "$disp_mod" "$C_DIM" "$fsize" "$C_RESET"
        ;;
      *)
        printf "  %b%2d)%b %b[ON] %b %-38s %b(%s)%b\n" "$C_OK" "$mod_count" "$C_RESET" "$C_OK" "$C_RESET" "$disp_mod" "$C_DIM" "$fsize" "$C_RESET"
        ;;
      esac
    done

    if [ "$mod_count" -eq 0 ]; then
      printf "  %bNo mods/plugins installed yet.%b\n" "$C_DIM" "$C_RESET"
    fi

    printf "\n  %b a)%b Add Mod/Plugin from URL (wget)\n" "$C_PRIMARY" "$C_RESET"
    printf "  %b t)%b Toggle Mod/Plugin ON/OFF\n" "$C_WARN" "$C_RESET"
    printf "  %b d)%b Delete Mod/Plugin\n" "$C_ERR" "$C_RESET"
    printf "  %b f)%b Switch folder (mods <-> plugins)\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b b)%b Back\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b q)%b Quit Launcher\n\n" "$C_ERR" "$C_RESET"

    prompt_input "  Select option > "
    case "$REPLY" in
    a | A)
      prompt_input "  Direct .jar download URL (or 'b' to cancel): "
      m_url="$REPLY"
      case "$m_url" in
      "" | b | B) continue ;;
      q | Q) master_quit ;;
      esac
      default_name=$(basename "$m_url" | cut -d'?' -f1)
      prompt_input "  Save as filename [default: ${default_name}]: "
      m_name="${REPLY:-$default_name}"
      case "$m_name" in
      *.jar) ;;
      *) m_name="${m_name}.jar" ;;
      esac
      printf "\n  %bDownloading %s ...%b\n\n" "$C_PRIMARY" "$m_name" "$C_RESET"
      if download_file "$m_url" "${mods_dir}/${m_name}"; then
        printf "\n  %b[✓] Added '%s'!%b\n" "$C_OK" "$m_name" "$C_RESET"
      else
        rm -f "${mods_dir}/${m_name}" 2>/dev/null
        printf "\n  %b[!] Download failed.%b\n" "$C_ERR" "$C_RESET"
      fi
      pause_key
      ;;
    t | T)
      prompt_input "  Enter mod # to toggle ON/OFF: "
      target="$REPLY"
      i=0
      found=""
      for f in "$mods_dir"/*.jar "$mods_dir"/*.jar.disabled; do
        [ -f "$f" ] || continue
        i=$((i + 1))
        if [ "$i" -eq "$target" ] 2>/dev/null; then
          found="$f"
          break
        fi
      done
      if [ -n "$found" ]; then
        case "$found" in
        *.disabled) mv "$found" "${found%.disabled}" ;;
        *) mv "$found" "${found}.disabled" ;;
        esac
      else
        invalid_choice "$target"
      fi
      ;;
    d | D)
      prompt_input "  Enter mod # to delete: "
      target="$REPLY"
      i=0
      found=""
      for f in "$mods_dir"/*.jar "$mods_dir"/*.jar.disabled; do
        [ -f "$f" ] || continue
        i=$((i + 1))
        if [ "$i" -eq "$target" ] 2>/dev/null; then
          found="$f"
          break
        fi
      done
      if [ -n "$found" ]; then
        prompt_input "  Delete '${found##*/}'? [y/N]: "
        case "$REPLY" in
        [Yy]*) rm -f "$found" ;;
        esac
      else
        invalid_choice "$target"
      fi
      ;;
    f | F)
      if [ "$mods_dir" = "${ACTIVE_SERVER_DIR}/mods" ]; then
        mods_dir="${ACTIVE_SERVER_DIR}/plugins"
      else
        mods_dir="${ACTIVE_SERVER_DIR}/mods"
      fi
      ;;
    b | B) return ;;
    q | Q) master_quit ;;
    *) invalid_choice "$REPLY" ;;
    esac
  done
}

# ==========================================
# Version Installer (Vanilla / Paper / Fabric)
# ==========================================

install_vanilla_version() {
  print_banner
  printf "  %b▸ INSTALL OFFICIAL VANILLA SERVER%b\n" "$C_OK" "$C_RESET"
  printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

  prompt_input "  Minecraft version (e.g., 1.21.4, 1.20.4, or 'latest', 'b' back): "
  mc_ver="$REPLY"
  case "$mc_ver" in
  "" | b | B) return ;;
  q | Q) master_quit ;;
  esac

  manifest=$(fetch_url "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json")
  if [ -z "$manifest" ]; then
    printf "  %b[!] Could not reach Mojang API.%b\n" "$C_ERR" "$C_RESET"
    pause_key
    return
  fi

  [ "$mc_ver" = "latest" ] && mc_ver=$(printf "%s" "$manifest" | sed -n 's/.*"release": *"\([^"]*\)".*/\1/p' | head -n 1)
  ver_json_url=$(printf "%s" "$manifest" | tr '{}' '\n\n' | grep "\"id\": *\"${mc_ver}\"" | sed -n 's/.*"url": *"\([^"]*\)".*/\1/p' | head -n 1)
  if [ -z "$ver_json_url" ]; then
    printf "  %b[!] Version '%s' not found.%b\n" "$C_ERR" "$mc_ver" "$C_RESET"
    pause_key
    return
  fi

  ver_meta=$(fetch_url "$ver_json_url")
  server_url=$(printf "%s" "$ver_meta" | sed -n 's/.*"server": *{[^}]*"url": *"\([^"]*\)".*/\1/p' | head -n 1)
  out_name="server.jar"
  prompt_input "  Save as filename [default: server.jar]: "
  [ -n "$REPLY" ] && out_name="$REPLY"
  out_file="${ACTIVE_SERVER_DIR}/${out_name}"

  if download_file "$server_url" "$out_file"; then
    JAR_FILE="$out_name"
    save_server_config
    printf "\n  %b[✓] Installed Vanilla %s as '%s'!%b\n" "$C_OK" "$mc_ver" "$out_name" "$C_RESET"
  else
    rm -f "$out_file" 2>/dev/null
    printf "\n  %b[!] Download failed.%b\n" "$C_ERR" "$C_RESET"
  fi
  pause_key
}

install_paper_version() {
  print_banner
  printf "  %b▸ INSTALL PAPERMC SERVER%b\n" "$C_PRIMARY" "$C_RESET"
  printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

  prompt_input "  Minecraft version (e.g., 1.21.4, 26.3, 'b' back): "
  mc_ver="$REPLY"
  case "$mc_ver" in
  "" | b | B) return ;;
  q | Q) master_quit ;;
  esac

  ua="server-manager/1.0.0 (contact@example.com)"
  api_base="https://fill.papermc.io/v3/projects/paper/versions"
  api_url="${api_base}/${mc_ver}/builds"
  builds_json=$(curl -fsSL -H "User-Agent: $ua" "$api_url" 2>/dev/null)

  if [ -z "$builds_json" ] || printf "%s" "$builds_json" | grep -q '"ok":false'; then
    printf "  %b[!] PaperMC build not found for '%s'.%b\n" "$C_ERR" "$mc_ver" "$C_RESET"
    pause_key
    return
  fi

  if command -v jq >/dev/null 2>&1; then
    latest_build=$(printf "%s" "$builds_json" | jq -r '(first(.[] | select(.channel == "STABLE")) // .[0]) | .id // empty')
    paper_url=$(printf "%s" "$builds_json" | jq -r '(first(.[] | select(.channel == "STABLE")) // .[0]) | .downloads."server:default".url // empty')
  else
    latest_build=$(printf "%s" "$builds_json" | grep -o '"id":[0-9]*' | head -n 1 | cut -d':' -f2)
    paper_url=$(printf "%s" "$builds_json" | grep -o '"url":"https://[^"]*\.jar"' | head -n 1 | cut -d'"' -f4)
  fi

  if [ -z "$latest_build" ] || [ -z "$paper_url" ]; then
    printf "  %b[!] No valid PaperMC build found for '%s'.%b\n" "$C_ERR" "$mc_ver" "$C_RESET"
    pause_key
    return
  fi

  out_name="server.jar"
  prompt_input "  Save as filename [default: server.jar]: "
  [ -n "$REPLY" ] && out_name="$REPLY"
  out_file="${ACTIVE_SERVER_DIR}/${out_name}"

  if curl -fL -H "User-Agent: $ua" -o "$out_file" "$paper_url"; then
    JAR_FILE="$out_name"
    save_server_config
    printf "\n  %b[✓] Installed Paper %s (build %s) as '%s'!%b\n" "$C_OK" "$mc_ver" "$latest_build" "$out_name" "$C_RESET"
  else
    rm -f "$out_file" 2>/dev/null
    printf "\n  %b[!] Download failed.%b\n" "$C_ERR" "$C_RESET"
  fi
  pause_key
}

install_fabric_version() {
  print_banner
  printf "  %b▸ INSTALL FABRIC SERVER%b\n" "$C_SECONDARY" "$C_RESET"
  printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

  prompt_input "  Minecraft version (e.g., 1.21.4, 1.20.4, 'b' back): "
  mc_ver="$REPLY"
  case "$mc_ver" in
  "" | b | B) return ;;
  q | Q) master_quit ;;
  esac

  loader_ver=$(fetch_url "https://meta.fabricmc.net/v2/versions/loader" | sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' | head -n 1)
  inst_ver=$(fetch_url "https://meta.fabricmc.net/v2/versions/installer" | sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' | head -n 1)
  fabric_url="https://meta.fabricmc.net/v2/versions/loader/${mc_ver}/${loader_ver}/${inst_ver}/server/jar"

  out_name="fabric-server.jar"
  prompt_input "  Save as filename [default: fabric-server.jar]: "
  [ -n "$REPLY" ] && out_name="$REPLY"
  out_file="${ACTIVE_SERVER_DIR}/${out_name}"

  if download_file "$fabric_url" "$out_file"; then
    JAR_FILE="$out_name"
    save_server_config
    printf "\n  %b[✓] Installed Fabric %s as '%s'!%b\n" "$C_OK" "$mc_ver" "$out_name" "$C_RESET"
  else
    rm -f "$out_file" 2>/dev/null
    printf "\n  %b[!] Download failed.%b\n" "$C_ERR" "$C_RESET"
  fi
  pause_key
}

download_jar_menu() {
  print_banner
  printf "  %b▸ DOWNLOAD SERVER JAR (WGET)%b\n" "$C_PRIMARY" "$C_RESET"
  printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

  prompt_input "  Download URL (.jar, or 'b' to cancel): "
  case "$REPLY" in
  "" | b | B) return ;;
  q | Q) master_quit ;;
  esac
  url="$REPLY"

  prompt_input "  Save as filename [default: ${JAR_FILE}]: "
  out_file="${ACTIVE_SERVER_DIR}/${REPLY:-$JAR_FILE}"

  if download_file "$url" "$out_file"; then
    JAR_FILE="${out_file##*/}"
    save_server_config
    printf "\n  %b[✓] Saved '%s'.%b\n" "$C_OK" "$JAR_FILE" "$C_RESET"
  else
    rm -f "$out_file" 2>/dev/null
    printf "\n  %b[!] Download failed.%b\n" "$C_ERR" "$C_RESET"
  fi
  pause_key
}

install_menu() {
  while true; do
    print_banner
    printf "  %b▸ INSTALL MINECRAFT SERVER BY VERSION%b\n" "$C_PRIMARY" "$C_RESET"
    printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
    printf "  %b 1)%b Vanilla (Official Mojang)\n" "$C_OK" "$C_RESET"
    printf "  %b 2)%b PaperMC (Plugins & Performance)\n" "$C_PRIMARY" "$C_RESET"
    printf "  %b 3)%b Fabric  (Mods)\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b 4)%b Custom URL (wget)\n" "$C_WARN" "$C_RESET"
    printf "  %b b)%b Back\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b q)%b Quit Launcher\n\n" "$C_ERR" "$C_RESET"

    prompt_input "  Select server type > "
    case "$REPLY" in
    1) install_vanilla_version ;;
    2) install_paper_version ;;
    3) install_fabric_version ;;
    4) download_jar_menu ;;
    b | B) return ;;
    q | Q) master_quit ;;
    *) invalid_choice "$REPLY" ;;
    esac
  done
}

get_prop() {
  key="$1"
  default="$2"
  if [ -f "$PROPS_FILE" ]; then
    val=$(grep "^${key}=" "$PROPS_FILE" | head -n 1 | cut -d'=' -f2-)
    if [ -n "$val" ]; then
      printf "%s" "$val"
      return
    fi
  fi
  printf "%s" "$default"
}

set_prop() {
  key="$1"
  val="$2"
  if [ ! -f "$PROPS_FILE" ]; then
    printf "%s=%s\n" "$key" "$val" >"$PROPS_FILE"
  elif grep -q "^${key}=" "$PROPS_FILE"; then
    tmp_props="${PROPS_FILE}.tmp.$$"
    awk -v k="$key" -v v="$val" '
            BEGIN { replaced = 0 }
            $0 ~ ("^" k "=") {
                if (!replaced) {
                    print k "=" v;
                    replaced = 1;
                }
                next;
            }
            { print }
            END {
                if (!replaced) print k "=" v;
            }
        ' "$PROPS_FILE" >"$tmp_props" && mv "$tmp_props" "$PROPS_FILE"
  else
    printf "%s=%s\n" "$key" "$val" >>"$PROPS_FILE"
  fi
}

ram_menu() {
  while true; do
    print_banner
    printf "  %b▸ RAM, JVM & SERVER SETTINGS%b\n" "$C_PRIMARY" "$C_RESET"
    printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
    printf "  %b 1)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Min RAM (Xms)" "$C_WARN" "$MIN_RAM" "$C_RESET"
    printf "  %b 2)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Max RAM (Xmx)" "$C_WARN" "$MAX_RAM" "$C_RESET"
    printf "  %b 3)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Aikar's G1GC Flags" "$C_ACCENT" "$USE_AIKAR_FLAGS" "$C_RESET"
    printf "  %b 4)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Auto-Restart on Stop" "$C_ACCENT" "$AUTO_RESTART" "$C_RESET"
    printf "  %b 5)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Active Server JAR" "$C_PRIMARY" "$JAR_FILE" "$C_RESET"
    printf "  %b 6)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Console Mode (nogui)" "$C_PRIMARY" "${GUI_MODE:-gui}" "$C_RESET"
    printf "  %b b)%b Back\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b q)%b Quit Launcher\n\n" "$C_ERR" "$C_RESET"

    prompt_input "  Select option > "
    case "$REPLY" in
    1)
      prompt_input "  Min RAM (e.g., 2G, 4G, 4096M): "
      [ -n "$REPLY" ] && MIN_RAM="$REPLY" && save_server_config
      ;;
    2)
      prompt_input "  Max RAM (e.g., 6G, 8G, 12G): "
      [ -n "$REPLY" ] && MAX_RAM="$REPLY" && save_server_config
      ;;
    3)
      [ "$USE_AIKAR_FLAGS" = "true" ] && USE_AIKAR_FLAGS="false" || USE_AIKAR_FLAGS="true"
      save_server_config
      ;;
    4)
      [ "$AUTO_RESTART" = "true" ] && AUTO_RESTART="false" || AUTO_RESTART="true"
      save_server_config
      ;;
    5)
      prompt_input "  JAR filename (e.g., fabric-server.jar): "
      [ -n "$REPLY" ] && JAR_FILE="$REPLY" && save_server_config
      ;;
    6)
      [ "$GUI_MODE" = "nogui" ] && GUI_MODE="" || GUI_MODE="nogui"
      save_server_config
      ;;
    b | B) return ;;
    q | Q) master_quit ;;
    *) invalid_choice "$REPLY" ;;
    esac
  done
}

game_settings_menu() {
  while true; do
    print_banner
    printf "  %b▸ GAME SETTINGS (server.properties)%b\n" "$C_ACCENT" "$C_RESET"
    printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
    printf "  %b 1)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Online Mode" "$C_WARN" "$(get_prop online-mode true)" "$C_RESET"
    printf "  %b 2)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Gamemode" "$C_WARN" "$(get_prop gamemode survival)" "$C_RESET"
    printf "  %b 3)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Difficulty" "$C_WARN" "$(get_prop difficulty normal)" "$C_RESET"
    printf "  %b 4)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Hardcore" "$C_WARN" "$(get_prop hardcore false)" "$C_RESET"
    printf "  %b 5)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "PvP" "$C_WARN" "$(get_prop pvp true)" "$C_RESET"
    printf "  %b 6)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Max Players" "$C_WARN" "$(get_prop max-players 20)" "$C_RESET"
    printf "  %b 7)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "View Distance" "$C_WARN" "$(get_prop view-distance 10)" "$C_RESET"
    printf "  %b 8)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Simulation Distance" "$C_WARN" "$(get_prop simulation-distance 10)" "$C_RESET"
    printf "  %b 9)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Whitelist" "$C_WARN" "$(get_prop white-list false)" "$C_RESET"
    printf "  %b10)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Allow Flight" "$C_WARN" "$(get_prop allow-flight false)" "$C_RESET"
    printf "  %b11)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Server Port" "$C_WARN" "$(get_prop server-port 25565)" "$C_RESET"
    printf "  %b12)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "MOTD" "$C_PRIMARY" "$(get_prop motd "A Minecraft Server")" "$C_RESET"
    printf "  %b13)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Level Seed" "$C_PRIMARY" "$(get_prop level-seed "")" "$C_RESET"
    printf "  %b14)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Spawn Protection" "$C_WARN" "$(get_prop spawn-protection 16)" "$C_RESET"
    printf "  %b15)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Command Blocks" "$C_WARN" "$(get_prop enable-command-block false)" "$C_RESET"
    printf "  %b16)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Entity Broadcast (%%)" "$C_WARN" "$(get_prop entity-broadcast-range-percentage 100)" "$C_RESET"
    printf "  %b17)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Max World Size" "$C_WARN" "$(get_prop max-world-size 29999984)" "$C_RESET"
    printf "  %b18)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "Max Tick Time (ms)" "$C_WARN" "$(get_prop max-tick-time 60000)" "$C_RESET"
    printf "  %b19)%b %-24s : %b%s%b\n" "$C_OK" "$C_RESET" "RCON Settings" "$C_WARN" "$(get_prop enable-rcon false)" "$C_RESET"
    printf "  %b b)%b Back\n" "$C_SECONDARY" "$C_RESET"
    printf "  %b q)%b Quit Launcher\n\n" "$C_ERR" "$C_RESET"

    prompt_input "  Select setting > "
    case "$REPLY" in
    1)
      prompt_input "  Online Mode (true/false): "
      set_prop "online-mode" "$REPLY"
      ;;
    2)
      prompt_input "  Gamemode (survival/creative/adventure/spectator): "
      set_prop "gamemode" "$REPLY"
      ;;
    3)
      prompt_input "  Difficulty (peaceful/easy/normal/hard): "
      set_prop "difficulty" "$REPLY"
      ;;
    4)
      prompt_input "  Hardcore (true/false): "
      set_prop "hardcore" "$REPLY"
      ;;
    5)
      prompt_input "  PvP (true/false): "
      set_prop "pvp" "$REPLY"
      ;;
    6)
      prompt_input "  Max Players: "
      set_prop "max-players" "$REPLY"
      ;;
    7)
      prompt_input "  View Distance (chunks): "
      set_prop "view-distance" "$REPLY"
      ;;
    8)
      prompt_input "  Simulation Distance (chunks): "
      set_prop "simulation-distance" "$REPLY"
      ;;
    9)
      prompt_input "  Whitelist (true/false): "
      set_prop "white-list" "$REPLY"
      ;;
    10)
      prompt_input "  Allow Flight (true/false): "
      set_prop "allow-flight" "$REPLY"
      ;;
    11)
      prompt_input "  Server Port (default 25565): "
      set_prop "server-port" "$REPLY"
      ;;
    12)
      prompt_input "  MOTD: "
      set_prop "motd" "$REPLY"
      ;;
    13)
      prompt_input "  Level Seed (blank for random): "
      set_prop "level-seed" "$REPLY"
      ;;
    14)
      prompt_input "  Spawn Protection radius (0 to disable): "
      set_prop "spawn-protection" "$REPLY"
      ;;
    15)
      prompt_input "  Enable Command Blocks (true/false): "
      set_prop "enable-command-block" "$REPLY"
      ;;
    16)
      prompt_input "  Entity Broadcast Range % (e.g., 100): "
      set_prop "entity-broadcast-range-percentage" "$REPLY"
      ;;
    17)
      prompt_input "  Max World Size (default 29999984): "
      set_prop "max-world-size" "$REPLY"
      ;;
    18)
      prompt_input "  Max Tick Time ms (-1 disables watchdog): "
      set_prop "max-tick-time" "$REPLY"
      ;;
    19)
      prompt_input "  Enable RCON (true/false): "
      r_en="$REPLY"
      set_prop "enable-rcon" "$r_en"
      if [ "$r_en" = "true" ]; then
        prompt_input "  RCON Port [25575]: "
        set_prop "rcon.port" "${REPLY:-25575}"
        prompt_input "  RCON Password: "
        set_prop "rcon.password" "$REPLY"
      fi
      ;;
    b | B) return ;;
    q | Q) master_quit ;;
    *) invalid_choice "$REPLY" ;;
    esac
  done
}

start_server() {
  print_banner
  jar_path="${ACTIVE_SERVER_DIR}/${JAR_FILE}"
  if [ ! -f "$jar_path" ]; then
    printf "  %b[!] JAR file '%s' not found in '%s'.%b\n" "$C_ERR" "$JAR_FILE" "$ACTIVE_SERVER_DIR" "$C_RESET"
    printf "  %b    Use option 4 (Install Server) to download a version.%b\n" "$C_DIM" "$C_RESET"
    pause_key
    return
  fi

  if [ ! -f "$EULA_FILE" ] || ! grep -q "eula=true" "$EULA_FILE"; then
    printf "  %bMinecraft EULA has not been accepted yet in %s.%b\n" "$C_WARN" "$ACTIVE_SERVER_DIR" "$C_RESET"
    prompt_input "  Accept EULA (https://aka.ms/MinecraftEULA)? [y/N]: "
    case "$REPLY" in
    [Yy]*) printf "eula=true\n" >"$EULA_FILE" ;;
    *) return ;;
    esac
  fi

  jvm_flags=""
  if [ "$USE_AIKAR_FLAGS" = "true" ]; then
    jvm_flags="-XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:+AlwaysPreTouch -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M -XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1"
  fi

  while true; do
    printf "  %bLaunching %s in %s (%s .. %s)...%b\n\n" "$C_OK" "$JAR_FILE" "$ACTIVE_SERVER_DIR" "$MIN_RAM" "$MAX_RAM" "$C_RESET"
    # shellcheck disable=SC2086
    (
      cd "$ACTIVE_SERVER_DIR" &&
        java -Xms${MIN_RAM} -Xmx${MAX_RAM} ${jvm_flags} -jar "${JAR_FILE}" ${GUI_MODE}
    )

    if [ "$AUTO_RESTART" = "true" ]; then
      printf "\n  %bServer exited. Restarting in 5s (Ctrl+C to stop)...%b\n" "$C_WARN" "$C_RESET"
      sleep 5 || break
    else
      printf "\n  %bServer exited.%b\n" "$C_PRIMARY" "$C_RESET"
      pause_key
      break
    fi
  done
}

# Boot Sequence
load_global_conf
select_server_menu

while true; do
  print_banner
  printf "  %b▸ SERVER MENU%b\n" "$C_PRIMARY" "$C_RESET"
  printf "  %b───────────────────────────────────────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
  printf "  %b 1)%b Start Server\n" "$C_OK" "$C_RESET"
  printf "  %b 2)%b RAM, JVM & Server Settings\n" "$C_PRIMARY" "$C_RESET"
  printf "  %b 3)%b Game Settings (server.properties)\n" "$C_ACCENT" "$C_RESET"
  printf "  %b 4)%b Install / Download Server Version\n" "$C_SECONDARY" "$C_RESET"
  printf "  %b 5)%b Manage Mods / Plugins\n" "$C_WARN" "$C_RESET"
  printf "  %b l)%b Launcher Settings (Themes / Specs / Borders)\n" "$C_SECONDARY" "$C_RESET"
  printf "  %b b)%b Back to Folder Picker\n" "$C_SECONDARY" "$C_RESET"
  printf "  %b q)%b Quit Launcher\n\n" "$C_ERR" "$C_RESET"

  prompt_input "  Choose an option > "
  case "$REPLY" in
  1) start_server ;;
  2) ram_menu ;;
  3) game_settings_menu ;;
  4) install_menu ;;
  5) mods_menu ;;
  l | L) launcher_settings_menu ;;
  b | B) select_server_menu ;;
  q | Q) master_quit ;;
  *) invalid_choice "$REPLY" ;;
  esac
done