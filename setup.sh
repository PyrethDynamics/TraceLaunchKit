#!/usr/bin/env bash
# =============================================================================
#  TraceLaunchKit — OSINT + OPSEC VM bootstrap for Debian 13 (trixie) + GNOME
#  Copyright (c) 2026 Pyreth Dynamics — MIT License (see LICENSE.md)
#  https://github.com/PyrethDynamics/TraceLaunchKit
#
#  Run as your normal (sudo-capable) user, NOT as root:
#      ./setup.sh                    full install
#      ./setup.sh --list             list the numbered sections
#      ./setup.sh --only 6,7,12      run only these sections
#      ./setup.sh --skip 3,26,27     run everything except these sections
#      ./setup.sh --help
#
#  Optional environment variables:
#      MAC_SPOOF=1           randomise the primary NIC's MAC on every connect
#      TLK_HOSTNAME=name     hostname to set (default: osint-vm, "keep" = unchanged)
#      TLK_FF_TEMPLATE=1     also copy IntelTechniques' Firefox profile template
#      IT_USER / IT_PASS     IntelTechniques OSINT VM credentials (helper scripts)
#      GITHUB_TOKEN          optional, raises GitHub API rate limits for lookups
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
# shellcheck source=lib/tlk-common.sh
source "$SCRIPT_DIR/lib/tlk-common.sh"

# --- Colours -----------------------------------------------------------------
if [ -t 1 ] && command -v tput &>/dev/null && [ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]; then
    _C=1
else
    _C=0
fi
_tc() { if [ "$_C" = 1 ]; then tput "$@" 2>/dev/null || true; fi; }
RED="$(_tc setaf 1)";    GREEN="$(_tc setaf 2)";   YELLOW="$(_tc setaf 3)"
BLUE="$(_tc setaf 4)";   CYAN="$(_tc setaf 6)"
BOLD="$(_tc bold)";      DIM="$(_tc dim)";         RESET="$(_tc sgr0)"

# --- Sections -----------------------------------------------------------------
# number|title|function   (functions are defined further down)
SECTIONS=(
    "1|Pre-flight checks & legacy repo cleanup|s01_preflight"
    "2|Base system dependencies|s02_base"
    "3|GNOME desktop configuration|s03_gnome"
    "4|Browsers (Firefox ESR, Brave, Tor Browser)|s04_browsers"
    "5|Media & video tools|s05_media"
    "6|Username & social media OSINT|s06_social"
    "7|Email & breach intelligence|s07_email"
    "8|Hashing & crypto tools|s08_crypto"
    "9|Media download & archival|s09_archival"
    "10|Web recon & crawling|s10_web"
    "11|DNS & subdomain enumeration|s11_dns"
    "12|Phone number OSINT|s12_phone"
    "13|Metadata analysis|s13_metadata"
    "14|Image forensics & steganography|s14_imgfore"
    "15|Document & file analysis|s15_docs"
    "16|Network & OSINT frameworks|s16_network"
    "17|Digital forensics & memory analysis|s17_forensics"
    "18|Geolocation & mapping|s18_geo"
    "19|Dark web & anonymity|s19_darkweb"
    "20|OPSEC & privacy hardening|s20_opsec"
    "21|Data wrangling & link analysis|s21_data"
    "22|Screen recording & documentation|s22_screen"
    "23|CyberChef (offline)|s23_cyberchef"
    "24|Firefox ESR extensions & policies|s24_firefox"
    "25|IntelTechniques helper scripts (optional)|s25_helpers"
    "26|Navigator, launchers & category READMEs|s26_launchers"
    "27|GNOME dock favourites & app folders|s27_gnome_layout"
    "28|Final system update & cleanup|s28_final"
)
_SECTION_TOTAL=${#SECTIONS[@]}

usage() { awk 'NR>2 && /^# =+$/ {exit} NR>2 {sub(/^# ?/, ""); print}' "${BASH_SOURCE[0]}"; }

ONLY=""; SKIP=""
while [ $# -gt 0 ]; do
    case "$1" in
        --only)  ONLY="${2:-}"; shift 2 ;;
        --skip)  SKIP="${2:-}"; shift 2 ;;
        --list)  for s in "${SECTIONS[@]}"; do IFS='|' read -r n t _ <<< "$s"; printf '%3s  %s\n' "$n" "$t"; done; exit 0 ;;
        --version|-V) echo "TraceLaunchKit $TLK_VERSION"; exit 0 ;;
        --help|-h) usage; exit 0 ;;
        *) echo "Unknown option: $1"; usage; exit 2 ;;
    esac
done

_in_list() { case ",$2," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }
section_enabled() {
    local n="$1"
    if [ -n "$ONLY" ] && ! _in_list "$n" "${ONLY// /}"; then return 1; fi
    if [ -n "$SKIP" ] && _in_list "$n" "${SKIP// /}"; then return 1; fi
    return 0
}

# --- Safety checks -----------------------------------------------------------
if [ "$(id -u)" -eq 0 ]; then
    echo "${RED}Do not run setup.sh as root or with sudo.${RESET}"
    echo "Run it as your normal user: ./setup.sh  (it calls sudo itself when needed)"
    exit 1
fi
if ! command -v sudo >/dev/null 2>&1; then
    echo "${RED}sudo is not installed.${RESET} As root run: apt install sudo && usermod -aG sudo $USER  (then log out/in)"
    exit 1
fi

USER="${USER:-$(id -un)}"; export USER
export DEBIAN_FRONTEND=noninteractive
export GIT_TERMINAL_PROMPT=0
export GIT_ASKPASS=/bin/false
export SSH_ASKPASS=/bin/false
export PIP_DISABLE_PIP_VERSION_CHECK=1
export PIPX_DEFAULT_PYTHON="${PIPX_DEFAULT_PYTHON:-/usr/bin/python3}"

# apt-get that never prompts, keeps existing config files and waits for the
# dpkg lock (fresh VMs often run unattended-upgrades / PackageKit at boot).
APT=(sudo env DEBIAN_FRONTEND=noninteractive apt-get -y -q
     -o DPkg::Lock::Timeout=600
     -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)
apt_install() { "${APT[@]}" install "$@"; }

sudo -v
( while true; do sudo -n true 2>/dev/null; sleep 50; kill -0 "$$" 2>/dev/null || exit; done ) &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT

# --- Logging & step tracking ---------------------------------------------------
LOG_FILE="$HOME/osint-bootstrap-$(date +%Y%m%d-%H%M%S).log"
: > "$LOG_FILE"
declare -a LOG_SUCCESS=() LOG_WARN=() LOG_FAIL=()
_STEP=0
_STEP_RC=0

info()    { echo "  ${BLUE}[*]${RESET} $*" | tee -a "$LOG_FILE"; }
success() { echo "  ${GREEN}[✓]${RESET} $*" | tee -a "$LOG_FILE"; }
warn()    { echo "  ${YELLOW}[!]${RESET} $*" | tee -a "$LOG_FILE"; }
fail()    { echo "  ${RED}[✗]${RESET} $*" | tee -a "$LOG_FILE"; }

# Run a step in a subshell with errexit really active. Bash ignores `set -e`
# inside anything called from an if / && / || context, which silently hid
# failures in earlier versions — so this must only ever be called as a plain
# command, and it always returns 0 (the result goes to _STEP_RC).
# The subshell also isolates `cd` and variables.
_run_step() {
    local label="$1"; shift
    {
        echo ""
        echo "──── [$(date +%H:%M:%S)] step: $label ────"
        echo "\$ $*"
    } >> "$LOG_FILE"
    set +e
    (
        set -eE -o pipefail
        trap 'echo "[tlk] \"$label\" failed (exit $?) at: $BASH_COMMAND" >&2' ERR
        "$@"
    ) >> "$LOG_FILE" 2>&1 < /dev/null
    _STEP_RC=$?
    set -e
    return 0
}

