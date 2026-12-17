#!/usr/bin/env sh

# ==========================================
# Multi-Server Launcher & Installer (POSIX)
# ==========================================

ROOT_DIR="."
ACTIVE_SERVER_DIR=""
CONFIG_FILE=""
PROPS_FILE=""
EULA_FILE=""

# ANSI 24-bit TrueColor Palette
C_RESET="\033[0m"
C_DIM="\033[38;2;110;120;138m"
C_WHITE="\033[38;2;238;242;248m"
C_CYAN="\033[38;2;0;240;255m"
C_PURPLE="\033[38;2;170;95;255m"
C_PINK="\033[38;2;255;75;175m"
C_GREEN="\033[38;2;75;245;130m"
C_YELLOW="\033[38;2;245;232;115m"
C_RED="\033[38;2;255;85;95m"

prompt_input() {
    printf "%s" "$1"
    IFS= read -r REPLY
}

pause_key() {
    printf "\n"
    prompt_input "  Press Enter to continue..."
}

invalid_choice() {
    printf "\n  %b[!] Invalid option '%s'. Please choose a valid option.%b\n" "$C_RED" "$1" "$C_RESET"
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
        printf "  %b[!] Neither 'wget' nor 'curl' is installed.%b\n" "$C_RED" "$C_RESET"
        return 1
    fi
}

print_art() {
    clear
    printf "\033[38;2;0;240;255m  ███╗   ███╗██╗███╗   ██╗███████╗ ██████╗██████╗  █████╗ ███████╗████████╗\033[0m\n"
    printf "\033[38;2;45;198;255m  ████╗ ████║██║████╗  ██║██╔════╝██╔════╝██╔══██╗██╔══██╗██╔════╝╚══██╔══╝\033[0m\n"
    printf "\033[38;2;105;152;255m  ██╔████╔██║██║██╔██╗ ██║█████╗  ██║     ██████╔╝███████║█████╗     ██║   \033[0m\n"
    printf "\033[38;2;165;105;240m  ██║╚██╔╝██║██║██║╚██╗██║██╔══╝  ██║     ██╔══██╗██╔══██║██╔══╝     ██║   \033[0m\n"
    printf "\033[38;2;215;82;205m  ██║ ╚═╝ ██║██║██║ ╚████║███████╗╚██████╗██║  ██║██║  ██║██║        ██║   \033[0m\n"
    printf "\033[38;2;255;75;175m  ╚═╝     ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝ ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝        ╚═╝   \033[0m\n"
}

