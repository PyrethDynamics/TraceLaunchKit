#!/usr/bin/env bash
# =============================================================================
#  TraceLaunchKit — Tool Navigator
#  Copyright (c) 2026 Pyreth Dynamics — MIT License (see LICENSE.md)
#
#  Usage:
#    ./navigation.sh                 interactive category menu
#    ./navigation.sh --status        installed / missing report for every tool
#    ./navigation.sh --missing       only the missing tools
#    ./navigation.sh --list          all tool ids, grouped by category
#    ./navigation.sh --run <id>      launch one tool directly (used by launchers)
#    ./navigation.sh --install-launchers | --gnome-folders | --readmes
#    ./navigation.sh --version | --help
#
#  After setup.sh has run, the navigator is also available as `tlk`.
# =============================================================================

set -uo pipefail

_tlk_self="$(readlink -f "${BASH_SOURCE[0]}")"
_tlk_dir="$(dirname "$_tlk_self")"
if [ -f "$_tlk_dir/lib/tlk-common.sh" ]; then
    # shellcheck source=lib/tlk-common.sh
    source "$_tlk_dir/lib/tlk-common.sh"
elif [ -f "$HOME/.local/share/tracelaunchkit/lib/tlk-common.sh" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.local/share/tracelaunchkit/lib/tlk-common.sh"
else
    echo "TraceLaunchKit: lib/tlk-common.sh not found next to $_tlk_self" >&2
    exit 1
fi

# --- Colours -----------------------------------------------------------------
if [ -t 1 ] && command -v tput &>/dev/null && [ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]; then
    _C=1
else
    _C=0
fi
_tc() { if [ "$_C" = 1 ]; then tput "$@" 2>/dev/null || true; fi; }
RED="$(_tc setaf 1)";   GREEN="$(_tc setaf 2)";  YELLOW="$(_tc setaf 3)"
BLUE="$(_tc setaf 4)";  CYAN="$(_tc setaf 6)";   WHITE="$(_tc setaf 7)"
BOLD="$(_tc bold)";     DIM="$(_tc dim)";        RESET="$(_tc sgr0)"
OK="${GREEN}✓${RESET}"; NO="${RED}✗${RESET}"

_clear() { if [ -t 1 ]; then clear 2>/dev/null || true; fi; }

_header() {
    _clear
    echo ""
    echo "${BOLD}${CYAN}  ╔══════════════════════════════════════════════════════════════╗${RESET}"
    echo "${BOLD}${CYAN}  ║   ████████╗██╗     ██╗  ██╗                                  ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ╚══██╔══╝██║     ██║ ██╔╝   TraceLaunchKit                 ║${RESET}"
    echo "${BOLD}${CYAN}  ║      ██║   ██║     █████╔╝    Tool Navigator                 ║${RESET}"
    echo "${BOLD}${CYAN}  ║      ██║   ██║     ██╔═██╗    OSINT + OPSEC                  ║${RESET}"
    echo "${BOLD}${CYAN}  ║      ██║   ███████╗██║  ██╗   Debian 13 + GNOME              ║${RESET}"
    printf "${BOLD}${CYAN}  ║      ╚═╝   ╚══════╝╚═╝  ╚═╝   v%-31s║${RESET}\n" "$TLK_VERSION"
    echo "${BOLD}${CYAN}  ╚══════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
}

_pause() { echo ""; printf "%s" "${DIM}  [press Enter to return]${RESET}"; read -r _ || true; }

# --- Launching -----------------------------------------------------------------
# Interactive shell left open after a CLI tool prints its help, so the user can
# keep working with the tool. 'exit' returns to the menu (or closes a launcher).
_tool_shell() {
    local label="$1"
    local rc
    rc="$(mktemp)"
    cat > "$rc" <<RC
[ -f "\$HOME/.bashrc" ] && source "\$HOME/.bashrc"
PS1="\[\e[36m\](tlk:${label})\[\e[0m\] \w \\\$ "
rm -f "$rc"
RC
    echo ""
    echo "${DIM}  ── ${label} shell — run your commands here, type 'exit' to leave ──${RESET}"
    bash --rcfile "$rc" -i
}

_banner_for() {
    echo ""
    echo "${BOLD}${CYAN}  ┌─ ${1} ${RESET}"
    echo "${BOLD}${CYAN}  │  ${RESET}${2}"
    echo "${BOLD}${CYAN}  └──────────────────────────────────────────────────────────────${RESET}"
    echo ""
}

tlk_launch() {
    local id="$1" entry dir
    if ! entry="$(tlk_entry_by_id "$id")"; then
        echo "${RED}  [✗] Unknown tool id: $id${RESET}  (see: tlk --list)"
        return 2
    fi
    tlk_parse "$entry"
    if ! tlk_check "$TLK_E_CHECK"; then
        echo ""
        echo "${RED}  [✗] ${TLK_E_LABEL} is not installed (${TLK_E_CHECK}).${RESET}"
        echo "${DIM}      Re-run setup.sh, or check the bootstrap log for the failed step.${RESET}"
        _pause
        return 1
    fi
    case "$TLK_E_MODE" in
        gui)
            setsid -f bash -c "$TLK_E_CMD" >/dev/null 2>&1 < /dev/null \
                || nohup bash -c "$TLK_E_CMD" >/dev/null 2>&1 &
            echo "${GREEN}  [✓] Started ${TLK_E_LABEL}${RESET}"
            sleep 1
            ;;
        cli)
            _clear; _banner_for "$TLK_E_LABEL" "$TLK_E_DESC"
            ( cd "$HOME" && bash -c "$TLK_E_CMD" ) || true
            ( cd "$HOME" && _tool_shell "$TLK_E_ID" )
            ;;
        venv)
            dir="$(tlk_venv_dir "$TLK_E_CHECK")"
            _clear; _banner_for "$TLK_E_LABEL" "$TLK_E_DESC  ${DIM}(venv: $dir)${RESET}"
            (
                cd "$dir" || exit 1
                # shellcheck source=/dev/null
                source .venv/bin/activate
                bash -c "$TLK_E_CMD" || true
                _tool_shell "$TLK_E_ID"
            )
            ;;
        wait|*)
            _clear; _banner_for "$TLK_E_LABEL" "$TLK_E_DESC"
            ( cd "$HOME" && bash -c "$TLK_E_CMD" ) || true
            _pause
            ;;
    esac
    return 0
}