# _track <required|optional> <label> <command...>
_track() {
    local kind="$1" label="$2"; shift 2
    _STEP=$((_STEP + 1))
    if [ "$kind" = required ]; then
        printf "  ${DIM}[%3d]${RESET}  ${BOLD}%-46s${RESET} " "$_STEP" "$label" | tee -a "$LOG_FILE"
    else
        printf "  ${DIM}[%3d]${RESET}  ${DIM}%-46s${RESET} " "$_STEP" "$label" | tee -a "$LOG_FILE"
    fi
    _run_step "$label" "$@"
    if [ "$_STEP_RC" -eq 0 ]; then
        LOG_SUCCESS+=("$label")
        printf "%s\n" "${GREEN}✓ ok${RESET}" | tee -a "$LOG_FILE"
    elif [ "$kind" = required ]; then
        LOG_FAIL+=("$label")
        printf "%s\n" "${RED}✗ FAILED${RESET}" | tee -a "$LOG_FILE"
    else
        LOG_WARN+=("$label")
        printf "%s\n" "${YELLOW}⚠ skipped${RESET}" | tee -a "$LOG_FILE"
    fi
}

# track: a required step (shown as FAILED when it does not succeed)
track()      { _track required "$@"; }
# track_warn: an optional step (shown as skipped when it does not succeed)
track_warn() { _track optional "$@"; }

section_header() {
    local num="$1"; shift
    echo "" | tee -a "$LOG_FILE"
    printf "${BOLD}${BLUE}  ┌─ §%-2s/%-2s ──────────────────────────────────────────────────┐${RESET}\n" \
        "$num" "$_SECTION_TOTAL" | tee -a "$LOG_FILE"
    printf "${BOLD}${BLUE}  │  %-58s│${RESET}\n" "$*" | tee -a "$LOG_FILE"
    printf "${BOLD}${BLUE}  └────────────────────────────────────────────────────────────┘${RESET}\n" | tee -a "$LOG_FILE"
    echo "" | tee -a "$LOG_FILE"
}

# _box_line <text with colours> <same text without colours>  (pads to the box width)
_box_line() {
    local width
    width="$(printf '%s' "$2" | LC_ALL=C.UTF-8 wc -m 2>/dev/null || echo "${#2}")"
    printf "${BOLD}${CYAN}  ║${RESET} %s%*s${BOLD}${CYAN}║${RESET}\n" "$1" "$(( 61 - width ))" ""
}

print_summary() {
    local ok=${#LOG_SUCCESS[@]} warn_ct=${#LOG_WARN[@]} fail_ct=${#LOG_FAIL[@]} item
    {
    echo ""
    echo "${BOLD}${CYAN}  ╔══════════════════════════════════════════════════════════════╗${RESET}"
    echo "${BOLD}${CYAN}  ║            TRACELAUNCHKIT BOOTSTRAP — SUMMARY                ║${RESET}"
    echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}"
    _box_line "Total steps : ${BOLD}${_STEP}${RESET}"          "Total steps : ${_STEP}"
    _box_line "${GREEN}✓ Succeeded${RESET} : ${ok}"            "✓ Succeeded : ${ok}"
    _box_line "${YELLOW}⚠ Skipped${RESET}   : ${warn_ct}"      "⚠ Skipped   : ${warn_ct}"
    _box_line "${RED}✗ Failed${RESET}    : ${fail_ct}"         "✗ Failed    : ${fail_ct}"
    echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}"
    if [ "$fail_ct" -gt 0 ]; then
        _box_line "${RED}${BOLD}FAILED STEPS (required):${RESET}" "FAILED STEPS (required):"
        for item in "${LOG_FAIL[@]}"; do _box_line "  ${RED}✗${RESET} ${item:0:55}" "  ✗ ${item:0:55}"; done
        echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}"
    fi
    if [ "$warn_ct" -gt 0 ]; then
        _box_line "${YELLOW}${BOLD}SKIPPED (optional):${RESET}" "SKIPPED (optional):"
        for item in "${LOG_WARN[@]}"; do _box_line "  ${YELLOW}⚠${RESET} ${item:0:55}" "  ⚠ ${item:0:55}"; done
        echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}"
    fi
    if [ "$fail_ct" -eq 0 ]; then
        _box_line "${GREEN}${BOLD}All required steps succeeded. ✓${RESET}" "All required steps succeeded. ✓"
    else
        _box_line "${RED}Review the log, then re-run (e.g. ./setup.sh --only N).${RESET}" "Review the log, then re-run (e.g. ./setup.sh --only N)."
    fi
    echo "${BOLD}${CYAN}  ╚══════════════════════════════════════════════════════════════╝${RESET}"
    echo "  Log file: $LOG_FILE"
    echo ""
    } | tee -a "$LOG_FILE"
}

# --- Install helpers -------------------------------------------------------------
ARCH="$(dpkg --print-architecture 2>/dev/null || echo unknown)"

# git clone, or fast-forward an existing clone (re-pointing a moved upstream)
clone_tool() {
    local url="$1" dir="$2"
    if [ -d "$dir/.git" ]; then
        git -C "$dir" remote set-url origin "$url"
        git -C "$dir" pull --ff-only --quiet || echo "warning: git pull failed for $dir (local changes?) — keeping current copy"
    else
        rm -rf "$dir"
        git clone --depth 1 --quiet "$url" "$dir"
    fi
}

# Create <dir>/.venv. py = "system" (Debian's python3) or a version such as
# "3.11" that uv downloads when Debian does not ship it.
make_venv() {
    local dir="$1" py="${2:-system}"
    if [ "$py" = "system" ]; then
        if [ ! -x "$dir/.venv/bin/python" ]; then python3 -m venv "$dir/.venv"; fi
    else
        local cur=""
        [ -x "$dir/.venv/bin/python" ] && cur="$("$dir/.venv/bin/python" -c 'import sys;print("%d.%d"%sys.version_info[:2])' 2>/dev/null || true)"
        if [ "$cur" != "$py" ]; then
            rm -rf "$dir/.venv"
            uv venv --quiet --seed --python "$py" "$dir/.venv"
        fi
    fi
    "$dir/.venv/bin/python" -m pip install --quiet -U pip setuptools wheel
}

venv_pip() { local dir="$1"; shift; "$dir/.venv/bin/python" -m pip install --quiet "$@"; }

# Install a git tool's Python dependencies into its venv
venv_install_auto() {
    local dir="$1" py="${2:-system}"
    make_venv "$dir" "$py"
    local req
    for req in requirements.txt requirements/base.txt requirements/requirements.txt REQUIREMENTS; do
        if [ -f "$dir/$req" ]; then venv_pip "$dir" -r "$dir/$req"; return 0; fi
    done
    if [ -f "$dir/pyproject.toml" ] || [ -f "$dir/setup.py" ]; then
        venv_pip "$dir" -e "$dir"; return 0
    fi
    echo "no requirements file in $dir — nothing to install"
}

# pipx install (or upgrade on re-runs). Fails the step when pipx fails.
safe_pipx() {
    local spec="$1" name="${2:-}"
    [ -n "$name" ] || name="$spec"
    local installed norm
    installed="$(pipx list --short 2>/dev/null | awk '{print $1}' | tr 'A-Z_.' 'a-z--')"
    norm="$(printf '%s' "$name" | tr 'A-Z_.' 'a-z--')"
    if grep -qxF "$norm" <<< "$installed"; then
        pipx upgrade "$name" || echo "pipx upgrade $name failed — keeping installed version"
    else
        pipx install "$spec"
    fi
}

# uv tool install with a specific Python (uv fetches that Python if needed)
uv_tool() {
    local spec="$1" py="$2"
    uv tool install --quiet --python "$py" --force "$spec"
}

# Latest stable release tag of a GitHub repo (no API needed: uses git)
gh_latest_tag() {
    local repo="$1" pattern="${2:-^v?[0-9]+(\.[0-9]+)+$}"
    git ls-remote --tags --refs "https://github.com/$repo" 2>/dev/null \
        | awk -F/ '{print $NF}' | grep -E "$pattern" | sort -V | tail -1 || true
}

# First release-asset URL of the latest release matching a regex (GitHub API).
gh_latest_asset() {
    local repo="$1" regex="$2" auth=()
    [ -n "${GITHUB_TOKEN:-}" ] && auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
    curl -fsSL --max-time 20 "${auth[@]}" "https://api.github.com/repos/$repo/releases/latest" 2>/dev/null \
        | grep -o '"browser_download_url": *"[^"]*"' | grep -o 'https://[^"]*' \
        | grep -E "$regex" | head -1 || true
}

download() { curl -fL --retry 3 --retry-delay 3 --connect-timeout 20 -o "$2" "$1"; }