print_banner() {
    print_art
    printf "  %b┌─────────────────────────────────────────────────────────────────────────┐%b\n" "$C_DIM" "$C_RESET"
    printf "  %b│%b  %bServer:%b %b%-18s%b %bJAR:%b %b%-14s%b %bRAM:%b %b%-9s%b %b│%b\n" \
        "$C_DIM" "$C_RESET" \
        "$C_DIM" "$C_RESET" "$C_PURPLE" "${ACTIVE_SERVER_DIR##*/}" "$C_RESET" \
        "$C_DIM" "$C_RESET" "$C_CYAN" "$JAR_FILE" "$C_RESET" \
        "$C_DIM" "$C_RESET" "$C_GREEN" "${MIN_RAM}..${MAX_RAM}" "$C_RESET" \
        "$C_DIM" "$C_RESET"
    printf "  %b└─────────────────────────────────────────────────────────────────────────┘%b\n\n" "$C_DIM" "$C_RESET"
}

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
    cat <<EOF > "$CONFIG_FILE"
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
    # Detect world folder name from server.properties if present
    lvl_name="world"
    if [ -f "${srv_dir}/server.properties" ]; then
        parsed_lvl=$(grep "^level-name=" "${srv_dir}/server.properties" | head -n 1 | cut -d'=' -f2-)
        [ -n "$parsed_lvl" ] && lvl_name="$parsed_lvl"
    fi

    save_path="${srv_dir}/${lvl_name}"
    if [ -d "$save_path" ]; then
        save_size=$(du -sh "$save_path" 2>/dev/null | cut -f1)
        # Check level.dat first, fallback to world folder mtime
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
    printf "  %b%-4s %-22s %-10s %-10s %-18s%b\n" "$C_DIM" "#" "SERVER NAME" "STATUS" "SAVE SIZE" "LAST PLAYED" "$C_RESET"
    printf "  %b─────────────────────────────────────────────────────────────────────────%b\n" "$C_DIM" "$C_RESET"

    for entry in "$ROOT_DIR"/*; do
        if [ -d "$entry" ]; then
            name="${entry%/}"
            name="${name##*/}"
            case "$name" in
                .*|"" ) continue ;;
            esac
            idx=$((idx + 1))

            status="no jar"
            status_col="$C_DIM"
            if ls "$entry"/*.jar >/dev/null 2>&1; then
                status="ready"
                status_col="$C_CYAN"
            fi

            get_folder_stats "$entry"
            printf "  %b%2d)%b  %-22s %b%-10s%b %b%-10s%b %b%-18s%b\n" \
                "$C_GREEN" "$idx" "$C_RESET" \
                "$name" \
                "$status_col" "$status" "$C_RESET" \
                "$C_YELLOW" "$save_size" "$C_RESET" \
                "$C_PURPLE" "$last_played" "$C_RESET"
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
                .*|"" ) continue ;;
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

select_server_menu() {
    while true; do
        print_art
        printf "  %b┌─────────────────────────────────────────────────────────────────────────┐%b\n" "$C_DIM" "$C_RESET"
        printf "  %b│%b                    %b▸ SERVER FOLDER SELECTOR%b                             %b│%b\n" "$C_DIM" "$C_RESET" "$C_CYAN" "$C_RESET" "$C_DIM" "$C_RESET"
        printf "  %b└─────────────────────────────────────────────────────────────────────────┘%b\n\n" "$C_DIM" "$C_RESET"

        list_server_folders
        count=$?
        if [ "$count" -eq 0 ]; then
            printf "\n  %b[!] No server folders found in this directory.%b\n" "$C_YELLOW" "$C_RESET"
        fi

        printf "\n  %b n)%b Create New Server Folder\n" "$C_PURPLE" "$C_RESET"
        printf "  %b q)%b Exit Launcher\n\n" "$C_RED" "$C_RESET"

        prompt_input "  Choose server # or option > "
        sel="$REPLY"

        case "$sel" in
            n|N)
                prompt_input "  New folder name: "
                if [ -n "$REPLY" ]; then
                    mkdir -p "${ROOT_DIR}/${REPLY}"
                    ACTIVE_SERVER_DIR="${ROOT_DIR}/${REPLY}"
                    load_server_config
                    return 0
                fi
                ;;
            q|Q)
                printf "\n  %bGoodbye!%b\n" "$C_CYAN" "$C_RESET"
                exit 0
                ;;
            *[!0-9]*|"")
                invalid_choice "$sel"
                ;;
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
        printf "  %b▸ MODS / PLUGINS MANAGER%b\n" "$C_PURPLE" "$C_RESET"
        printf "  %bFolder: %b%s%b\n" "$C_DIM" "$C_CYAN" "$mods_dir" "$C_RESET"
        printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

        mkdir -p "$mods_dir"
        mod_count=0
        for f in "$mods_dir"/*.jar "$mods_dir"/*.jar.disabled; do
            [ -f "$f" ] || continue
            mod_count=$((mod_count + 1))
            fname="${f##*/}"
            fsize=$(du -h "$f" 2>/dev/null | cut -f1)
            case "$fname" in
                *.disabled)
                    printf "  %b%2d)%b %b[OFF]%b %-36s %b(%s)%b\n" "$C_DIM" "$mod_count" "$C_RESET" "$C_RED" "$C_RESET" "$fname" "$C_DIM" "$fsize" "$C_RESET"
                    ;;
                *)
                    printf "  %b%2d)%b %b[ON] %b %-36s %b(%s)%b\n" "$C_GREEN" "$mod_count" "$C_RESET" "$C_GREEN" "$C_RESET" "$fname" "$C_DIM" "$fsize" "$C_RESET"
                    ;;
            esac
        done

        if [ "$mod_count" -eq 0 ]; then
            printf "  %bNo mods/plugins installed yet.%b\n" "$C_DIM" "$C_RESET"
        fi

        printf "\n  %b a)%b Add Mod/Plugin from URL (wget)\n" "$C_CYAN" "$C_RESET"
        printf "  %b t)%b Toggle Mod/Plugin ON/OFF\n" "$C_YELLOW" "$C_RESET"
        printf "  %b d)%b Delete Mod/Plugin\n" "$C_RED" "$C_RESET"
        printf "  %b f)%b Switch folder (mods <-> plugins)\n" "$C_PURPLE" "$C_RESET"
        printf "  %b q)%b Back to Server Menu\n\n" "$C_RED" "$C_RESET"

        prompt_input "  Select option > "
        case "$REPLY" in
            a|A)
                prompt_input "  Direct .jar download URL (or 'q' to cancel): "
                m_url="$REPLY"
                case "$m_url" in
                    ""|q|Q) continue ;;
                esac
                default_name=$(basename "$m_url" | cut -d'?' -f1)
                prompt_input "  Save as filename [default: ${default_name}]: "
                m_name="${REPLY:-$default_name}"
                case "$m_name" in
                    *.jar) ;;
                    *) m_name="${m_name}.jar" ;;
                esac
                printf "\n  %bDownloading %s ...%b\n\n" "$C_CYAN" "$m_name" "$C_RESET"
                if download_file "$m_url" "${mods_dir}/${m_name}"; then
                    printf "\n  %b[✓] Added '%s'!%b\n" "$C_GREEN" "$m_name" "$C_RESET"
                else
                    rm -f "${mods_dir}/${m_name}" 2>/dev/null
                    printf "\n  %b[!] Download failed.%b\n" "$C_RED" "$C_RESET"
                fi
                pause_key
                ;;
            t|T)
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
            d|D)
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
            f|F)
                if [ "$mods_dir" = "${ACTIVE_SERVER_DIR}/mods" ]; then
                    mods_dir="${ACTIVE_SERVER_DIR}/plugins"
                else
                    mods_dir="${ACTIVE_SERVER_DIR}/mods"
                fi
                ;;
            q|Q) return ;;
            *) invalid_choice "$REPLY" ;;
        esac
    done
}