# --- Reports -------------------------------------------------------------------
tlk_status() {
    local only_missing="${1:-0}" c key title e total=0 have=0 line
    for c in "${TLK_CATEGORIES[@]}"; do
        key="$(tlk_field "$c" 1)"; title="$(tlk_field "$c" 2)"
        local printed=0
        for e in "${TLK_CATALOG[@]}"; do
            tlk_parse "$e"
            [ "$TLK_E_CAT" = "$key" ] || continue
            total=$((total + 1))
            if tlk_check "$TLK_E_CHECK"; then
                have=$((have + 1))
                [ "$only_missing" = 1 ] && continue
                line="  $OK  $(printf '%-22s %-24s' "$TLK_E_ID" "$TLK_E_LABEL")"
            else
                line="  $NO  $(printf '%-22s %-24s' "$TLK_E_ID" "$TLK_E_LABEL") ${DIM}${TLK_E_CHECK}${RESET}"
            fi
            if [ "$printed" = 0 ]; then echo ""; echo "${BOLD}${BLUE}$title${RESET}"; printed=1; fi
            echo "$line"
        done
    done
    echo ""
    echo "${BOLD}Installed: ${GREEN}${have}${RESET}${BOLD} / ${total}${RESET}   Missing: ${RED}$((total - have))${RESET}"
}

tlk_list() {
    local c key e
    for c in "${TLK_CATEGORIES[@]}"; do
        key="$(tlk_field "$c" 1)"
        echo "${BOLD}$(tlk_field "$c" 2)${RESET}"
        for e in "${TLK_CATALOG[@]}"; do
            tlk_parse "$e"
            [ "$TLK_E_CAT" = "$key" ] && printf '  %-22s %s\n' "$TLK_E_ID" "$TLK_E_DESC"
        done
    done
}