# download_first <dest> <url>...  — first URL that downloads wins
download_first() {
    local dest="$1" u; shift
    for u in "$@"; do
        [ -n "$u" ] || continue
        echo "trying $u"
        download "$u" "$dest" && return 0
    done
    return 1
}

# install_release_binary <tool> <url> [fallback-url...]
# Install one binary from a .zip / .tar.gz release asset into /usr/local/bin
install_release_binary() {
    local tool="$1" tmp bin; shift
    tmp="$(mktemp -d)"
    download_first "$tmp/asset" "$@" || { rm -rf "$tmp"; return 1; }
    case "$(file -b "$tmp/asset")" in
        Zip*)              unzip -q "$tmp/asset" -d "$tmp/x" ;;
        gzip*|*tar*)       mkdir -p "$tmp/x" && tar -xzf "$tmp/asset" -C "$tmp/x" ;;
        ELF*)              mkdir -p "$tmp/x" && cp "$tmp/asset" "$tmp/x/$tool" ;;
        *) echo "$tool: unexpected download type: $(file -b "$tmp/asset")"; rm -rf "$tmp"; return 1 ;;
    esac
    bin="$(find "$tmp/x" -type f -name "$tool" | head -1)"
    [ -n "$bin" ] || { echo "$tool: binary not found in archive"; rm -rf "$tmp"; return 1; }
    sudo install -m 0755 "$bin" "/usr/local/bin/$tool"
    rm -rf "$tmp"
    "/usr/local/bin/$tool" -version >/dev/null 2>&1 || "/usr/local/bin/$tool" --version >/dev/null 2>&1 || true
}

flatpak_install() { sudo flatpak install --system --noninteractive -y flathub "$1"; }

# Persist a PATH entry for ~/.local/bin (pipx + uv tools) and use it right now
ensure_local_bin() {
    mkdir -p "$HOME/.local/bin"
    pipx ensurepath >/dev/null 2>&1 || true
    case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
}

# =============================================================================
#  Sections
# =============================================================================

s01_preflight() {
    _check_os() {
        . /etc/os-release
        echo "Detected: ${PRETTY_NAME:-unknown} ($ARCH)"
        if [ "${ID:-}" != "debian" ] || [ "${VERSION_ID:-}" != "13" ]; then
            echo "TraceLaunchKit targets Debian 13 (trixie); this is ${PRETTY_NAME:-unknown}."
            return 1
        fi
    }
    track_warn "os-is-debian-13" _check_os
    [ "$ARCH" = "amd64" ] || warn "Architecture $ARCH: some tools (Signal, Google Earth, stegseek .deb) are amd64-only."

    # any HTTP answer counts: only DNS/TLS/timeout errors mean "offline"
    _check_net() {
        local h
        for h in https://deb.debian.org/debian/ https://github.com https://pypi.org/simple/; do
            curl -sS --max-time 15 -o /dev/null "$h" || { echo "cannot reach $h"; return 1; }
        done
    }
    track "internet-connectivity" _check_net

    _check_disk() {
        local free_gb; free_gb=$(( $(df -Pk "$HOME" | awk 'NR==2{print $4}') / 1024 / 1024 ))
        echo "Free space in $HOME: ${free_gb} GB"
        [ "$free_gb" -ge 30 ] || { echo "Less than 30 GB free — the full toolkit needs ~25 GB."; return 1; }
    }
    track_warn "disk-space-30gb" _check_disk

    # v8–v11 dropped untrusted keys into trusted.gpg.d; remove them so apt
    # never trusts them globally (sn0int's repo is re-added with signed-by).
    _cleanup_legacy_repos() {
        sudo rm -f /etc/apt/sources.list.d/apt-vulns-sexy.list /etc/apt/sources.list.d/apt-vulns-xyz.list \
                   /etc/apt/trusted.gpg.d/apt-vulns-sexy.gpg /etc/apt/trusted.gpg.d/apt-vulns-xyz.gpg \
                   /etc/apt/sources.list.d/google-earth-pro.list /etc/apt/sources.list.d/google-earth-stable.list
        # Old one-line Brave/Signal entries are replaced by .sources files in §4/§20
        sudo rm -f /etc/apt/sources.list.d/brave-browser-release.list /etc/apt/sources.list.d/signal-xenial.list
        # Debian's cdrom entry breaks `apt update` on VMs installed from an ISO
        if [ -f /etc/apt/sources.list ] && grep -q '^deb cdrom:' /etc/apt/sources.list; then
            sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list
        fi
    }
    track "cleanup-legacy-repos" _cleanup_legacy_repos
}

s02_base() {
    track "apt-update" "${APT[@]}" update
    track "base-critical" apt_install \
        curl wget git unzip file ca-certificates gnupg \
        python3 python3-pip python3-venv python3-dev pipx \
        build-essential make cmake pkg-config
    local p
    for p in gettext default-jre flatpak jq sqlite3 tree htop tmux fastfetch \
             whois bind9-dnsutils net-tools traceroute iptables \
             ripgrep parallel xmlstarlet libxml2-dev libxslt1-dev libffi-dev \
             libssl-dev libjpeg-dev zlib1g-dev libgl1 libxcb-cursor0 \
             python3-testresources subversion libimage-exiftool-perl; do
        track_warn "pkg-$p" apt_install "$p"
    done

    ensure_local_bin
    track "pipx-ensurepath" pipx ensurepath
    # uv provides Python versions Debian 13 does not ship (3.11 / 3.14)
    track "uv" safe_pipx uv
    mkdir -p "$PROGRAMS_DIR/bin"
    for d in "${TLK_CATEGORY_DIRS[@]}"; do mkdir -p "$d"; done
}

s03_gnome() {
    # Debian packages instead of building extensions from git: they match
    # trixie's GNOME 48 exactly and are kept updated by apt.
    track_warn "gnome-extension-prefs" apt_install gnome-shell-extension-prefs
    track_warn "dash-to-dock"           apt_install gnome-shell-extension-dashtodock
    track_warn "desktop-icons-ng"       apt_install gnome-shell-extension-desktop-icons-ng

    if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] || ! command -v gsettings >/dev/null 2>&1; then
        warn "No GNOME session bus (SSH/TTY?) — desktop tweaks skipped. Re-run './setup.sh --only 3,27' from a GNOME terminal."
        return 0
    fi

    _enable_ext() {
        local uuid="$1"
        gnome-extensions enable "$uuid" 2>/dev/null && return 0
        # gnome-shell only rescans extensions on login: queue it via gsettings
        python3 - "$uuid" <<'PY'
import ast, subprocess, sys
uuid = sys.argv[1]
cur = subprocess.run(["gsettings", "get", "org.gnome.shell", "enabled-extensions"],
                     capture_output=True, text=True, check=True).stdout.strip().replace("@as ", "")
items = list(ast.literal_eval(cur)) if cur else []
if uuid not in items:
    items.append(uuid)
subprocess.run(["gsettings", "set", "org.gnome.shell", "enabled-extensions", str(items)], check=True)
PY
    }
    track_warn "enable-dash-to-dock"     _enable_ext dash-to-dock@micxgx.gmail.com
    track_warn "enable-desktop-icons-ng" _enable_ext ding@rastersoft.com
    track_warn "gnome-extensions-allowed" gsettings set org.gnome.shell disable-user-extensions false

    local dock="org.gnome.shell.extensions.dash-to-dock"
    track_warn "dock-settings" bash -c "
        gsettings set $dock autohide false &&
        gsettings set $dock autohide-in-fullscreen false &&
        gsettings set $dock intellihide false &&
        gsettings set $dock dash-max-icon-size 32 &&
        gsettings set $dock dock-fixed true &&
        gsettings set $dock dock-position LEFT &&
        gsettings set $dock extend-height true"

    track_warn "gsettings-dark-theme"    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    track_warn "gsettings-buttons"       gsettings set org.gnome.desktop.wm.preferences button-layout ":minimize,maximize,close"
    track_warn "gsettings-bg"            bash -c "gsettings set org.gnome.desktop.background picture-uri '' && gsettings set org.gnome.desktop.background picture-uri-dark '' && gsettings set org.gnome.desktop.background primary-color 'rgb(66, 81, 100)'"
    track_warn "gsettings-notifications" gsettings set org.gnome.desktop.notifications show-banners false
    track_warn "gsettings-idle"          gsettings set org.gnome.desktop.session idle-delay 0
    track_warn "gsettings-screensaver"   gsettings set org.gnome.desktop.screensaver lock-enabled false
    track_warn "gsettings-touchpad"      gsettings set org.gnome.desktop.peripherals.touchpad natural-scroll true
    track_warn "gsettings-mouse"         gsettings set org.gnome.desktop.peripherals.mouse natural-scroll true
    track_warn "gsettings-windows"       gsettings set org.gnome.mutter center-new-windows true
    track_warn "mask-suspend"            sudo systemctl mask suspend.target sleep.target hibernate.target hybrid-sleep.target
}