# ==========================================
# Version Installer (Vanilla / Paper / Fabric)
# ==========================================

install_vanilla_version() {
    print_banner
    printf "  %b▸ INSTALL OFFICIAL VANILLA SERVER%b\n" "$C_GREEN" "$C_RESET"
    printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

    prompt_input "  Minecraft version (e.g., 1.21.4, 1.20.4, or 'latest'): "
    mc_ver="$REPLY"
    case "$mc_ver" in
        ""|q|Q) return ;;
    esac

    printf "\n  %bFetching Mojang version manifest...%b\n" "$C_CYAN" "$C_RESET"
    manifest=$(fetch_url "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json")
    if [ -z "$manifest" ]; then
        printf "  %b[!] Could not reach Mojang API.%b\n" "$C_RED" "$C_RESET"
        pause_key
        return
    fi

    if [ "$mc_ver" = "latest" ]; then
        mc_ver=$(printf "%s" "$manifest" | sed -n 's/.*"release": *"\([^"]*\)".*/\1/p' | head -n 1)
    fi

    ver_json_url=$(printf "%s" "$manifest" | tr '{}' '\n\n' | grep "\"id\": *\"${mc_ver}\"" | sed -n 's/.*"url": *"\([^"]*\)".*/\1/p' | head -n 1)
    if [ -z "$ver_json_url" ]; then
        printf "  %b[!] Version '%s' not found.%b\n" "$C_RED" "$mc_ver" "$C_RESET"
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
        printf "\n  %b[✓] Installed Vanilla %s as '%s'!%b\n" "$C_GREEN" "$mc_ver" "$out_name" "$C_RESET"
    else
        rm -f "$out_file" 2>/dev/null
        printf "\n  %b[!] Download failed.%b\n" "$C_RED" "$C_RESET"
    fi
    pause_key
}