# --- Menus ---------------------------------------------------------------------
menu_category() {
    local key="$1" title icon e i choice
    title="$(tlk_category_field "$key" 2)"; icon="$(tlk_category_field "$key" 3)"
    local -a ids
    while true; do
        _header
        printf "${BOLD}${BLUE}  ┌─ %s  %s${RESET}\n" "$icon" "$title"
        printf "${BOLD}${BLUE}  └────────────────────────────────────────────────────────────${RESET}\n\n"
        ids=(); i=0
        for e in "${TLK_CATALOG[@]}"; do
            tlk_parse "$e"
            [ "$TLK_E_CAT" = "$key" ] || continue
            i=$((i + 1)); ids+=("$TLK_E_ID")
            local mark="$NO"; tlk_check "$TLK_E_CHECK" && mark="$OK"
            printf "  ${CYAN}%2s${RESET}  %s  ${BOLD}%-24s${RESET}  %s\n" "$i" "$mark" "$TLK_E_LABEL" "$TLK_E_DESC"
        done
        if [ "$key" = "data" ]; then
            echo ""
            echo "  ${YELLOW}ℹ  Maltego: download manually → https://www.maltego.com/downloads/${RESET}"
        fi
        echo ""
        printf "  ${DIM}%2s  %s${RESET}\n" " b" "Back to main menu"
        printf "  ${DIM}%2s  %s${RESET}\n" " q" "Quit"
        echo ""
        printf "%s" "${BOLD}${WHITE}  ❯ ${RESET}"
        read -r choice || exit 0
        choice="${choice// /}"
        case "$choice" in
            b|B|"") return ;;
            q|Q) _clear; exit 0 ;;
            *)
                if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#ids[@]}" ]; then
                    tlk_launch "${ids[$((choice - 1))]}" || true
                else
                    echo "${YELLOW}  [!] Invalid option.${RESET}"; sleep 0.8
                fi
                ;;
        esac
    done
}

menu_main() {
    local c i choice key e cnt have
    while true; do
        _header
        echo "  ${BOLD}Select a category:${RESET}"
        echo ""
        i=0
        for c in "${TLK_CATEGORIES[@]}"; do
            i=$((i + 1)); key="$(tlk_field "$c" 1)"
            cnt=0; have=0
            for e in "${TLK_CATALOG[@]}"; do
                [ "$(tlk_field "$e" 1)" = "$key" ] || continue
                cnt=$((cnt + 1))
                tlk_check "$(tlk_field "$e" 5)" && have=$((have + 1))
            done
            printf "  ${CYAN}%2s${RESET}  ${BOLD}%-34s${RESET} ${DIM}%2s/%-2s installed${RESET}\n" "$i" "$(tlk_field "$c" 2)" "$have" "$cnt"
        done
        echo ""
        printf "  ${DIM}%2s  %s${RESET}\n" " s" "Status report (all tools)"
        printf "  ${DIM}%2s  %s${RESET}\n" " q" "Quit"
        echo ""
        printf "%s" "${BOLD}${WHITE}  ❯ ${RESET}"
        read -r choice || exit 0
        choice="${choice// /}"
        case "$choice" in
            q|Q) _clear; exit 0 ;;
            s|S) _clear; tlk_status 0; _pause ;;
            *)
                if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#TLK_CATEGORIES[@]}" ]; then
                    menu_category "$(tlk_field "${TLK_CATEGORIES[$((choice - 1))]}" 1)"
                else
                    echo "${YELLOW}  [!] Invalid option.${RESET}"; sleep 0.8
                fi
                ;;
        esac
    done
}

_usage() { awk 'NR>2 && /^# =+$/ {exit} NR>2 {sub(/^# ?/, ""); print}' "$_tlk_self"; }

case "${1:-}" in
    "")                    menu_main ;;
    --status)              tlk_status 0 ;;
    --missing)             tlk_status 1 ;;
    --list)                tlk_list ;;
    --run)                 [ -n "${2:-}" ] || { _usage; exit 2; }; tlk_launch "$2" ;;
    --install-launchers)   tlk_install_launchers ;;
    --gnome-folders)       tlk_gnome_folders ;;
    --readmes)             tlk_category_readmes ;;
    --version|-V)          echo "TraceLaunchKit $TLK_VERSION" ;;
    --help|-h)             _usage ;;
    *)                     echo "Unknown option: $1"; _usage; exit 2 ;;
esac