s04_browsers() {
    track "firefox-esr" apt_install firefox-esr

    _install_brave() {
        case "$ARCH" in amd64|arm64) ;; *) echo "Brave: no $ARCH build"; return 1 ;; esac
        sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg \
            https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
        sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources \
            https://brave-browser-apt-release.s3.brave.com/brave-browser.sources
        "${APT[@]}" update
        apt_install brave-browser
    }
    track "brave-browser" _install_brave

    track      "flatpak-flathub" sudo flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    track_warn "tor-browser"     flatpak_install org.torproject.torbrowser-launcher
}

s05_media() {
    track "vlc-ffmpeg" apt_install vlc ffmpeg
    track "yt-dlp"     safe_pipx yt-dlp
    track "streamlink" safe_pipx streamlink
}

# Mr.Holmes' own installer is interactive. Write the same defaults as its
# "auto-installer" mode (settings, GUI files and the Desktop display mode), but never overwrite settings the user has changed.
_mrholmes_config() {
    local d="$1"
    cd "$d"
    mkdir -p Configuration GUI/Credentials GUI/Theme GUI/Language
    if [ ! -f Configuration/Configuration.ini ]; then
        cat > Configuration/Configuration.ini <<'INI'
;THIS FILE HAS BEEN GENERATED BY TRACELAUNCHKIT (Mr.Holmes auto-installer defaults)
;CHANGE THESE VALUES TO UPDATE YOUR SETTINGS, BUT DO NOT CHANGE THE PARAMETER NAMES

[Smtp]
status = Disabled
email = None
password = None
destination = None
server = None
port = None

[Settings]
password = Holmes
api_key = None
proxy_list = Proxies/Proxy_list.txt
useragent_list = Useragents/Useragent.txt
show_logs = False
database = False
language = english
date_format = eu
INI
        rm -f Configuration/UNTILED.txt
    fi
    [ -f GUI/Credentials/Login.json ] || printf '{\n\t"Database":{\n\t\t"Status": "Deactive"\n\t}\n}\n' > GUI/Credentials/Login.json
    [ -f GUI/Credentials/Users.json ] || printf '{\n\t"Users":[\n\t\t{\n\t\t"Username": "",\n\t\t"Password": ""\n\t\t}\n\t]\n}\n' > GUI/Credentials/Users.json
    [ -f GUI/Theme/Mode.json ] || printf '{\n    "Color":{\n        "Background":"Light"\n    }\n}\n' > GUI/Theme/Mode.json
    if [ ! -f Display/Display.txt ]; then
        mkdir -p Display && echo "Desktop" > Display/Display.txt && rm -f Display/UNTILED.txt
    fi
    [ -f GUI/Language/Language.json ] || printf '{\n    "Language":{\n        "Preference":"Browser"\n    }\n}\n' > GUI/Language/Language.json
    # sanity check: the CLI reads [Settings] language at import time
    .venv/bin/python -c 'import configparser,sys; c=configparser.ConfigParser(); c.read("Configuration/Configuration.ini"); sys.exit(0 if c["Settings"]["language"] else 1)'
}

s06_social() {
    track "sherlock"    safe_pipx sherlock-project
    track "socialscan"  safe_pipx socialscan
    track "maigret"     safe_pipx maigret
    track "bdfr"        safe_pipx bdfr
    track "holehe"      safe_pipx holehe
    track "crosslinked" safe_pipx crosslinked
    track "telepathy"   safe_pipx telepathy
    # Telepathy pins an old httpx that still does `import cgi`; the cgi module
    # was removed in Python 3.13, so add the drop-in replacement package.
    track "telepathy-cgi-shim" pipx inject telepathy legacy-cgi
    track "whatsmyname" safe_pipx "git+https://github.com/C3n7ral051nt4g3ncy/WhatsMyName-Python.git" WhatsMyName-Python

    track "blackbird-clone" clone_tool https://github.com/p1ngul1n0/blackbird.git "$T_SOCIAL/blackbird"
    track "blackbird-venv"  venv_install_auto "$T_SOCIAL/blackbird"

    # Osintgram is now a local web app (FastAPI). It needs a HikerAPI key or an
    # Instagram login of your own, configured in its web UI.
    track_warn "osintgram-clone" clone_tool https://github.com/Datalux/Osintgram.git "$T_SOCIAL/Osintgram"
    track_warn "osintgram-venv"  venv_install_auto "$T_SOCIAL/Osintgram"

    _install_l2u() {
        clone_tool https://github.com/initstring/linkedin2username.git "$T_SOCIAL/linkedin2username"
        make_venv "$T_SOCIAL/linkedin2username"
        venv_pip "$T_SOCIAL/linkedin2username" "requests>=2.32" "selenium>=4.20" "urllib3>=2"
    }
    track_warn "linkedin2username" _install_l2u

    track_warn "mr-holmes-clone" clone_tool https://github.com/Lucksi/Mr.Holmes.git "$T_SOCIAL/Mr.Holmes"
    track_warn "mr-holmes-venv"  venv_install_auto "$T_SOCIAL/Mr.Holmes"
    track_warn "mr-holmes-config" _mrholmes_config "$T_SOCIAL/Mr.Holmes"

    # Removed in v12: twayback (gone from PyPI), ntscraper (Nitter shut down),
    # standalone Telepathy clone (now the `telepathy` package above).
    rm -rf "$T_SOCIAL/Telepathy" "$T_SOCIAL/WhatsMyName-Python" 2>/dev/null || true
    pipx uninstall twayback  >/dev/null 2>&1 || true
    pipx uninstall ntscraper >/dev/null 2>&1 || true
}

s07_email() {
    track "ghunt"       safe_pipx ghunt
    track "h8mail"      safe_pipx h8mail
    track "emailfinder" safe_pipx emailfinder

    _configure_h8mail() {
        cd "$HOME"
        [ -f "$HOME/h8mail_config.ini" ] || h8mail -g
        sed -i 's/^;leak-lookup_pub/leak-lookup_pub/' "$HOME/h8mail_config.ini"
    }
    track_warn "h8mail-config" _configure_h8mail

    track_warn "eyes-clone" clone_tool https://github.com/N0rz3/Eyes.git "$T_EMAIL/eyes/Eyes"
    track_warn "eyes-venv"  venv_install_auto "$T_EMAIL/eyes/Eyes"
}

s08_crypto() {
    track "search-that-hash" safe_pipx search-that-hash
    track "name-that-hash"   safe_pipx name-that-hash
    track "hashcat-john"     apt_install hashcat john
}

s09_archival() {
    track "gallery-dl"      safe_pipx gallery-dl
    track "instaloader"     safe_pipx instaloader
    track "toutatis"        safe_pipx toutatis
    track "waybackpy"       safe_pipx waybackpy
    track "waybackpack"     safe_pipx waybackpack
    track "changedetection" safe_pipx changedetection.io
    track "archivebox"      safe_pipx archivebox
    track "internetarchive" safe_pipx internetarchive

    _install_ripme() {
        local url dest="$PROGRAMS_DIR/ripme"
        url="$(gh_latest_asset RipMeApp/ripme '\.jar$')"
        [ -n "$url" ] || url="https://github.com/RipMeApp/ripme/releases/download/2.1.21-17-0d8fc72f/ripme-2.1.21-17-0d8fc72f.jar"
        mkdir -p "$dest"
        download "$url" "$dest/ripme.jar.part"
        mv -f "$dest/ripme.jar.part" "$dest/ripme.jar"
        rm -f "$HOME/Downloads/ripme.jar"   # v11 location
    }
    track "ripme" _install_ripme
}