install_paper_version() {
    print_banner
    printf "  %b▸ INSTALL PAPERMC SERVER%b\n" "$C_CYAN" "$C_RESET"
    printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

    prompt_input "  Minecraft version (e.g., 1.21.4, 1.20.4): "
    mc_ver="$REPLY"
    case "$mc_ver" in
        ""|q|Q) return ;;
    esac

    builds_json=$(fetch_url "https://api.papermc.io/v2/projects/paper/versions/${mc_ver}/builds")
    latest_build=$(printf "%s" "$builds_json" | sed -n 's/.*"build":\([0-9]*\).*/\1/p' | tail -n 1)
    if [ -z "$latest_build" ]; then
        printf "  %b[!] PaperMC build not found for '%s'.%b\n" "$C_RED" "$mc_ver" "$C_RESET"
        pause_key
        return
    fi

    paper_url="https://api.papermc.io/v2/projects/paper/versions/${mc_ver}/builds/${latest_build}/downloads/paper-${mc_ver}-${latest_build}.jar"
    out_name="server.jar"
    prompt_input "  Save as filename [default: server.jar]: "
    [ -n "$REPLY" ] && out_name="$REPLY"
    out_file="${ACTIVE_SERVER_DIR}/${out_name}"

    if download_file "$paper_url" "$out_file"; then
        JAR_FILE="$out_name"
        save_server_config
        printf "\n  %b[✓] Installed Paper %s (build %s) as '%s'!%b\n" "$C_GREEN" "$mc_ver" "$latest_build" "$out_name" "$C_RESET"
    else
        rm -f "$out_file" 2>/dev/null
        printf "\n  %b[!] Download failed.%b\n" "$C_RED" "$C_RESET"
    fi
    pause_key
}

install_fabric_version() {
    print_banner
    printf "  %b▸ INSTALL FABRIC SERVER%b\n" "$C_PURPLE" "$C_RESET"
    printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

    prompt_input "  Minecraft version (e.g., 1.21.4, 1.20.4): "
    mc_ver="$REPLY"
    case "$mc_ver" in
        ""|q|Q) return ;;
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
        printf "\n  %b[✓] Installed Fabric %s as '%s'!%b\n" "$C_GREEN" "$mc_ver" "$out_name" "$C_RESET"
    else
        rm -f "$out_file" 2>/dev/null
        printf "\n  %b[!] Download failed.%b\n" "$C_RED" "$C_RESET"
    fi
    pause_key
}

download_jar_menu() {
    print_banner
    printf "  %b▸ DOWNLOAD SERVER JAR (WGET)%b\n" "$C_CYAN" "$C_RESET"
    printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"

    prompt_input "  Download URL (.jar, or 'q' to cancel): "
    case "$REPLY" in
        ""|q|Q) return ;;
    esac
    url="$REPLY"

    prompt_input "  Save as filename [default: ${JAR_FILE}]: "
    out_file="${ACTIVE_SERVER_DIR}/${REPLY:-$JAR_FILE}"

    if download_file "$url" "$out_file"; then
        JAR_FILE="${out_file##*/}"
        save_server_config
        printf "\n  %b[✓] Saved '%s'.%b\n" "$C_GREEN" "$JAR_FILE" "$C_RESET"
    else
        rm -f "$out_file" 2>/dev/null
        printf "\n  %b[!] Download failed.%b\n" "$C_RED" "$C_RESET"
    fi
    pause_key
}

install_menu() {
    while true; do
        print_banner
        printf "  %b▸ INSTALL MINECRAFT SERVER BY VERSION%b\n" "$C_CYAN" "$C_RESET"
        printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
        printf "  %b 1)%b Vanilla (Official Mojang)\n" "$C_GREEN" "$C_RESET"
        printf "  %b 2)%b PaperMC (Plugins & Performance)\n" "$C_CYAN" "$C_RESET"
        printf "  %b 3)%b Fabric  (Mods)\n" "$C_PURPLE" "$C_RESET"
        printf "  %b 4)%b Custom URL (wget)\n" "$C_YELLOW" "$C_RESET"
        printf "  %b q)%b Back to Server Menu\n\n" "$C_RED" "$C_RESET"

        prompt_input "  Select server type > "
        case "$REPLY" in
            1) install_vanilla_version ;;
            2) install_paper_version ;;
            3) install_fabric_version ;;
            4) download_jar_menu ;;
            q|Q) return ;;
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
        printf "%s=%s\n" "$key" "$val" > "$PROPS_FILE"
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
        ' "$PROPS_FILE" > "$tmp_props" && mv "$tmp_props" "$PROPS_FILE"
    else
        printf "%s=%s\n" "$key" "$val" >> "$PROPS_FILE"
    fi
}

ram_menu() {
    while true; do
        print_banner
        printf "  %b▸ RAM, JVM & LAUNCHER SETTINGS%b\n" "$C_CYAN" "$C_RESET"
        printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
        printf "  %b 1)%b Min RAM (Xms)           : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$MIN_RAM" "$C_RESET"
        printf "  %b 2)%b Max RAM (Xmx)           : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$MAX_RAM" "$C_RESET"
        printf "  %b 3)%b Aikar's G1GC Flags      : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_PINK" "$USE_AIKAR_FLAGS" "$C_RESET"
        printf "  %b 4)%b Auto-Restart on Stop    : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_PINK" "$AUTO_RESTART" "$C_RESET"
        printf "  %b 5)%b Active Server JAR       : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_CYAN" "$JAR_FILE" "$C_RESET"
        printf "  %b 6)%b Console Mode (nogui)    : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_CYAN" "${GUI_MODE:-gui}" "$C_RESET"
        printf "  %b q)%b Back to Server Menu\n\n" "$C_RED" "$C_RESET"

        prompt_input "  Select option > "
        case "$REPLY" in
            1) prompt_input "  Min RAM (e.g., 2G, 4G, 4096M): "; [ -n "$REPLY" ] && MIN_RAM="$REPLY" && save_server_config ;;
            2) prompt_input "  Max RAM (e.g., 6G, 8G, 12G): "; [ -n "$REPLY" ] && MAX_RAM="$REPLY" && save_server_config ;;
            3) [ "$USE_AIKAR_FLAGS" = "true" ] && USE_AIKAR_FLAGS="false" || USE_AIKAR_FLAGS="true"; save_server_config ;;
            4) [ "$AUTO_RESTART" = "true" ] && AUTO_RESTART="false" || AUTO_RESTART="true"; save_server_config ;;
            5) prompt_input "  JAR filename (e.g., fabric-server.jar): "; [ -n "$REPLY" ] && JAR_FILE="$REPLY" && save_server_config ;;
            6) [ "$GUI_MODE" = "nogui" ] && GUI_MODE="" || GUI_MODE="nogui"; save_server_config ;;
            q|Q) return ;;
            *) invalid_choice "$REPLY" ;;
        esac
    done
}