s10_web() {
    track "httrack" apt_install httrack webhttrack

    _install_geckodriver() {
        local gd_arch tag
        case "$ARCH" in
            amd64) gd_arch="linux64" ;;
            arm64) gd_arch="linux-aarch64" ;;
            *) echo "geckodriver: unsupported arch $ARCH"; return 1 ;;
        esac
        tag="$(gh_latest_tag mozilla/geckodriver '^v[0-9]+\.[0-9]+\.[0-9]+$')"
        install_release_binary geckodriver \
            "${tag:+https://github.com/mozilla/geckodriver/releases/download/${tag}/geckodriver-${tag}-${gd_arch}.tar.gz}" \
            "https://github.com/mozilla/geckodriver/releases/download/v0.37.1/geckodriver-v0.37.1-${gd_arch}.tar.gz"
    }
    track "geckodriver" _install_geckodriver

    # EyeWitness moved to RedSiege and is now a pipx-installable package.
    track "eyewitness-deps" apt_install chromium chromium-driver xvfb
    track "eyewitness"      safe_pipx "git+https://github.com/RedSiege/EyeWitness.git" eyewitness
    rm -rf "$T_WEB/EyeWitness" 2>/dev/null || true

    track "photon-clone" clone_tool https://github.com/s0md3v/Photon.git "$T_WEB/Photon"
    track "photon-venv"  venv_install_auto "$T_WEB/Photon"

    # theHarvester now requires Python 3.14 → installed through uv.
    track "theharvester" uv_tool "git+https://github.com/laramies/theHarvester.git" 3.14
    rm -rf "$T_WEB/theHarvester" 2>/dev/null || true

    # Carbon14 is now a package (was a git clone in the email folder)
    track "carbon14" safe_pipx carbon14
    rm -rf "$T_EMAIL/Carbon14" 2>/dev/null || true
}

s11_dns() {
    _install_amass() {
        local tag
        tag="$(gh_latest_tag owasp-amass/amass '^v[0-9]+\.[0-9]+\.[0-9]+$')"
        install_release_binary amass \
            "${tag:+https://github.com/owasp-amass/amass/releases/download/${tag}/amass_Linux_${ARCH}.tar.gz}" \
            "https://github.com/owasp-amass/amass/releases/download/v5.1.3/amass_Linux_${ARCH}.tar.gz"
        rm -rf "$PROGRAMS_DIR/Amass"   # v11 location
    }
    track "amass" _install_amass

    track "sublist3r" apt_install sublist3r
    rm -rf "$T_DNS/Sublist3r" 2>/dev/null || true
    track "dnstwist"  safe_pipx dnstwist

    _install_pd() {
        local tool="$1" fallback="$2" tag
        case "$ARCH" in amd64|arm64) ;; *) echo "$tool: unsupported arch $ARCH"; return 1 ;; esac
        tag="$(gh_latest_tag "projectdiscovery/$tool" '^v[0-9]+\.[0-9]+\.[0-9]+$')"
        install_release_binary "$tool" \
            "${tag:+https://github.com/projectdiscovery/${tool}/releases/download/${tag}/${tool}_${tag#v}_linux_${ARCH}.zip}" \
            "https://github.com/projectdiscovery/${tool}/releases/download/${fallback}/${tool}_${fallback#v}_linux_${ARCH}.zip"
    }
    track "subfinder" _install_pd subfinder v2.17.0
    track "dnsx"      _install_pd dnsx      v1.3.1
    track "httpx"     _install_pd httpx     v1.13.1
}

s12_phone() {
    _install_phoneinfoga() {
        local a tag
        case "$ARCH" in amd64) a="x86_64" ;; arm64) a="arm64" ;; *) echo "phoneinfoga: unsupported arch $ARCH"; return 1 ;; esac
        tag="$(gh_latest_tag sundowndev/phoneinfoga '^v[0-9]+\.[0-9]+\.[0-9]+$')"
        install_release_binary phoneinfoga \
            "${tag:+https://github.com/sundowndev/phoneinfoga/releases/download/${tag}/phoneinfoga_Linux_${a}.tar.gz}" \
            "https://github.com/sundowndev/phoneinfoga/releases/download/v2.11.0/phoneinfoga_Linux_${a}.tar.gz"
    }
    track "phoneinfoga" _install_phoneinfoga
    # OSINT-SPY was removed in v12: unmaintained since 2020, pinned 2019
    # dependencies and its Clearbit backend has been discontinued.
    rm -rf "$T_PHONE/OSINT-SPY" 2>/dev/null || true
}

s13_metadata() {
    track "mediainfo-mat2"   apt_install mediainfo mediainfo-gui mat2
    track "xeuledoc"         safe_pipx xeuledoc
    track "metagoofil-clone" clone_tool https://github.com/opsdisk/metagoofil.git "$T_METADATA/metagoofil"
    track "metagoofil-venv"  venv_install_auto "$T_METADATA/metagoofil"
}

s14_imgfore() {
    track "steghide-binwalk-foremost" apt_install steghide binwalk foremost imagemagick exiv2
    track "stegoveritas"              safe_pipx stegoveritas
    track_warn "stegoveritas-deps"    bash -c 'yes | stegoveritas_install_deps'

    _install_stegseek() {
        if command -v stegseek >/dev/null 2>&1; then echo "stegseek already installed"; return 0; fi
        if [ "$ARCH" = "amd64" ]; then
            local tmp; tmp="$(mktemp -d)"
            if download "https://github.com/RickdeJager/stegseek/releases/download/v0.6/stegseek_0.6-1.deb" "$tmp/stegseek.deb" \
               && apt_install "$tmp/stegseek.deb"; then
                rm -rf "$tmp"; return 0
            fi
            rm -rf "$tmp"
            echo "stegseek .deb failed — building from source"
        fi
        apt_install cmake libmhash-dev libmcrypt-dev libjpeg-dev zlib1g-dev
        local src="$PROGRAMS_DIR/stegseek_build"
        clone_tool https://github.com/RickdeJager/stegseek.git "$src"
        rm -rf "$src/build" && mkdir -p "$src/build" && cd "$src/build"
        cmake .. -DCMAKE_BUILD_TYPE=Release
        make -j"$(nproc)"
        sudo make install
    }
    track_warn "stegseek" _install_stegseek

    # Sherloq pins Python 3.11 libraries (TensorFlow 2.16, pandas 1.5) → uv venv
    _install_sherloq() {
        clone_tool https://github.com/GuidoBartoli/sherloq.git "$T_IMGFORE/sherloq"
        rm -rf "$T_IMGFORE/sherloq/gui/.venv"   # v11 venv location
        make_venv "$T_IMGFORE/sherloq" 3.11
        venv_pip "$T_IMGFORE/sherloq" -r "$T_IMGFORE/sherloq/gui/requirements.txt"
    }
    track "sherloq" _install_sherloq
}

s15_docs() {
    track "poppler-qpdf-binutils" apt_install poppler-utils qpdf binutils
    track "oletools"              safe_pipx oletools
    track "tesseract-ocrmypdf"    apt_install tesseract-ocr tesseract-ocr-eng ocrmypdf
    track_warn "tesseract-all-languages" apt_install tesseract-ocr-all

    _shared_venv() {
        local dir="$1"; shift
        make_venv "$dir"
        venv_pip "$dir" "$@"
    }
    track "pdf-tools-venv"   _shared_venv "$PROGRAMS_DIR/pdf-tools-venv"   pdfminer.six pymupdf pytesseract
    track "threatintel-venv" _shared_venv "$PROGRAMS_DIR/threatintel-venv" pymisp stix2 taxii2-client praw
}

s16_network() {
    track "nmap-masscan-netdiscover" apt_install nmap masscan netdiscover

    # SpiderFoot's pinned requirements (lxml<5, cryptography<4) do not build on
    # Python 3.13 → uv-managed Python 3.11 venv.
    _install_spiderfoot() {
        clone_tool https://github.com/smicallef/spiderfoot.git "$T_FRAMEWORKS/spiderfoot"
        make_venv "$T_FRAMEWORKS/spiderfoot" 3.11
        venv_pip "$T_FRAMEWORKS/spiderfoot" -r "$T_FRAMEWORKS/spiderfoot/requirements.txt"
    }
    track "spiderfoot" _install_spiderfoot

    track "recon-ng" apt_install recon-ng
    rm -rf "$T_FRAMEWORKS/recon-ng" 2>/dev/null || true

    # sn0int is not in Debian 13; its author's signed apt repository is used,
    # scoped to this one repo with signed-by (never trusted globally).
    _install_sn0int() {
        case "$ARCH" in amd64|arm64|armhf|i386) ;; *) echo "sn0int: no $ARCH build"; return 1 ;; esac
        curl -fsSL --max-time 30 https://apt.vulns.xyz/kpcyrd.pgp \
            | gpg --dearmor | sudo tee /usr/share/keyrings/apt-vulns-xyz.gpg > /dev/null
        printf 'Types: deb\nURIs: https://apt.vulns.xyz\nSuites: stable\nComponents: main\nSigned-By: /usr/share/keyrings/apt-vulns-xyz.gpg\n' \
            | sudo tee /etc/apt/sources.list.d/apt-vulns-xyz.sources > /dev/null
        if ! "${APT[@]}" update; then
            sudo rm -f /etc/apt/sources.list.d/apt-vulns-xyz.sources
            return 1
        fi
        apt_install sn0int
    }
    track_warn "sn0int" _install_sn0int
}