game_settings_menu() {
    while true; do
        print_banner
        printf "  %b▸ GAME SETTINGS (server.properties)%b\n" "$C_PINK" "$C_RESET"
        printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
        printf "  %b 1)%b Gamemode              : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop gamemode survival)" "$C_RESET"
        printf "  %b 2)%b Difficulty            : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop difficulty normal)" "$C_RESET"
        printf "  %b 3)%b Hardcore              : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop hardcore false)" "$C_RESET"
        printf "  %b 4)%b PvP                   : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop pvp true)" "$C_RESET"
        printf "  %b 5)%b Max Players           : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop max-players 20)" "$C_RESET"
        printf "  %b 6)%b View Distance         : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop view-distance 10)" "$C_RESET"
        printf "  %b 7)%b Simulation Distance   : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop simulation-distance 10)" "$C_RESET"
        printf "  %b 8)%b Online Mode           : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop online-mode true)" "$C_RESET"
        printf "  %b 9)%b Whitelist             : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop white-list false)" "$C_RESET"
        printf "  %b10)%b Allow Flight          : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop allow-flight false)" "$C_RESET"
        printf "  %b11)%b Server Port           : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop server-port 25565)" "$C_RESET"
        printf "  %b12)%b MOTD                  : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_CYAN" "$(get_prop motd "A Minecraft Server")" "$C_RESET"
        printf "  %b13)%b Level Seed            : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_CYAN" "$(get_prop level-seed "")" "$C_RESET"
        printf "  %b14)%b Spawn Protection      : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop spawn-protection 16)" "$C_RESET"
        printf "  %b15)%b Command Blocks        : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop enable-command-block false)" "$C_RESET"
        printf "  %b16)%b Entity Broadcast (%%) : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop entity-broadcast-range-percentage 100)" "$C_RESET"
        printf "  %b17)%b Max World Size        : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop max-world-size 29999984)" "$C_RESET"
        printf "  %b18)%b Max Tick Time (ms)    : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop max-tick-time 60000)" "$C_RESET"
        printf "  %b19)%b RCON Settings         : %b%s%b\n" "$C_GREEN" "$C_RESET" "$C_YELLOW" "$(get_prop enable-rcon false)" "$C_RESET"
        printf "  %b q)%b Back to Server Menu\n\n" "$C_RED" "$C_RESET"

        prompt_input "  Select setting > "
        case "$REPLY" in
            1)  prompt_input "  Gamemode (survival/creative/adventure/spectator): "; set_prop "gamemode" "$REPLY" ;;
            2)  prompt_input "  Difficulty (peaceful/easy/normal/hard): "; set_prop "difficulty" "$REPLY" ;;
            3)  prompt_input "  Hardcore (true/false): "; set_prop "hardcore" "$REPLY" ;;
            4)  prompt_input "  PvP (true/false): "; set_prop "pvp" "$REPLY" ;;
            5)  prompt_input "  Max Players: "; set_prop "max-players" "$REPLY" ;;
            6)  prompt_input "  View Distance (chunks): "; set_prop "view-distance" "$REPLY" ;;
            7)  prompt_input "  Simulation Distance (chunks): "; set_prop "simulation-distance" "$REPLY" ;;
            8)  prompt_input "  Online Mode (true/false): "; set_prop "online-mode" "$REPLY" ;;
            9)  prompt_input "  Whitelist (true/false): "; set_prop "white-list" "$REPLY" ;;
            10) prompt_input "  Allow Flight (true/false): "; set_prop "allow-flight" "$REPLY" ;;
            11) prompt_input "  Server Port (default 25565): "; set_prop "server-port" "$REPLY" ;;
            12) prompt_input "  MOTD: "; set_prop "motd" "$REPLY" ;;
            13) prompt_input "  Level Seed (blank for random): "; set_prop "level-seed" "$REPLY" ;;
            14) prompt_input "  Spawn Protection radius (0 to disable): "; set_prop "spawn-protection" "$REPLY" ;;
            15) prompt_input "  Enable Command Blocks (true/false): "; set_prop "enable-command-block" "$REPLY" ;;
            16) prompt_input "  Entity Broadcast Range % (e.g., 100): "; set_prop "entity-broadcast-range-percentage" "$REPLY" ;;
            17) prompt_input "  Max World Size (default 29999984): "; set_prop "max-world-size" "$REPLY" ;;
            18) prompt_input "  Max Tick Time ms (-1 disables watchdog): "; set_prop "max-tick-time" "$REPLY" ;;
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
            q|Q) return ;;
            *) invalid_choice "$REPLY" ;;
        esac
    done
}