s17_forensics() {
    track      "yara"      apt_install yara
    track_warn "sleuthkit" apt_install sleuthkit
    track_warn "autopsy"   apt_install autopsy

    _install_wireshark() {
        echo "wireshark-common wireshark-common/install-setuid boolean true" | sudo debconf-set-selections
        apt_install wireshark tshark
        sudo usermod -aG wireshark "$USER"
    }
    track "wireshark" _install_wireshark

    pipx uninstall volatility3 >/dev/null 2>&1 || true   # v11 installed from git
    track "volatility3" safe_pipx volatility3
}

s18_geo() {
    track_warn "qgis"     apt_install qgis
    track_warn "gdal-bin" apt_install gdal-bin

    _install_google_earth() {
        if dpkg -s google-earth-pro-stable >/dev/null 2>&1; then echo "Google Earth Pro already installed"; return 0; fi
        [ "$ARCH" = "amd64" ] || { echo "Google Earth Pro is amd64-only"; return 1; }
        local tmp; tmp="$(mktemp -d)"
        download https://dl.google.com/dl/earth/client/current/google-earth-stable_current_amd64.deb "$tmp/google-earth.deb"
        apt_install "$tmp/google-earth.deb"
        rm -rf "$tmp"
        # The .deb adds Google's apt repo; it is removed to keep apt Debian-only.
        sudo rm -f /etc/apt/sources.list.d/google-earth-pro.list /etc/apt/sources.list.d/google-earth-stable.list
    }
    track_warn "google-earth" _install_google_earth

    # GeoSpy was renamed GeoIntel and is now a package (Gemini API key needed)
    track "geointel" safe_pipx geointel
    rm -rf "$T_GEO/geospy" 2>/dev/null || true
}

s19_darkweb() {
    track      "tor-proxychains-torsocks" apt_install tor torsocks proxychains4
    track_warn "kalitorify-clone"         clone_tool https://github.com/brainfucksec/kalitorify.git "$T_DARKWEB/kalitorify"
    track_warn "onionshare"               flatpak_install org.onionshare.OnionShare
}

s20_opsec() {
    local p
    for p in ufw fail2ban firejail firetools apparmor apparmor-utils \
             auditd aide lynis rkhunter chkrootkit \
             clamav clamav-daemon clamtk secure-delete wipe; do
        track_warn "pkg-$p" apt_install "$p"
    done

    _run_freshclam() {
        sudo systemctl stop clamav-freshclam 2>/dev/null || true
        sudo freshclam
        sudo systemctl start clamav-freshclam 2>/dev/null || true
    }
    track_warn "freshclam" _run_freshclam

    _configure_ufw() {
        command -v ufw >/dev/null || apt_install ufw
        sudo ufw default deny incoming
        sudo ufw default allow outgoing
        sudo ufw --force enable
    }
    track "ufw-rules" _configure_ufw

    track "keepassxc-gocryptfs-age" apt_install keepassxc gocryptfs age

    _install_veracrypt() {
        if dpkg -s veracrypt >/dev/null 2>&1; then echo "VeraCrypt already installed"; return 0; fi
        case "$ARCH" in amd64|arm64) ;; *) echo "VeraCrypt: no Debian package for $ARCH"; return 1 ;; esac
        local tag ver tmp
        tag="$(gh_latest_tag veracrypt/VeraCrypt '^VeraCrypt_1\.[0-9]+\.[0-9]+$')"; tag="${tag:-VeraCrypt_1.26.31}"
        ver="${tag#VeraCrypt_}"; tmp="$(mktemp -d)"
        local rel="https://github.com/veracrypt/VeraCrypt/releases/download"
        download_first "$tmp/veracrypt.deb" \
            "$rel/${tag}/veracrypt-${ver}-Debian-13-${ARCH}.deb" \
            "$rel/${tag}/veracrypt-${ver}-Debian-12-${ARCH}.deb" \
            "$rel/VeraCrypt_1.26.31/veracrypt-1.26.31-Debian-13-${ARCH}.deb"
        apt_install "$tmp/veracrypt.deb"
        rm -rf "$tmp"
    }
    track_warn "veracrypt" _install_veracrypt

    track_warn "cryptomator" flatpak_install org.cryptomator.Cryptomator
    track_warn "element"     flatpak_install im.riot.Riot

    echo "macchanger macchanger/automatically_run boolean false" | sudo debconf-set-selections
    track "network-privacy" apt_install \
        dnscrypt-proxy wireguard-tools openvpn network-manager-openvpn \
        network-manager-openvpn-gnome macchanger aircrack-ng

    # Signal Desktop (official repo, amd64 only)
    _install_signal() {
        [ "$ARCH" = "amd64" ] || { echo "Signal Desktop only ships amd64 Linux builds"; return 1; }
        curl -fsSL https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor \
            | sudo tee /usr/share/keyrings/signal-desktop-keyring.gpg > /dev/null
        sudo curl -fsSLo /etc/apt/sources.list.d/signal-desktop.sources \
            https://updates.signal.org/static/desktop/apt/signal-desktop.sources
        "${APT[@]}" update
        apt_install signal-desktop
    }
    track_warn "signal-desktop" _install_signal

    track_warn "disable-bluetooth" sudo systemctl disable --now bluetooth.service
    track_warn "disable-cups"      sudo systemctl disable --now cups.service cups.socket cups.path
    track_warn "disable-avahi"     sudo systemctl disable --now avahi-daemon.service avahi-daemon.socket

    local newhost="${TLK_HOSTNAME:-osint-vm}"
    if [ "$newhost" != "keep" ] && [ "$newhost" != "$(hostname)" ]; then
        _set_hostname() {
            local old; old="$(hostname)"
            sudo hostnamectl set-hostname "$newhost" 2>/dev/null || echo "$newhost" | sudo tee /etc/hostname >/dev/null
            # keep sudo from printing "unable to resolve host"
            # rewrite in place (no sed -i: /etc/hosts may be a bind mount)
            local hosts
            hosts="$(grep -v '^127\.0\.1\.1[[:space:]]' /etc/hosts; printf '127.0.1.1\t%s\n' "$newhost")"
            printf '%s\n' "$hosts" | sudo tee /etc/hosts > /dev/null
            echo "hostname: $old → $newhost"
        }
        track "set-hostname" _set_hostname
    fi

    _install_mac_spoof() {
        local iface
        iface="$(ip route | awk '/^default/ {print $5; exit}')"
        [ -n "$iface" ] || { echo "MAC spoof: no default interface"; return 1; }
        sudo tee /etc/NetworkManager/dispatcher.d/99-macspoof > /dev/null <<DISP
#!/bin/sh
# Added by TraceLaunchKit (MAC_SPOOF=1)
if [ "\$1" = "${iface}" ] && [ "\$2" = "pre-up" ]; then
    /usr/bin/macchanger -r "\$1" || true
fi
DISP
        sudo chmod 755 /etc/NetworkManager/dispatcher.d/99-macspoof
        sudo mkdir -p /etc/NetworkManager/dispatcher.d/pre-up.d
        sudo ln -sf /etc/NetworkManager/dispatcher.d/99-macspoof /etc/NetworkManager/dispatcher.d/pre-up.d/99-macspoof
        # NetworkManager's own randomisation as a second layer
        printf '[device]\nwifi.scan-rand-mac-address=yes\n[connection]\nethernet.cloned-mac-address=random\nwifi.cloned-mac-address=random\n' \
            | sudo tee /etc/NetworkManager/conf.d/90-tlk-macrandom.conf > /dev/null
    }
    if [ "${MAC_SPOOF:-0}" = "1" ]; then
        track "mac-spoof" _install_mac_spoof
    else
        info "MAC_SPOOF not set — skipping MAC randomisation (export MAC_SPOOF=1 to enable)."
    fi
}