start_server() {
    print_banner
    jar_path="${ACTIVE_SERVER_DIR}/${JAR_FILE}"
    if [ ! -f "$jar_path" ]; then
        printf "  %b[!] JAR file '%s' not found in '%s'.%b\n" "$C_RED" "$JAR_FILE" "$ACTIVE_SERVER_DIR" "$C_RESET"
        printf "  %b    Use option 4 (Install Server) to download a version.%b\n" "$C_DIM" "$C_RESET"
        pause_key
        return
    fi

    if [ ! -f "$EULA_FILE" ] || ! grep -q "eula=true" "$EULA_FILE"; then
        printf "  %bMinecraft EULA has not been accepted yet in %s.%b\n" "$C_YELLOW" "$ACTIVE_SERVER_DIR" "$C_RESET"
        prompt_input "  Accept EULA (https://aka.ms/MinecraftEULA)? [y/N]: "
        case "$REPLY" in
            [Yy]*) printf "eula=true\n" > "$EULA_FILE" ;;
            *) return ;;
        esac
    fi

    jvm_flags=""
    if [ "$USE_AIKAR_FLAGS" = "true" ]; then
        jvm_flags="-XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:+AlwaysPreTouch -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M -XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1"
    fi

    while true; do
        printf "  %bLaunching %s in %s (%s .. %s)...%b\n\n" "$C_GREEN" "$JAR_FILE" "$ACTIVE_SERVER_DIR" "$MIN_RAM" "$MAX_RAM" "$C_RESET"
        # shellcheck disable=SC2086
        (
            cd "$ACTIVE_SERVER_DIR" && \
            java -Xms${MIN_RAM} -Xmx${MAX_RAM} ${jvm_flags} -jar "${JAR_FILE}" ${GUI_MODE}
        )

        if [ "$AUTO_RESTART" = "true" ]; then
            printf "\n  %bServer exited. Restarting in 5s (Ctrl+C to stop)...%b\n" "$C_YELLOW" "$C_RESET"
            sleep 5 || break
        else
            printf "\n  %bServer exited.%b\n" "$C_CYAN" "$C_RESET"
            pause_key
            break
        fi
    done
}

select_server_menu

while true; do
    print_banner
    printf "  %b▸ SERVER MENU%b\n" "$C_PURPLE" "$C_RESET"
    printf "  %b────────────────────────────────────────%b\n\n" "$C_DIM" "$C_RESET"
    printf "  %b 1)%b Start Server\n" "$C_GREEN" "$C_RESET"
    printf "  %b 2)%b RAM, JVM & Launcher Settings\n" "$C_CYAN" "$C_RESET"
    printf "  %b 3)%b Game Settings (server.properties)\n" "$C_PINK" "$C_RESET"
    printf "  %b 4)%b Install / Download Server Version\n" "$C_PURPLE" "$C_RESET"
    printf "  %b 5)%b Manage Mods / Plugins\n" "$C_YELLOW" "$C_RESET"
    printf "  %b q)%b Back to Folder Picker\n\n" "$C_RED" "$C_RESET"

    prompt_input "  Choose an option > "
    case "$REPLY" in
        1) start_server ;;
        2) ram_menu ;;
        3) game_settings_menu ;;
        4) install_menu ;;
        5) mods_menu ;;
        q|Q) select_server_menu ;;
        *) invalid_choice "$REPLY" ;;
    esac
done