s21_data() {
    track      "graphviz"      apt_install graphviz
    track_warn "miller"        apt_install miller
    track_warn "sqlitebrowser" apt_install sqlitebrowser
    track_warn "openrefine"    apt_install openrefine
    track_warn "gephi"         flatpak_install org.gephi.Gephi

    _install_yq() {
        case "$ARCH" in amd64|arm64) ;; *) echo "yq: unsupported arch $ARCH"; return 1 ;; esac
        local tmp; tmp="$(mktemp -d)"
        download "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_${ARCH}" "$tmp/yq"
        sudo install -m 0755 "$tmp/yq" /usr/local/bin/yq
        rm -rf "$tmp"
        /usr/local/bin/yq --version
    }
    track "yq"     _install_yq
    track "csvkit" safe_pipx csvkit

    info "Maltego: download manually from https://www.maltego.com/downloads/ (account required)."
}

s22_screen() {
    track      "flameshot"  apt_install flameshot
    track_warn "kazam"      apt_install kazam
    track_warn "peek"       apt_install peek
    track_warn "obs-studio" flatpak_install com.obsproject.Studio
}

s23_cyberchef() {
    _install_cyberchef() {
        local dest="$PROGRAMS_DIR/CyberChef" url tmp
        url="$(gh_latest_asset gchq/CyberChef '[Cc]yber[Cc]hef[^/]*\.zip$')"
        [ -n "$url" ] || url="https://github.com/gchq/CyberChef/releases/download/v11.0.0/CyberChef_v11.0.0.zip"
        echo "CyberChef: $url"
        tmp="$(mktemp -d)"
        download "$url" "$tmp/cc.zip"
        rm -rf "$dest"; mkdir -p "$dest"
        unzip -q "$tmp/cc.zip" -d "$dest"
        rm -rf "$tmp"
        compgen -G "$dest/CyberChef*.html" > /dev/null || { echo "CyberChef: no CyberChef*.html in archive"; return 1; }
    }
    track "cyberchef" _install_cyberchef
}

s24_firefox() {
    # name|AMO slug|add-on id (verified against addons.mozilla.org)
    local -a EXTENSIONS=(
        "Firefox Multi-Account Containers|multi-account-containers|@testpilot-containers"
        "uBlock Origin|ublock-origin|uBlock0@raymondhill.net"
        "DownThemAll!|downthemall|{DDC359D1-844A-42a7-9AA1-88A850A938A8}"
        "FireShot|fireshot|{0b457cAA-602d-484a-8fe7-c1d894a011ba}"
        "Nimbus Screenshot|nimbus-screenshot|nimbusscreencaptureff@everhelper.me"
        "SingleFile|single-file|{531906d3-e22f-4a6c-a102-8057b88a1a63}"
        "Exif Viewer|exif-viewer|exif_viewer@mozilla.doslash.org"
        "User-Agent Switcher and Manager|user-agent-string-switcher|{a6c4a591-f1b2-4f03-b3ff-767e5bedf4e7}"
        "Image Search Options|image-search-options|{4a313247-8330-4a81-948e-b79936516f78}"
        "Search by Image|search_by_image|{2e5ff8c8-32fe-46d0-9fc8-6b8986621f3c}"
        "Web Archives|view-page-archive|{d07ccf11-c0cd-4938-a265-2a4d6ad01189}"
        "Copy Selected Links|copy-selected-links|jid1-vs5odTmtIydjMg@jetpack"
        "OneTab|onetab|extension@one-tab.com"
        "Stream Detector|hls-stream-detector|@m3u8link"
    )

    _write_policies() {
        local entry slug id json="" sep=""
        for entry in "${EXTENSIONS[@]}"; do
            IFS='|' read -r _ slug id <<< "$entry"
            json+="${sep}      \"${id}\": {\n        \"installation_mode\": \"force_installed\",\n        \"install_url\": \"https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi\",\n        \"default_area\": \"navbar\"\n      }"
            sep=",\n"
        done
        local policies
        policies="$(printf '{\n  "policies": {\n    "ExtensionSettings": {\n%b\n    },\n    "DisableTelemetry": true,\n    "DisableFirefoxStudies": true,\n    "DontCheckDefaultBrowser": true,\n    "BlockAboutConfig": false\n  }\n}\n' "$json")"
        printf '%s' "$policies" | python3 -m json.tool > /dev/null   # validate
        local d
        # Firefox ESR on Debian reads /etc/firefox/policies (its SysConfD) and
        # falls back to the install's distribution/ folder. /etc/firefox-esr is
        # NOT read, so an old copy written there by v11 is removed.
        sudo rm -f /etc/firefox-esr/policies/policies.json
        for d in /etc/firefox/policies /usr/lib/firefox-esr/distribution; do
            sudo mkdir -p "$d"
            printf '%s\n' "$policies" | sudo tee "$d/policies.json" > /dev/null
            echo "policies.json → $d"
        done
    }
    track "firefox-policies" _write_policies

    # Firefox ESR ≥ 147 keeps profiles in ~/.config/mozilla/firefox (XDG);
    # older releases use ~/.mozilla/firefox. Both are handled.
    _find_profile() {
        local base
        for base in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
            compgen -G "$base/*.default-esr*" >/dev/null && { ls -d "$base"/*.default-esr* | head -1; return 0; }
        done
        return 1
    }

    _firefox_profile() {
        local profile
        if ! profile="$(_find_profile)"; then
            echo "creating the default Firefox ESR profile (headless)…"
            timeout 40 firefox-esr --headless --screenshot /dev/null about:blank >/dev/null 2>&1 || true
            profile="$(_find_profile)" || { echo "no Firefox ESR profile found"; return 1; }
        fi
        echo "profile: $profile"

        if [ "${TLK_FF_TEMPLATE:-0}" = "1" ]; then
            local tmp; tmp="$(mktemp -d)"
            if download https://inteltechniques.com/data/osintvm/ff-template.zip "$tmp/ff.zip"; then
                unzip -qo "$tmp/ff.zip" -d "$tmp"
                if [ -d "$tmp/ff-template" ]; then
                    pkill -f firefox-esr 2>/dev/null || true
                    # copy prefs/containers/bookmarks only: lock files, caches,
                    # cookies and the template's version stamps would break the profile
                    ( cd "$tmp/ff-template" && find . -type f \
                        ! -name '.parentlock' ! -name 'lock' ! -name 'compatibility.ini' \
                        ! -name '.DS_Store' ! -name 'cookies.sqlite*' ! -name 'cert9.db' \
                        ! -name 'key4.db' ! -name 'logins.json' ! -path './cache2/*' \
                        ! -path './startupCache/*' ! -path './extensions/*' \
                        ! -name 'extensions.json' ! -name 'addonStartup.json.lz4' \
                        -exec cp --parents -f {} "$profile/" \; )
                    echo "IntelTechniques ff-template applied"
                fi
            else
                echo "ff-template download failed (continuing with policies only)"
            fi
            rm -rf "$tmp"
        fi

        # user.js block, replaced (not appended) on every run
        local userjs="$profile/user.js"
        touch "$userjs"
        sed -i '/^\/\/ >>> TraceLaunchKit >>>/,/^\/\/ <<< TraceLaunchKit <<</d' "$userjs"
        cat >> "$userjs" <<'USERJS'
// >>> TraceLaunchKit >>>
// Policy-installed extensions are enabled without a permission prompt.
user_pref("extensions.autoDisableScopes", 0);
user_pref("extensions.enabledScopes", 15);
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);
// <<< TraceLaunchKit <<<
USERJS
        echo "user.js updated"
    }
    track_warn "firefox-profile" _firefox_profile
}

s25_helpers() {
    mkdir -p "$HOME/Documents/scripts"
    if [ -n "${IT_USER:-}" ] && [ -n "${IT_PASS:-}" ]; then
        _it_scripts() {
            cd "$HOME/Documents/scripts"
            local s f
            for s in api domain framework image metadata update user video; do
                for f in "$s.sh" "$s.desktop" "$s.png"; do
                    curl -fsSL -u "${IT_USER}:${IT_PASS}" -O "https://inteltechniques.com/osintvm/$f"
                done
                chmod +x "$s.sh"
            done
            for s in search update; do
                curl -fsSL -u "${IT_USER}:${IT_PASS}" -O "https://inteltechniques.com/osintvm/$s.desktop" || true
                curl -fsSL -u "${IT_USER}:${IT_PASS}" -O "https://inteltechniques.com/osintvm/$s.png" || true
            done
            sudo cp -f ./*.desktop /usr/share/applications/
        }
        track_warn "inteltechniques-scripts" _it_scripts
    else
        info "IT_USER / IT_PASS not set — skipping IntelTechniques helper scripts."
    fi

    _search_tools() {
        local tmp; tmp="$(mktemp -d)"
        download https://inteltechniques.com/data/osintbook11/tools.zip "$tmp/tools.zip"
        mkdir -p "$HOME/Desktop"
        unzip -qo "$tmp/tools.zip" -d "$HOME/Desktop/"
        rm -rf "$tmp" "$HOME/Desktop/__MACOSX"
    }
    track_warn "inteltechniques-search-tools" _search_tools
}

s26_launchers() {
    _install_navigator() {
        mkdir -p "$TLK_HOME/lib" "$HOME/.local/bin"
        install -m 0755 "$SCRIPT_DIR/navigation.sh"        "$TLK_HOME/navigation.sh"
        install -m 0644 "$SCRIPT_DIR/lib/tlk-common.sh"    "$TLK_HOME/lib/tlk-common.sh"
        ln -sfn "$TLK_HOME/navigation.sh" "$TLK_BIN"
        cat > "$TLK_APPS_DIR/tracelaunchkit.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=TraceLaunchKit Navigator
Comment=Menu of every installed OSINT / OPSEC tool
Exec="$TLK_BIN"
Icon=utilities-terminal
Terminal=true
Categories=Network;Security;
Keywords=osint;tracelaunchkit;tlk;
EOF
        "$TLK_BIN" --version
    }
    mkdir -p "$TLK_APPS_DIR"
    track "navigator-install" _install_navigator

    # Remove the unmanaged launchers written by v11 (they are now tlk-*.desktop)
    _remove_v11_launchers() {
        local f
        for f in "$TLK_APPS_DIR"/*.desktop; do
            [ -f "$f" ] || continue
            case "$(basename "$f")" in tlk-*|tracelaunchkit.desktop) continue ;; esac
            if grep -q '^Categories=Network;Security;$' "$f" && grep -q '^StartupNotify=false$' "$f" \
               && ! grep -q '^X-TraceLaunchKit=' "$f"; then
                rm -f "$f"
            fi
        done
        local d
        for d in "${TLK_CATEGORY_DIRS[@]}"; do
            [ -d "$d" ] && find "$d" -maxdepth 1 -name '*.desktop' ! -name 'tlk-*' -delete
        done
        return 0
    }
    track "remove-v11-launchers" _remove_v11_launchers
    track "desktop-launchers"    tlk_install_launchers
    track "category-readmes"     tlk_category_readmes
}

s27_gnome_layout() {
    if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] || ! command -v gsettings >/dev/null 2>&1; then
        warn "No GNOME session bus — dock/app folders skipped. Re-run './setup.sh --only 27' from a GNOME terminal."
        return 0
    fi
    _dock_favorites() {
        local id found=() list
        for id in firefox-esr.desktop brave-browser.desktop org.torproject.torbrowser-launcher.desktop \
                  org.gnome.Nautilus.desktop org.gnome.Console.desktop org.gnome.Terminal.desktop \
                  tracelaunchkit.desktop update.desktop search.desktop video.desktop user.desktop \
                  image.desktop domain.desktop metadata.desktop framework.desktop api.desktop \
                  google-earth-pro.desktop org.flameshot.Flameshot.desktop kazam.desktop \
                  org.keepassxc.KeePassXC.desktop org.gnome.Settings.desktop; do
            tlk_find_desktop "$id" >/dev/null && found+=("'$id'")
        done
        list="$(IFS=,; echo "${found[*]}")"
        gsettings set org.gnome.shell favorite-apps "[${list}]"
        echo "favourites: [${list}]"
    }
    track_warn "dock-favorites"    _dock_favorites
    track_warn "gnome-app-folders" tlk_gnome_folders
}

s28_final() {
    track      "final-apt-upgrade" bash -c "${APT[*]} update && ${APT[*]} full-upgrade"
    track_warn "apt-fix-broken"    "${APT[@]}" --fix-broken install
    track      "apt-autoremove"    "${APT[@]}" autoremove
    track_warn "flatpak-update"    sudo flatpak update --system --noninteractive -y
    track_warn "pipx-upgrade-all"  pipx upgrade-all
    # Debian ships rkhunter with web updates disabled (WEB_CMD=/bin/false);
    # its data files come from the Debian package. What it needs is a file
    # properties baseline taken *after* all packages are installed, otherwise
    # every later scan warns about the binaries installed above.
    if command -v rkhunter >/dev/null 2>&1; then
        track_warn "rkhunter-baseline" sudo rkhunter --propupd --nocolors
    fi
}

# =============================================================================
#  Main
# =============================================================================

_banner() {
    clear 2>/dev/null || true
    echo ""
    echo "${BOLD}${CYAN}  ╔══════════════════════════════════════════════════════════════╗${RESET}"
    echo "${BOLD}${CYAN}  ║   ████████╗██╗     ██╗  ██╗                                  ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ╚══██╔══╝██║     ██║ ██╔╝   TraceLaunchKit                 ║${RESET}"
    echo "${BOLD}${CYAN}  ║      ██║   ██║     █████╔╝    OSINT + OPSEC VM Bootstrap     ║${RESET}"
    echo "${BOLD}${CYAN}  ║      ██║   ██║     ██╔═██╗    Debian 13 + GNOME              ║${RESET}"
    printf "${BOLD}${CYAN}  ║      ██║   ███████╗██║  ██╗   v%-31s║${RESET}\n" "$TLK_VERSION"
    echo "${BOLD}${CYAN}  ║      ╚═╝   ╚══════╝╚═╝  ╚═╝   by Pyreth Dynamics             ║${RESET}"
    echo "${BOLD}${CYAN}  ╚══════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
    echo "  ${DIM}Methodology inspired by IntelTechniques (not affiliated).${RESET}"
    echo ""
}

[ -t 1 ] && _banner
info "TraceLaunchKit v$TLK_VERSION starting — log: $LOG_FILE"
info "Architecture: $ARCH   User: $USER   Sections: ${ONLY:-all}${SKIP:+ (skipping $SKIP)}"
ensure_local_bin

for _s in "${SECTIONS[@]}"; do
    IFS='|' read -r _num _title _func <<< "$_s"
    section_enabled "$_num" || continue
    section_header "$_num" "$_title"
    "$_func"
done

print_summary

if [ -x "$TLK_BIN" ]; then
    "$TLK_BIN" --status >> "$LOG_FILE" 2>&1 || true
    info "Tool status report appended to the log (or run: tlk --status)"
fi

echo ""
echo "${BOLD}${YELLOW}  ╔══════════════════════════════════════════════════════════════╗${RESET}"
echo "${BOLD}${YELLOW}  ║  ⚠  REBOOT REQUIRED                                          ║${RESET}"
echo "${BOLD}${YELLOW}  ║    • wireshark group membership & PATH for pipx tools        ║${RESET}"
echo "${BOLD}${YELLOW}  ║    • GNOME extensions (dash-to-dock, desktop icons)          ║${RESET}"
echo "${BOLD}${YELLOW}  ║    • hostname, AppArmor / auditd, MAC spoofing (if enabled)  ║${RESET}"
echo "${BOLD}${YELLOW}  ╚══════════════════════════════════════════════════════════════╝${RESET}"
echo ""
echo "  ${DIM}Navigator:          tlk   (or ./navigation.sh)${RESET}"
echo "  ${DIM}Tools installed to: $TOOLS_DIR/<category>/${RESET}"
echo "  ${DIM}App launchers in:   $TLK_APPS_DIR/tlk-*.desktop${RESET}"
echo "  ${DIM}Full log:           $LOG_FILE${RESET}"
echo ""

[ "${#LOG_FAIL[@]}" -eq 0 ]
