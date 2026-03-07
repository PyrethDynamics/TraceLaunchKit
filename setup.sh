#!/usr/bin/env bash

set -euo pipefail

if [ -t 1 ] && command -v tput &>/dev/null && tput colors &>/dev/null 2>&1 && [ "$(tput colors)" -ge 8 ]; then
    _C=1
else
    _C=0
fi
_tc() { [ "$_C" = 1 ] && tput "$@" 2>/dev/null || printf ''; }

RED="$(_tc setaf 1)";    GREEN="$(_tc setaf 2)";   YELLOW="$(_tc setaf 3)"
BLUE="$(_tc setaf 4)";   CYAN="$(_tc setaf 6)";    WHITE="$(_tc setaf 7)"
BOLD="$(_tc bold)";      DIM="$(_tc dim)";          RESET="$(_tc sgr0)"

_banner() {
    clear 2>/dev/null || true
    echo ""
    echo "${BOLD}${CYAN}  ╔══════════════════════════════════════════════════════════════╗${RESET}"
    echo "${BOLD}${CYAN}  ║    ██████╗ ███████╗██╗███╗   ██╗████████╗                    ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ██╔═══██╗██╔════╝██║████╗  ██║╚══██╔══╝                    ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ██║   ██║███████╗██║██╔██╗ ██║   ██║                       ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ██║   ██║╚════██║██║██║╚██╗██║   ██║                       ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ╚██████╔╝███████║██║██║ ╚████║   ██║    + OPSEC            ║${RESET}"
    echo "${BOLD}${CYAN}  ║    ╚═════╝ ╚══════╝╚═╝╚═╝  ╚═══╝   ╚═╝  VM Bootstrap v11     ║${RESET}"
    echo "${BOLD}${CYAN}  ║                                            Debian 13 + GNOME ║${RESET}"
    echo "${BOLD}${CYAN}  ╚══════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
    echo "  ${DIM}Based on Michael Bazzell's IntelTechniques OSINT VM${RESET}"
    echo ""
}

_SECTION_TOTAL=28
section_header() {
    local num="$1"; shift
    local title="$*"
    echo "" | tee -a "$LOG_FILE"
    printf "${BOLD}${BLUE}  ┌─ §%-2s/%-2s ──────────────────────────────────────────────────┐${RESET}\n" \
        "$num" "$_SECTION_TOTAL" | tee -a "$LOG_FILE"
    printf "${BOLD}${BLUE}  │  %-58s│${RESET}\n" "$title" | tee -a "$LOG_FILE"
    printf "${BOLD}${BLUE}  └────────────────────────────────────────────────────────────┘${RESET}\n" | tee -a "$LOG_FILE"
    echo "" | tee -a "$LOG_FILE"
}

export DEBIAN_FRONTEND=noninteractive
export GIT_TERMINAL_PROMPT=0
export GIT_ASKPASS=/bin/false
export SSH_ASKPASS=/bin/false
git config --global credential.helper '' 2>/dev/null || true
export PIP_DISABLE_PIP_VERSION_CHECK=1

sudo -v
(while true; do sudo -n true; sleep 50; done) &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null' EXIT

_banner

LOG_FILE="$HOME/osint-bootstrap-$(date +%Y%m%d-%H%M%S).log"
declare -a LOG_SUCCESS=()
declare -a LOG_WARN=()
declare -a LOG_FAIL=()
_STEP=0
_STEP_WARN=0
_STEP_FAIL=0

info()    { echo "  ${BLUE}[*]${RESET} $*" | tee -a "$LOG_FILE"; }
success() { echo "  ${GREEN}[✓]${RESET} $*" | tee -a "$LOG_FILE"; }
warn()    { echo "  ${YELLOW}[!]${RESET} $*" | tee -a "$LOG_FILE"; }
fail()    { echo "  ${RED}[✗]${RESET} $*" | tee -a "$LOG_FILE"; }

track() {
    local label="$1"
    shift
    _STEP=$((_STEP + 1))
    printf "  ${DIM}[%3d]${RESET}  ${BOLD}%-44s${RESET} " "$_STEP" "$label" | tee -a "$LOG_FILE"
    if "$@" >> "$LOG_FILE" 2>&1; then
        LOG_SUCCESS+=("$label")
        printf "${GREEN}✓ ok${RESET}\n" | tee -a "$LOG_FILE"
    else
        LOG_FAIL+=("$label")
        _STEP_FAIL=$((_STEP_FAIL + 1))
        printf "${RED}✗ FAILED${RESET}\n" | tee -a "$LOG_FILE"
        warn "  └─ see $LOG_FILE for details"
    fi
}

track_warn() {
    local label="$1"
    shift
    _STEP=$((_STEP + 1))
    printf "  ${DIM}[%3d]${RESET}  ${DIM}%-44s${RESET} " "$_STEP" "$label" | tee -a "$LOG_FILE"
    if "$@" >> "$LOG_FILE" 2>&1; then
        LOG_SUCCESS+=("$label")
        printf "${GREEN}✓ ok${RESET}\n" | tee -a "$LOG_FILE"
    else
        LOG_WARN+=("$label")
        _STEP_WARN=$((_STEP_WARN + 1))
        printf "${YELLOW}⚠ skipped${RESET}\n" | tee -a "$LOG_FILE"
    fi
}

print_summary() {
    local total=$((_STEP))
    local ok=${#LOG_SUCCESS[@]}
    local warn_ct=${#LOG_WARN[@]}
    local fail_ct=${#LOG_FAIL[@]}

    echo "" | tee -a "$LOG_FILE"
    echo "${BOLD}${CYAN}  ╔══════════════════════════════════════════════════════════════╗${RESET}" | tee -a "$LOG_FILE"
    echo "${BOLD}${CYAN}  ║              BOOTSTRAP COMPLETE — SUMMARY                   ║${RESET}" | tee -a "$LOG_FILE"
    echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}" | tee -a "$LOG_FILE"
    printf "${BOLD}${CYAN}  ║${RESET}  Total steps : ${BOLD}%-49s${RESET}${BOLD}${CYAN}║${RESET}\n" "$total" | tee -a "$LOG_FILE"
    printf "${BOLD}${CYAN}  ║${RESET}  ${GREEN}✓ Succeeded${RESET}  : ${BOLD}%-49s${RESET}${BOLD}${CYAN}║${RESET}\n" "$ok"   | tee -a "$LOG_FILE"
    printf "${BOLD}${CYAN}  ║${RESET}  ${YELLOW}⚠ Warnings${RESET}   : %-49s${BOLD}${CYAN}║${RESET}\n"  "$warn_ct"  | tee -a "$LOG_FILE"
    printf "${BOLD}${CYAN}  ║${RESET}  ${RED}✗ Failed${RESET}     : %-49s${BOLD}${CYAN}║${RESET}\n"    "$fail_ct"  | tee -a "$LOG_FILE"
    printf "${BOLD}${CYAN}  ║${RESET}  Log file     : ${DIM}%-49s${RESET}${BOLD}${CYAN}║${RESET}\n" "$LOG_FILE" | tee -a "$LOG_FILE"
    echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}" | tee -a "$LOG_FILE"

    if [ "$fail_ct" -gt 0 ]; then
        echo "${BOLD}${CYAN}  ║${RESET}  ${RED}${BOLD}FAILED STEPS (required):${RESET}${BOLD}${CYAN}                               ║${RESET}" | tee -a "$LOG_FILE"
        for item in "${LOG_FAIL[@]}"; do
            printf "${BOLD}${CYAN}  ║${RESET}    ${RED}✗${RESET} %-57s${BOLD}${CYAN}║${RESET}\n" "$item" | tee -a "$LOG_FILE"
        done
        echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}" | tee -a "$LOG_FILE"
    fi

    if [ "$warn_ct" -gt 0 ]; then
        echo "${BOLD}${CYAN}  ║${RESET}  ${YELLOW}${BOLD}SKIPPED (optional):${RESET}${BOLD}${CYAN}                                    ║${RESET}" | tee -a "$LOG_FILE"
        for item in "${LOG_WARN[@]}"; do
            printf "${BOLD}${CYAN}  ║${RESET}    ${YELLOW}⚠${RESET} %-57s${BOLD}${CYAN}║${RESET}\n" "$item" | tee -a "$LOG_FILE"
        done
        echo "${BOLD}${CYAN}  ╠══════════════════════════════════════════════════════════════╣${RESET}" | tee -a "$LOG_FILE"
    fi

    if [ "$fail_ct" -eq 0 ]; then
        echo "${BOLD}${CYAN}  ║${RESET}  ${GREEN}${BOLD}All required steps succeeded. ✓${RESET}${BOLD}${CYAN}                           ║${RESET}" | tee -a "$LOG_FILE"
    else
        echo "${BOLD}${CYAN}  ║${RESET}  ${RED}Review the log and re-run or manually install failures.${RESET}${BOLD}${CYAN}       ║${RESET}" | tee -a "$LOG_FILE"
    fi
    echo "${BOLD}${CYAN}  ╚══════════════════════════════════════════════════════════════╝${RESET}" | tee -a "$LOG_FILE"
    echo "" | tee -a "$LOG_FILE"
}


clone_tool() {
    local url="$1"
    local dir="$2"
    if [ ! -d "$dir" ]; then
        git clone "$url" "$dir"
    else
        info "Updating existing clone: $dir"
        git -C "$dir" pull --ff-only || warn "git pull failed for $dir — may have local changes"
    fi
}

venv_install() {
    local dir="$1"
    local req="$2"
    cd "$dir"
    if [ ! -d ".venv" ]; then
        python3 -m venv .venv
    fi
    source .venv/bin/activate
    python -m pip install -U pip --quiet
    python -m pip install -r "$req" --quiet
    deactivate
    cd - > /dev/null
}

_REQ_CANDIDATES=(
    requirements.txt
    requirements/base.txt
    requirements/requirements.txt
    REQUIREMENTS
    requires.txt
    setup.py
    pyproject.toml
)
venv_install_auto() {
    local dir="$1"
    cd "$dir"
    if [ ! -d ".venv" ]; then
        python3 -m venv .venv
    fi
    source .venv/bin/activate
    python -m pip install -U pip --quiet

    local installed=0
    for candidate in "${_REQ_CANDIDATES[@]}"; do
        case "$candidate" in
            setup.py)
                if [ -f "setup.py" ]; then
                    python -m pip install -e . --quiet && installed=1 && break
                fi ;;
            pyproject.toml)
                if [ -f "pyproject.toml" ] && [ "$installed" -eq 0 ]; then
                    python -m pip install -e . --quiet && installed=1 && break
                fi ;;
            *)
                if [ -f "$candidate" ]; then
                    python -m pip install -r "$candidate" --quiet && installed=1 && break
                fi ;;
        esac
    done

    if [ "$installed" -eq 0 ]; then
        warn "venv_install_auto: no requirements file found in $dir — skipping pip install"
    fi
    deactivate
    cd - > /dev/null
}

safe_pipx() {
    local pkg="$1"
    pipx install "$pkg" 2>/dev/null || pipx upgrade "$pkg" 2>/dev/null || true
}

install_static_binary() {
    local tool="$1"
    local url="$2"
    if [ -f "/usr/local/bin/$tool" ]; then
        info "$tool already in /usr/local/bin — skipping"
        return 0
    fi
    local tmpdir
    tmpdir=$(mktemp -d)
    local http_status
    http_status=$(curl -sLw "%{http_code}" -o "$tmpdir/${tool}.zip" "$url")
    if [ "$http_status" != "200" ]; then
        warn "$tool: download returned HTTP $http_status — skipping"
        rm -rf "$tmpdir"
        return 1
    fi
    if ! file "$tmpdir/${tool}.zip" | grep -qi "zip"; then
        warn "$tool: downloaded file is not a valid zip (got: $(file "$tmpdir/${tool}.zip")) — skipping"
        rm -rf "$tmpdir"
        return 1
    fi
    unzip -q "$tmpdir/${tool}.zip" -d "$tmpdir/"
    local binary
    binary=$(find "$tmpdir" -maxdepth 1 -type f -name "$tool" | head -1)
    if [ -z "$binary" ]; then
        warn "$tool: binary not found inside zip — skipping"
        rm -rf "$tmpdir"
        return 1
    fi
    sudo mv "$binary" /usr/local/bin/
    sudo chmod +x /usr/local/bin/"$tool"
    rm -rf "$tmpdir"
}

info "Starting OSINT+OPSEC VM Bootstrap v8-patched for Debian 13…"
info "Log file: $LOG_FILE"

ARCH="$(dpkg --print-architecture)"
info "Detected architecture: $ARCH"

TOOLS_DIR="$HOME/Tools"

T_SOCIAL="$TOOLS_DIR/01-Social-Media"
T_EMAIL="$TOOLS_DIR/02-Email-Breach"
T_WEB="$TOOLS_DIR/03-Web-Recon"
T_DNS="$TOOLS_DIR/04-DNS-Subdomain"
T_PHONE="$TOOLS_DIR/05-Phone-OSINT"
T_METADATA="$TOOLS_DIR/06-Metadata"
T_IMGFORE="$TOOLS_DIR/07-Image-Forensics"
T_DOCS="$TOOLS_DIR/08-Documents"
T_FRAMEWORKS="$TOOLS_DIR/09-OSINT-Frameworks"
T_FORENSICS="$TOOLS_DIR/10-Digital-Forensics"
T_GEO="$TOOLS_DIR/11-Geolocation"
T_DARKWEB="$TOOLS_DIR/12-Dark-Web"
T_CRYPTO="$TOOLS_DIR/13-Crypto-Hash"
T_DATA="$TOOLS_DIR/14-Data-Analysis"
T_OPSEC="$TOOLS_DIR/15-OPSEC-Privacy"
T_MEDIA="$TOOLS_DIR/16-Media-Video"

for _tdir in "$T_SOCIAL" "$T_EMAIL" "$T_WEB" "$T_DNS" "$T_PHONE" \
             "$T_METADATA" "$T_IMGFORE" "$T_DOCS" "$T_FRAMEWORKS" \
             "$T_FORENSICS" "$T_GEO" "$T_DARKWEB" "$T_CRYPTO" \
             "$T_DATA" "$T_OPSEC" "$T_MEDIA"; do
    mkdir -p "$_tdir"
done

APPS_DIR="$HOME/.local/share/applications"
mkdir -p "$APPS_DIR"

make_launcher() {
    local id="$1" name="$2" comment="$3" exec_cmd="$4" cat_dir="$5"
    local icon="${6:-utilities-terminal}"
    mkdir -p "$cat_dir"
    cat > "$cat_dir/${id}.desktop" << DESKTOP_EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=${name}
Comment=${comment}
Exec=${exec_cmd}
Icon=${icon}
Terminal=true
Categories=Network;Security;
StartupNotify=false
DESKTOP_EOF
    chmod +x "$cat_dir/${id}.desktop"
    cp "$cat_dir/${id}.desktop" "$APPS_DIR/"
    chmod +x "$APPS_DIR/${id}.desktop"
}

make_venv_launcher() {
    local id="$1" name="$2" comment="$3" tool_dir="$4"
    local entry="$5" cat_dir="$6" icon="${7:-utilities-terminal}"
    local exec_cmd="bash -c 'source \"${tool_dir}/.venv/bin/activate\" && ${entry}; exec bash'"
    make_launcher "$id" "$name" "$comment" "$exec_cmd" "$cat_dir" "$icon"
}


section_header 1 "Broken Repo Cleanup (pre-flight)"

_cleanup_broken_repos() {
    sudo rm -f /etc/apt/sources.list.d/apt-vulns-sexy.list
    sudo rm -f /etc/apt/sources.list.d/apt-vulns-xyz.list
    sudo rm -f /etc/apt/trusted.gpg.d/apt-vulns-sexy.gpg
    sudo rm -f /etc/apt/trusted.gpg.d/apt-vulns-xyz.gpg

    sudo rm -f /etc/apt/sources.list.d/google-earth-pro.list
    sudo rm -f /etc/apt/sources.list.d/google-earth-stable.list

    info "Stale repo files removed."
    return 0
}
track "cleanup-broken-repos" _cleanup_broken_repos


section_header 2 "Base System Dependencies"

track "apt-update" sudo apt update

track "base-critical" sudo apt install -y \
    curl wget git unzip \
    python3 python3-pip python3-venv pipx \
    ca-certificates gnupg build-essential make

for _pkg in \
    gettext sassc \
    default-jre flatpak \
    jq sqlite3 tree htop tmux fastfetch \
    whois dnsutils net-tools traceroute \
    ripgrep parallel xmlstarlet \
    libxml2-dev libxslt1-dev \
    python3-testresources subversion \
    libimage-exiftool-perl; do
    track_warn "pkg-${_pkg}" sudo apt install -y "$_pkg"
done

track "pipx-ensurepath" pipx ensurepath
tput reset && source "$HOME/.profile" || true

mkdir -p "$HOME/Downloads/Programs"
mkdir -p "$HOME/Downloads/Programs/bin"


section_header 3 "GNOME Desktop Configuration"

DOCK_SCHEMA_DIR="$HOME/.local/share/gnome-shell/extensions/dash-to-dock@micxgx.gmail.com/schemas/"

track_warn "gnome-extension-prefs" sudo apt install -y gnome-shell-extension-prefs
track_warn "gnome-extensions-cli"  safe_pipx gnome-extensions-cli
tput reset && source "$HOME/.profile" || true

cd "$HOME/Downloads/Programs"
mkdir -p "$HOME/Downloads/Programs"
track "dash-to-dock-clone"   clone_tool https://github.com/micheleg/dash-to-dock.git dash-to-dock

_ensure_sassc() {
    if command -v sassc &>/dev/null; then
        info "sassc already installed"
        return 0
    fi
    info "sassc not found — installing now"
    sudo apt-get install -y sassc
}
track "sassc-check"          _ensure_sassc
track "dash-to-dock-install" make -C "$HOME/Downloads/Programs/dash-to-dock" install

apply_dock_setting() {
    gsettings --schemadir "$DOCK_SCHEMA_DIR" set org.gnome.shell.extensions.dash-to-dock "$1" "$2"
}

track_warn "dock-autohide"         apply_dock_setting autohide false
track_warn "dock-autohide-fullscr" apply_dock_setting autohide-in-fullscreen false
track_warn "dock-intellihide"      apply_dock_setting intellihide false
track_warn "dock-icon-size"        apply_dock_setting dash-max-icon-size 32
track_warn "dock-fixed"            apply_dock_setting dock-fixed true
track_warn "dock-position"         apply_dock_setting dock-position 'LEFT'
track_warn "dock-extend"           apply_dock_setting extend-height true
track_warn "gnome-ext-2087"        gnome-extensions-cli install 2087

track_warn "gsettings-terminal"      gsettings set org.gnome.Terminal.Legacy.Settings theme-variant 'dark'
track_warn "gsettings-buttons"       gsettings set org.gnome.desktop.wm.preferences button-layout ":minimize,maximize,close"
track_warn "gsettings-bg"            gsettings set org.gnome.desktop.background picture-uri ''
track_warn "gsettings-bg-dark"       gsettings set org.gnome.desktop.background picture-uri-dark ''
track_warn "gsettings-bg-color"      gsettings set org.gnome.desktop.background primary-color 'rgb(66, 81, 100)'
track_warn "gsettings-notifications" gsettings set org.gnome.desktop.notifications show-banners false
track_warn "gsettings-idle"          gsettings set org.gnome.desktop.session idle-delay 0
track_warn "gsettings-screensaver"   gsettings set org.gnome.desktop.screensaver lock-enabled false
track_warn "gsettings-touchpad"      gsettings set org.gnome.desktop.peripherals.touchpad natural-scroll true
track_warn "gsettings-mouse"         gsettings set org.gnome.desktop.peripherals.mouse natural-scroll true
track_warn "gsettings-windows"       gsettings set org.gnome.mutter center-new-windows true
track_warn "mask-suspend"            sudo systemctl mask suspend.target


section_header 4 "Browsers"

track "firefox-esr" sudo apt install -y firefox-esr

track "brave-keyring" sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg \
    https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg

_add_brave_repo() {
    echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" \
        | sudo tee /etc/apt/sources.list.d/brave-browser-release.list > /dev/null
    sudo apt update
    sudo apt install -y brave-browser
}
track "brave-install" _add_brave_repo

track      "flatpak-flathub" sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
track_warn "tor-browser"     flatpak install -y flathub org.torproject.torbrowser-launcher

( firefox-esr & )
sleep 10
pkill -f firefox-esr || true


section_header 5 "Media & Video Tools"

track "vlc-ffmpeg" sudo apt install -y vlc ffmpeg
track "yt-dlp"     safe_pipx yt-dlp
track "streamlink" safe_pipx streamlink
tput reset && source "$HOME/.profile" || true


section_header 6 "Username & Social Media OSINT  →  ~/Tools/01-Social-Media/"

track "sherlock"    safe_pipx sherlock-project
track "socialscan"  safe_pipx socialscan
track "maigret"     safe_pipx maigret
track "bdfr"        safe_pipx bdfr
track "holehe"      safe_pipx holehe
track "ntscraper"   safe_pipx ntscraper
track "twayback"    safe_pipx twayback
track "crosslinked" safe_pipx crosslinked

make_launcher "sherlock"    "Sherlock"     "Username OSINT across social networks"  "sherlock"    "$T_SOCIAL"
make_launcher "socialscan"  "SocialScan"   "Email/username availability checker"    "socialscan"  "$T_SOCIAL"
make_launcher "maigret"     "Maigret"      "Deep username OSINT"                   "maigret"     "$T_SOCIAL"
make_launcher "holehe"      "Holehe"       "Email-to-account finder"               "holehe"      "$T_EMAIL"
make_launcher "bdfr"        "BDFR"         "Bulk Reddit downloader"                "bdfr"        "$T_SOCIAL"
make_launcher "twayback"    "Twayback"     "Twitter archive OSINT"                 "twayback"    "$T_SOCIAL"
make_launcher "crosslinked" "CrossLinked"  "LinkedIn email harvester"              "crosslinked" "$T_SOCIAL"

track "blackbird-clone" clone_tool https://github.com/p1ngul1n0/blackbird.git "$T_SOCIAL/blackbird"
track "blackbird-venv"  venv_install_auto "$T_SOCIAL/blackbird"
make_venv_launcher "blackbird" "Blackbird" "Username OSINT: multi-platform search" \
    "$T_SOCIAL/blackbird" "python blackbird.py" "$T_SOCIAL"

track "whatsmyname-clone" clone_tool https://github.com/C3n7ral051nt4g3ncy/WhatsMyName-Python.git "$T_SOCIAL/WhatsMyName-Python"
track "whatsmyname-venv"  venv_install_auto "$T_SOCIAL/WhatsMyName-Python"
make_venv_launcher "whatsmyname" "WhatsMyName" "Username enumeration across hundreds of sites" \
    "$T_SOCIAL/WhatsMyName-Python" "python whatsmyname.py" "$T_SOCIAL"

track "osintgram-clone" clone_tool https://github.com/Datalux/Osintgram.git "$T_SOCIAL/Osintgram"
track "osintgram-venv"  venv_install_auto "$T_SOCIAL/Osintgram"
make_venv_launcher "osintgram" "Osintgram" "Instagram OSINT toolkit" \
    "$T_SOCIAL/Osintgram" "python main.py" "$T_SOCIAL"

track "linkedin2username-clone" clone_tool https://github.com/initstring/linkedin2username.git "$T_SOCIAL/linkedin2username"
track "linkedin2username-venv"  venv_install_auto "$T_SOCIAL/linkedin2username"
make_venv_launcher "linkedin2username" "LinkedIn2Username" "LinkedIn username harvester" \
    "$T_SOCIAL/linkedin2username" "python linkedin2username.py" "$T_SOCIAL"

track "telepathy-clone" clone_tool https://github.com/jordanwildon/Telepathy.git "$T_SOCIAL/Telepathy"
track "telepathy-venv"  venv_install_auto "$T_SOCIAL/Telepathy"
make_venv_launcher "telepathy" "Telepathy" "Telegram OSINT tool" \
    "$T_SOCIAL/Telepathy" "python telepathy.py" "$T_SOCIAL"

track "mr-holmes-clone" clone_tool https://github.com/Lucksi/Mr.Holmes.git "$T_SOCIAL/Mr.Holmes"


section_header 7 "Email & Breach Intelligence  →  ~/Tools/02-Email-Breach/"

track "ghunt"       safe_pipx ghunt
track "h8mail"      safe_pipx h8mail
track "emailfinder" safe_pipx emailfinder
make_launcher "ghunt"       "GHunt"       "Google account OSINT"           "ghunt"       "$T_EMAIL"
make_launcher "h8mail"      "H8mail"      "Email breach lookup tool"       "h8mail"      "$T_EMAIL"
make_launcher "emailfinder" "EmailFinder"  "Corporate email harvester"     "emailfinder" "$T_EMAIL"

_configure_h8mail() {
    h8mail -g
    sed -i 's/\;leak\-lookup\_pub/leak\-lookup\_pub/g' "$HOME/h8mail_config.ini" 2>/dev/null || true
}
track_warn "h8mail-config" _configure_h8mail

mkdir -p "$T_EMAIL/eyes"
track_warn "eyes-clone" clone_tool https://github.com/N0rz3/Eyes.git "$T_EMAIL/eyes/Eyes"
track_warn "eyes-venv"  venv_install_auto "$T_EMAIL/eyes/Eyes"


section_header 8 "Hashing & Crypto Tools  →  ~/Tools/13-Crypto-Hash/"

track "search-that-hash" safe_pipx search-that-hash
track "name-that-hash"   safe_pipx name-that-hash
make_launcher "search-that-hash" "Search-That-Hash" "Fast hash identifier & cracker" "search-that-hash" "$T_CRYPTO"
make_launcher "name-that-hash"   "Name-That-Hash"   "Hash type classifier"           "nth"              "$T_CRYPTO"


section_header 9 "Media Download & Archival  →  ~/Tools/03-Web-Recon/"

track "gallery-dl"      safe_pipx gallery-dl
track "instaloader"     safe_pipx instaloader
track "toutatis"        safe_pipx toutatis
track "waybackpy"       safe_pipx waybackpy
track "waybackpack"     safe_pipx waybackpack
track "changedetection" safe_pipx changedetection.io
track "archivebox"      safe_pipx archivebox
track "internetarchive" safe_pipx internetarchive
make_launcher "gallery-dl"  "Gallery-DL"    "Bulk image/gallery downloader"  "gallery-dl"     "$T_WEB"
make_launcher "instaloader" "Instaloader"   "Instagram downloader"           "instaloader"    "$T_WEB"
make_launcher "toutatis"    "Toutatis"      "Instagram OSINT (account info)"  "toutatis"      "$T_WEB"
make_launcher "waybackpy"   "Waybackpy"     "Wayback Machine Python API"     "waybackpy"      "$T_WEB"
make_launcher "waybackpack" "Waybackpack"   "Bulk Wayback Machine downloader" "waybackpack"   "$T_WEB"
make_launcher "archivebox"  "ArchiveBox"    "Self-hosted web archiver"       "archivebox"     "$T_WEB"
make_launcher "ia"          "Internet Archive CLI" "IA upload/download tool" "ia"             "$T_WEB"

_install_ripme() {
    cd "$HOME/Downloads"
    if [ ! -f "ripme.jar" ]; then
        wget -q https://github.com/RipMeApp/ripme/releases/download/2.1.20-14-5a3070e4/ripme-2.1.20-14-5a3070e4.jar
        chmod +x ripme-2.1.20-14-5a3070e4.jar
        mv ripme-2.1.20-14-5a3070e4.jar ripme.jar
    fi
}
track "ripme" _install_ripme

tput reset && source "$HOME/.profile" || true


section_header 10 "Web Recon & Crawling  →  ~/Tools/03-Web-Recon/"

track "httrack" sudo apt install -y httrack webhttrack

_install_geckodriver() {
    if [ -f /usr/local/bin/geckodriver ]; then
        info "geckodriver already installed — skipping"
        return 0
    fi
    local gd_arch
    case "$ARCH" in
        amd64) gd_arch="linux64"       ;;
        arm64) gd_arch="linux-aarch64" ;;
        armhf) gd_arch="linux-armv7l"  ;;
        *)
            fail "geckodriver: unsupported arch: $ARCH"
            return 1
            ;;
    esac
    local gd_file="geckodriver-v0.34.0-${gd_arch}.tar.gz"
    cd "$HOME/Downloads/Programs"
    wget -q "https://github.com/mozilla/geckodriver/releases/download/v0.34.0/${gd_file}"
    tar -xzf "$gd_file"
    chmod +x geckodriver
    sudo mv geckodriver /usr/local/bin/
    rm -f "$gd_file"
}
track "geckodriver" _install_geckodriver

_install_eyewitness() {
    local dir="$T_WEB/EyeWitness"
    clone_tool https://github.com/ChrisTruncer/EyeWitness.git "$dir"
    local setup="$dir/Python/setup/setup.sh"
    if [ ! -f "$setup" ]; then
        warn "EyeWitness: setup.sh not found — skipping"
        return 1
    fi
    chmod +x "$setup"
    sudo -E DEBIAN_FRONTEND=noninteractive bash "$setup"
}
track "eyewitness" _install_eyewitness

track "photon-clone" clone_tool https://github.com/s0md3v/Photon.git "$T_WEB/Photon"
track "photon-venv"  venv_install_auto "$T_WEB/Photon"
make_venv_launcher "photon" "Photon" "Fast web crawler for OSINT" "$T_WEB/Photon" "python photon.py" "$T_WEB"

_install_theharvester() {
    clone_tool https://github.com/laramies/theHarvester.git "$T_WEB/theHarvester"
    cd "$T_WEB/theHarvester"

    if command -v uv &>/dev/null; then
        uv sync
        return 0
    fi

    if [ ! -d ".venv" ]; then python3 -m venv .venv; fi
    source .venv/bin/activate
    python -m pip install -U pip setuptools --quiet

    if [ -f "pyproject.toml" ]; then
        python -m pip install -e "." --quiet
    elif [ -f "requirements/base.txt" ]; then
        python -m pip install -r requirements/base.txt --quiet
    elif [ -f "requirements.txt" ]; then
        python -m pip install -r requirements.txt --quiet
    else
        warn "theHarvester: no requirements file or pyproject.toml found — run manually"
    fi
    deactivate
}
track "theharvester" _install_theharvester

track_warn "carbon14-clone" clone_tool https://github.com/Lazza/Carbon14.git "$T_EMAIL/Carbon14"
track_warn "carbon14-venv"  venv_install_auto "$T_EMAIL/Carbon14"

track "changedetection-pipx" safe_pipx changedetection.io
track "archivebox-pipx"      safe_pipx archivebox


section_header 11 "DNS & Subdomain Enumeration  →  ~/Tools/04-DNS-Subdomain/"

_install_amass() {
    local amass_bin="$HOME/Downloads/Programs/Amass/amass"
    if [ -f "$amass_bin" ]; then
        info "Amass already installed — skipping"
        return 0
    fi
    cd "$HOME/Downloads"
    wget -q "https://github.com/owasp-amass/amass/releases/download/v5.0.1/amass_Linux_${ARCH}.tar.gz"
    mkdir -p "$HOME/Downloads/Programs/Amass"
    tar -xf "amass_Linux_${ARCH}.tar.gz" -C "$HOME/Downloads/Programs/Amass/"
    local amass_dir
    amass_dir=$(find "$HOME/Downloads/Programs/Amass" -maxdepth 1 -type d -name "amass_*" | head -1)
    if [ -n "$amass_dir" ]; then
        mv "$amass_dir"/* "$HOME/Downloads/Programs/Amass/"
        rm -rf "$amass_dir"
    fi
    rm -f "amass_Linux_${ARCH}.tar.gz"
}
track "amass" _install_amass

track "sublist3r-clone" clone_tool https://github.com/aboul3la/Sublist3r.git "$T_DNS/Sublist3r"
track "sublist3r-venv"  venv_install_auto "$T_DNS/Sublist3r"

track "dnstwist" safe_pipx dnstwist
make_launcher "dnstwist"  "DNSTwist"  "Domain typosquatting scanner"  "dnstwist"  "$T_DNS"

_install_pd_binary() {
    local tool="$1"
    local fallback_url="$2"
    if [ -f "/usr/local/bin/$tool" ]; then
        info "$tool already installed — skipping"
        return 0
    fi
    local pd_arch
    case "$ARCH" in
        amd64) pd_arch="amd64" ;;
        arm64) pd_arch="arm64" ;;
        *)
            fail "$tool: unsupported arch: $ARCH"
            return 1
            ;;
    esac

    local download_url=""

    info "$tool: querying GitHub API for latest release..."
    local api_url="https://api.github.com/repos/projectdiscovery/${tool}/releases/latest"
    download_url=$(curl -sf --max-time 15 "$api_url" \
        | grep -o '"browser_download_url": *"[^"]*"' \
        | grep -i "linux" \
        | grep -i "${pd_arch}" \
        | grep -i "\.zip" \
        | grep -o 'https://[^"]*' \
        | head -1) || true

    if [ -z "$download_url" ]; then
        warn "$tool: GitHub API lookup failed — falling back to pinned release URL"
        download_url="$fallback_url"
    fi

    info "$tool: downloading from $download_url"
    install_static_binary "$tool" "$download_url"
}

track "subfinder" _install_pd_binary subfinder \
    "https://github.com/projectdiscovery/subfinder/releases/download/v2.7.1/subfinder_2.7.1_linux_${ARCH}.zip"
track "dnsx"      _install_pd_binary dnsx \
    "https://github.com/projectdiscovery/dnsx/releases/download/v1.2.1/dnsx_1.2.1_linux_${ARCH}.zip"
track "httpx"     _install_pd_binary httpx \
    "https://github.com/projectdiscovery/httpx/releases/download/v1.6.10/httpx_1.6.10_linux_${ARCH}.zip"


section_header 12 "Phone Number OSINT  →  ~/Tools/05-Phone-OSINT/"

_install_phoneinfoga() {
    if [ -f /usr/local/bin/phoneinfoga ]; then
        info "phoneinfoga already installed — skipping"
        return 0
    fi
    local pig_arch
    case "$ARCH" in
        amd64) pig_arch="x86_64" ;;
        arm64) pig_arch="arm64"  ;;
        *)
            fail "phoneinfoga: unsupported arch: $ARCH"
            return 1
            ;;
    esac
    local tmpdir
    tmpdir=$(mktemp -d)
    wget -q -O "$tmpdir/phoneinfoga.tar.gz" \
        "https://github.com/sundowndev/phoneinfoga/releases/latest/download/phoneinfoga_Linux_${pig_arch}.tar.gz"
    tar -xzf "$tmpdir/phoneinfoga.tar.gz" -C "$tmpdir/"
    sudo mv "$tmpdir/phoneinfoga" /usr/local/bin/
    rm -rf "$tmpdir"
}
track "phoneinfoga" _install_phoneinfoga

track "osint-spy-clone" clone_tool https://github.com/SharadKumar97/OSINT-SPY.git "$T_PHONE/OSINT-SPY"
track "osint-spy-venv"  venv_install_auto "$T_PHONE/OSINT-SPY"


section_header 13 "Metadata Analysis  →  ~/Tools/06-Metadata/"

track "mediainfo-mat2" sudo apt install -y mediainfo-gui mat2
track "xeuledoc"       safe_pipx xeuledoc
track "metagoofil-clone" clone_tool https://github.com/opsdisk/metagoofil.git "$T_METADATA/metagoofil"
track "metagoofil-venv"  venv_install_auto "$T_METADATA/metagoofil"
make_venv_launcher "metagoofil" "Metagoofil" "Document metadata extractor" "$T_METADATA/metagoofil" "python metagoofil.py" "$T_METADATA"


section_header 14 "Image Forensics & Steganography  →  ~/Tools/07-Image-Forensics/"

track "steghide-binwalk-foremost" sudo apt install -y steghide binwalk foremost imagemagick exiv2
track "stegoveritas"              safe_pipx stegoveritas
make_launcher "stegoveritas" "StegOveritas" "Steganography analysis toolkit" "stegoveritas" "$T_IMGFORE"
make_launcher "binwalk" "Binwalk" "Firmware/binary analysis tool" "binwalk" "$T_IMGFORE"
make_launcher "steghide" "Steghide" "Steganography hide/extract" "steghide" "$T_IMGFORE"

_install_stegseek() {
    if command -v stegseek &>/dev/null; then
        info "stegseek already installed — skipping"
        return 0
    fi
    case "$ARCH" in
        amd64) ;;
        *)
            warn "stegseek: amd64 only — skipping on $ARCH"
            return 1
            ;;
    esac

    cd "$HOME/Downloads"

    local ver http_status
    for ver in 0.6.2 0.6.1; do
        local url="https://github.com/RickdeJager/stegseek/releases/download/v${ver}/stegseek_${ver}_amd64.deb"
        http_status=$(curl -sLw "%{http_code}" -o stegseek_amd64.deb "$url")
        if [ "$http_status" = "200" ] && file stegseek_amd64.deb | grep -qi "Debian binary package"; then
            sudo apt install -y ./stegseek_amd64.deb
            rm -f stegseek_amd64.deb
            return 0
        fi
        warn "stegseek: HTTP $http_status for v${ver} .deb — trying next option"
        rm -f stegseek_amd64.deb
    done

    info "stegseek: building from source (no usable .deb found)"
    sudo apt install -y \
        libmcrypt-dev libmhash-dev libjpeg-dev \
        libssl-dev zlib1g-dev 2>/dev/null || true

    local src_dir="$HOME/Downloads/Programs/stegseek_build"
    if [ ! -d "$src_dir" ]; then
        git clone --depth 1 https://github.com/RickdeJager/stegseek.git "$src_dir"
    else
        git -C "$src_dir" pull --ff-only 2>/dev/null || true
    fi

    rm -rf "$src_dir/build"
    mkdir -p "$src_dir/build"
    cd "$src_dir/build"
    cmake .. -DCMAKE_BUILD_TYPE=Release
    make -j"$(nproc)"
    sudo make install
}
track_warn "stegseek" _install_stegseek

_install_sherloq() {
    clone_tool https://github.com/GuidoBartoli/sherloq.git "$T_IMGFORE/sherloq"
    local gui_dir="$T_IMGFORE/sherloq/gui"
    if [ ! -d "$gui_dir" ]; then
        warn "sherloq: gui directory not found at $gui_dir — skipping pip install"
        return 1
    fi
    cd "$gui_dir"
    if [ ! -d ".venv" ]; then python3 -m venv .venv; fi
    source .venv/bin/activate
    python -m pip install -U pip --quiet
    python -m pip install -U setuptools wheel --quiet
    if [ -f "requirements.txt" ]; then
        python -m pip install --no-build-isolation -r requirements.txt --quiet
    fi
    python -m pip install pyside6 --quiet
    deactivate
}
track "sherloq" _install_sherloq


section_header 15 "Document & File Analysis  →  ~/Tools/08-Documents/"

track "poppler-qpdf-binutils" sudo apt install -y poppler-utils qpdf binutils
track "oletools"               safe_pipx oletools
track "tesseract"              sudo apt install -y tesseract-ocr tesseract-ocr-all ocrmypdf
make_launcher "oletools" "OLETools" "Office document malware analysis" "olevba" "$T_DOCS"
make_launcher "ocrmypdf" "OCRmyPDF" "Add OCR text layer to PDFs" "ocrmypdf" "$T_DOCS"
make_launcher "pdfimages" "PDF Images" "Extract images from PDF files" "pdfimages" "$T_DOCS"

_install_pdf_tools() {
    local venv_dir="$HOME/Downloads/Programs/pdf-tools-venv"
    if [ ! -d "$venv_dir" ]; then python3 -m venv "$venv_dir"; fi
    source "$venv_dir/bin/activate"
    python -m pip install -U pip --quiet
    python -m pip install pdfminer.six pymupdf pytesseract --quiet
    deactivate
}
track "pdf-tools-venv" _install_pdf_tools

_install_threatintel_tools() {
    local venv_dir="$HOME/Downloads/Programs/threatintel-venv"
    if [ ! -d "$venv_dir" ]; then python3 -m venv "$venv_dir"; fi
    source "$venv_dir/bin/activate"
    python -m pip install -U pip --quiet
    python -m pip install pymisp stix2 taxii2-client praw --quiet
    deactivate
}
track "threatintel-venv" _install_threatintel_tools


section_header 16 "Network & IP Intelligence  →  ~/Tools/09-OSINT-Frameworks/"

track "nmap-masscan-netdiscover" sudo apt install -y nmap masscan netdiscover

_install_spiderfoot() {
    clone_tool https://github.com/smicallef/spiderfoot.git "$T_FRAMEWORKS/spiderfoot"
    cd "$T_FRAMEWORKS/spiderfoot"
    if [ ! -d ".venv" ]; then python3 -m venv .venv; fi
    source .venv/bin/activate
    python -m pip install -U pip --quiet

    printf 'lxml>=5.2.0\n' > /tmp/spiderfoot-constraints.txt
    python -m pip install "lxml>=5.2.0" --quiet

    if [ -f "requirements.txt" ]; then
        python -m pip install -r requirements.txt \
            --constraint /tmp/spiderfoot-constraints.txt --quiet
    fi
    rm -f /tmp/spiderfoot-constraints.txt
    deactivate
}
track "spiderfoot-venv"  _install_spiderfoot
make_venv_launcher "spiderfoot" "SpiderFoot" "Automated OSINT framework (web UI)" \
    "$T_FRAMEWORKS/spiderfoot" "python sf.py -l 127.0.0.1:5001" "$T_FRAMEWORKS"

track "recon-ng-clone" clone_tool https://github.com/lanmaster53/recon-ng.git "$T_FRAMEWORKS/recon-ng"
track "recon-ng-venv"  venv_install_auto "$T_FRAMEWORKS/recon-ng"
make_venv_launcher "recon-ng" "Recon-ng" "Full-featured web reconnaissance framework" \
    "$T_FRAMEWORKS/recon-ng" "python recon-ng" "$T_FRAMEWORKS"

_sn0int_cleanup_repo() {
    sudo rm -f /etc/apt/sources.list.d/apt-vulns-xyz.list
    sudo rm -f /etc/apt/sources.list.d/apt-vulns-sexy.list
    sudo rm -f /etc/apt/trusted.gpg.d/apt-vulns-xyz.gpg
    sudo rm -f /etc/apt/trusted.gpg.d/apt-vulns-sexy.gpg
    sudo apt update -qq 2>/dev/null || true
}

_install_sn0int() {
    if ! curl -sSf --max-time 15 https://apt.vulns.xyz/kpcyrd.pgp \
            | gpg --dearmor \
            | sudo tee /etc/apt/trusted.gpg.d/apt-vulns-xyz.gpg > /dev/null; then
        warn "sn0int: key fetch/import failed — skipping"
        _sn0int_cleanup_repo
        return 1
    fi

    echo "deb http://apt.vulns.xyz stable main" \
        | sudo tee /etc/apt/sources.list.d/apt-vulns-xyz.list > /dev/null

    if ! sudo apt update -qq 2>/dev/null; then
        warn "sn0int: repo not trusted even after key import — skipping"
        _sn0int_cleanup_repo
        return 1
    fi

    local rc=0
    sudo apt install -y sn0int || rc=$?

    _sn0int_cleanup_repo

    return $rc
}
track "sn0int" _install_sn0int


section_header 17 "Digital Forensics & Memory Analysis  →  ~/Tools/10-Digital-Forensics/"

track "yara" sudo apt install -y yara


track_warn "sleuthkit" sudo apt install -y sleuthkit
track_warn "autopsy"   sudo apt install -y autopsy

_install_wireshark() {
    echo "wireshark-common wireshark-common/install-setuid boolean true" | sudo debconf-set-selections
    sudo apt install -y wireshark
    sudo usermod -aG wireshark "$USER"
}
track "wireshark" _install_wireshark

track "volatility3" safe_pipx "git+https://github.com/volatilityfoundation/volatility3.git"
make_launcher "volatility3" "Volatility 3" "Memory forensics framework" "vol" "$T_FORENSICS"


section_header 18 "Geolocation & Mapping  →  ~/Tools/11-Geolocation/"

track_warn "qgis"     sudo apt install -y qgis
track_warn "gdal-bin" sudo apt install -y gdal-bin

_install_google_earth() {
    if dpkg -l | grep -q google-earth-pro; then
        info "Google Earth Pro already installed — skipping"
        return 0
    fi
    case "$ARCH" in
        amd64)
            cd "$HOME/Downloads"
            wget -q -O google-earth.deb \
                http://dl.google.com/dl/earth/client/current/google-earth-stable_current_amd64.deb
            sudo apt install -y ./google-earth.deb
            rm -f google-earth.deb
            sudo rm -f /etc/apt/sources.list.d/google-earth-pro.list
            sudo rm -f /etc/apt/sources.list.d/google-earth-stable.list
            ;;
        *)
            warn "Google Earth Pro: amd64 only — skipping on $ARCH"
            return 1
            ;;
    esac
}
track "google-earth" _install_google_earth

track "geospy-clone" clone_tool https://github.com/atiilla/geospy.git "$T_GEO/geospy"
track "geospy-venv"  venv_install_auto "$T_GEO/geospy"
make_venv_launcher "geospy" "GeoSpy" "AI-powered image geolocation" "$T_GEO/geospy" "python geospy.py" "$T_GEO"


section_header 19 "Dark Web & Anonymity  →  ~/Tools/12-Dark-Web/"

track      "tor-proxychains-torsocks" sudo apt install -y tor torsocks proxychains4
track      "kalitorify-clone"         clone_tool https://github.com/brainfucksec/kalitorify.git "$T_DARKWEB/kalitorify"
track_warn "onionshare"               flatpak install -y flathub org.onionshare.OnionShare


section_header 20 "OPSEC & Privacy Hardening  →  ~/Tools/15-OPSEC-Privacy/"

for PKG in ufw fail2ban firejail firetools apparmor apparmor-utils \
           auditd aide lynis rkhunter chkrootkit \
           clamav clamav-daemon secure-delete wipe; do
    track_warn "pkg-$PKG" sudo apt install -y "$PKG"
done
track_warn "pkg-clamtk" sudo apt install -y clamtk

_run_freshclam() {
    sudo systemctl stop clamav-freshclam 2>/dev/null || true
    sudo freshclam
    sudo systemctl start clamav-freshclam 2>/dev/null || true
}
track_warn "freshclam" _run_freshclam

_run_rkhunter_update() {
    sudo rkhunter --update --nocolors --quiet || true
}
track_warn "rkhunter-upd" _run_rkhunter_update

_configure_ufw() {
    sudo ufw default deny incoming
    sudo ufw default allow outgoing
    sudo ufw --force enable
}
track "ufw-rules" _configure_ufw

track "keepassxc-gocryptfs-age" sudo apt install -y keepassxc gocryptfs age

_install_veracrypt() {
    if dpkg -l | grep -q veracrypt; then
        info "VeraCrypt already installed — skipping"
        return 0
    fi
    local vc_ver="1.26.24"
    local vc_deb
    case "$ARCH" in
        amd64) vc_deb="veracrypt-${vc_ver}-Debian-12-amd64.deb" ;;
        arm64) vc_deb="veracrypt-${vc_ver}-Debian-12-arm64.deb" ;;
        *)
            warn "VeraCrypt: no binary for arch: $ARCH — download manually from https://veracrypt.fr"
            return 1
            ;;
    esac
    cd "$HOME/Downloads"
    if ! wget -q "https://github.com/veracrypt/VeraCrypt/releases/download/VeraCrypt_${vc_ver}/${vc_deb}"; then
        warn "VeraCrypt download failed — check https://veracrypt.fr/en/Downloads.html for the correct filename"
        return 1
    fi
    sudo apt install -y "./${vc_deb}"
    rm -f "$vc_deb"
}
track_warn "veracrypt" _install_veracrypt

track_warn "cryptomator" flatpak install -y flathub org.cryptomator.Cryptomator
track_warn "element"     flatpak install -y flathub im.riot.Riot

echo "macchanger macchanger/automatically_run boolean false" | sudo debconf-set-selections
track "network-privacy" sudo apt install -y \
    dnscrypt-proxy wireguard-tools \
    openvpn network-manager-openvpn network-manager-openvpn-gnome \
    macchanger aircrack-ng

_install_signal() {
    if dpkg -l | grep -q signal-desktop; then
        info "Signal already installed — skipping"
        return 0
    fi
    cd "$HOME/Downloads"
    wget -O- https://updates.signal.org/desktop/apt/keys.asc \
        | gpg --dearmor > signal-desktop-keyring.gpg
    sudo tee /usr/share/keyrings/signal-desktop-keyring.gpg < signal-desktop-keyring.gpg > /dev/null
    rm -f signal-desktop-keyring.gpg
    echo "deb [arch=${ARCH} signed-by=/usr/share/keyrings/signal-desktop-keyring.gpg] https://updates.signal.org/desktop/apt xenial main" \
        | sudo tee /etc/apt/sources.list.d/signal-xenial.list > /dev/null
    sudo apt update
    sudo apt install -y signal-desktop
}
track "signal-desktop" _install_signal

track_warn "disable-bluetooth" sudo systemctl disable --now bluetooth.service
track_warn "disable-cups"      sudo systemctl disable --now cups.service
track_warn "disable-avahi"     sudo systemctl disable --now avahi-daemon.service
track      "set-hostname"      sudo hostnamectl set-hostname osint-vm

_install_mac_spoof() {
    local primary_iface
    primary_iface=$(ip route | awk '/default/ {print $5}' | head -1)
    if [ -z "$primary_iface" ]; then
        warn "MAC spoof: no default interface found — skipping"
        return 1
    fi
    sudo tee /etc/NetworkManager/dispatcher.d/99-macspoof > /dev/null << DISP
INTERFACE="\$1"
STATUS="\$2"
if [ "\$INTERFACE" = "${primary_iface}" ] && [ "\$STATUS" = "up" ]; then
    macchanger -r "\$INTERFACE" || true
fi
DISP
    sudo chmod +x /etc/NetworkManager/dispatcher.d/99-macspoof
}

if [ "${MAC_SPOOF:-0}" = "1" ]; then
    track "mac-spoof-dispatcher" _install_mac_spoof
else
    warn "MAC_SPOOF not set — skipping MAC randomization. Export MAC_SPOOF=1 to enable."
fi


section_header 21 "Data Wrangling & Link Analysis  →  ~/Tools/14-Data-Analysis/"

track      "graphviz"      sudo apt install -y graphviz
track_warn "miller"        sudo apt install -y miller
make_launcher "sqlitebrowser" "SQLite Browser" "Browse/edit SQLite databases" "sqlitebrowser" "$T_DATA"
track_warn "sqlitebrowser" sudo apt install -y sqlitebrowser
track_warn "openrefine"    sudo apt install -y openrefine
track_warn "gephi"         flatpak install -y flathub org.gephi.Gephi

_install_yq() {
    if [ -f /usr/local/bin/yq ]; then
        info "yq already installed — skipping"
        return 0
    fi
    local yq_arch
    case "$ARCH" in
        amd64) yq_arch="amd64" ;;
        arm64) yq_arch="arm64" ;;
        *)
            warn "yq: unsupported arch: $ARCH"
            return 1
            ;;
    esac
    sudo wget -q -O /usr/local/bin/yq \
        "https://github.com/mikefarah/yq/releases/download/v4.52.4/yq_linux_${yq_arch}"
    sudo chmod +x /usr/local/bin/yq
}
track "yq" _install_yq

track "csvkit" safe_pipx csvkit

warn "Maltego CE: download manually from https://www.maltego.com/downloads/"


section_header 22 "Screen Recording & Documentation  →  ~/Tools/16-Media-Video/"

track      "kazam-flameshot-peek" sudo apt install -y kazam flameshot peek
track_warn "obs-studio"           flatpak install -y flathub com.obsproject.Studio


section_header 23 "CyberChef — Local Install"

_install_cyberchef() {
    local dest="$HOME/Downloads/Programs/CyberChef"
    if [ -d "$dest" ]; then
        info "CyberChef already installed — skipping"
        return 0
    fi
    local api_resp cc_url
    api_resp=$(curl -sf --max-time 15 "https://api.github.com/repos/gchq/CyberChef/releases/latest" || true)
    cc_url=$(printf "%s" "$api_resp" \
        | grep -o '"browser_download_url": *"[^"]*CyberChef[^"]*\.zip"' \
        | grep -o 'https://[^"]*' \
        | head -1)

    if [ -z "$cc_url" ]; then
        info "CyberChef: API lookup empty — trying releases page scrape"
        cc_url=$(curl -sf "https://github.com/gchq/CyberChef/releases/latest" \
            | grep -o '/gchq/CyberChef/releases/download/[^"]*CyberChef[^"]*\.zip' \
            | head -1 \
            | sed 's|^|https://github.com|')
    fi

    if [ -z "$cc_url" ]; then
        warn "CyberChef: could not resolve download URL — visit https://github.com/gchq/CyberChef/releases"
        return 1
    fi

    info "CyberChef: downloading from $cc_url"
    local tmpzip; tmpzip=$(mktemp --suffix=.zip)
    local http_code
    http_code=$(curl -sLw "%{http_code}" -o "$tmpzip" "$cc_url")
    if [ "$http_code" != "200" ] || ! file "$tmpzip" | grep -qi "zip"; then
        warn "CyberChef: download failed (HTTP $http_code) — skipping"
        rm -f "$tmpzip"
        return 1
    fi
    mkdir -p "$dest"
    unzip -q "$tmpzip" -d "$dest/"
    rm -f "$tmpzip"
    local html; html=$(find "$dest" -name "CyberChef_*.html" | head -1)
    if [ -n "$html" ]; then
        make_launcher "cyberchef" "CyberChef" "Local GCHQ data transformation toolkit" \
            "xdg-open \"${html}\"" "$T_DATA" "text-html"
    fi
}
track "cyberchef" _install_cyberchef


section_header 24 "Final System Update & Cleanup"

track      "final-apt-upgrade"  bash -c "sudo apt update && sudo apt upgrade -y"
track_warn "apt-fix-missing"    sudo apt update --fix-missing
track_warn "apt-fix-broken"     sudo apt --fix-broken install
track      "apt-autoremove"     sudo apt autoremove -y


section_header 25 "Helper Scripts & Desktop Integration"

mkdir -p "$HOME/Documents/scripts"

if [ -n "${IT_USER:-}" ] && [ -n "${IT_PASS:-}" ]; then
    cd "$HOME/Documents/scripts"
    for SCRIPT in api domain framework image metadata update user video; do
        track_warn "script-${SCRIPT}" curl -fsSL -u "${IT_USER}:${IT_PASS}" \
            -O "https://inteltechniques.com/osintvm/${SCRIPT}.sh"
        track_warn "desktop-${SCRIPT}" curl -fsSL -u "${IT_USER}:${IT_PASS}" \
            -O "https://inteltechniques.com/osintvm/${SCRIPT}.desktop"
        track_warn "icon-${SCRIPT}" curl -fsSL -u "${IT_USER}:${IT_PASS}" \
            -O "https://inteltechniques.com/osintvm/${SCRIPT}.png"
        chmod +x "${SCRIPT}.sh" 2>/dev/null || true
    done
    for EXTRA in search update; do
        track_warn "desktop-extra-${EXTRA}" curl -fsSL -u "${IT_USER}:${IT_PASS}" \
            -O "https://inteltechniques.com/osintvm/${EXTRA}.desktop"
        track_warn "icon-extra-${EXTRA}" curl -fsSL -u "${IT_USER}:${IT_PASS}" \
            -O "https://inteltechniques.com/osintvm/${EXTRA}.png"
    done
    track_warn "move-desktops" sudo mv "$HOME/Documents/scripts/"*.desktop /usr/share/applications/ 2>/dev/null || true
else
    warn "IT_USER / IT_PASS not set — skipping inteltechniques.com helper script download."
fi

_install_desktop_tools() {
    cd "$HOME/Desktop"
    curl -fsSLO https://inteltechniques.com/data/osintbook11/tools.zip
    unzip -o tools.zip -d "$HOME/Desktop/"
    rm -f tools.zip
    rm -rf "$HOME/Desktop/__MACOSX"
}
track_warn "desktop-tools-bundle" _install_desktop_tools


section_header 26 "GNOME Dock Favorites"

_configure_dock_favorites() {
    gsettings set org.gnome.shell favorite-apps "[]"
    gsettings set org.gnome.shell favorite-apps "[
      'firefox-esr.desktop',
      'brave-browser.desktop',
      'org.torproject.torbrowser-launcher.desktop',
      'org.gnome.Nautilus.desktop',
      'org.gnome.Terminal.desktop',
      'update.desktop',
      'search.desktop',
      'video.desktop',
      'user.desktop',
      'image.desktop',
      'domain.desktop',
      'metadata.desktop',
      'framework.desktop',
      'api.desktop',
      'google-earth-pro.desktop',
      'kazam.desktop',
      'org.flameshot.Flameshot.desktop',
      'keepassxc.desktop',
      'org.gnome.Settings.desktop'
    ]"
    gsettings --schemadir "$DOCK_SCHEMA_DIR" \
        set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size 32
}
track_warn "dock-favorites" _configure_dock_favorites


section_header 27 "GNOME Application Folders & Grid Organization"

_configure_gnome_app_folders() {
    local base="org.gnome.desktop.app-folders"

    gsettings set "${base}" folder-children \
        "['OSINT-Social', 'OSINT-Email', 'OSINT-Web', 'OSINT-DNS', 'OSINT-Phone',
          'OSINT-Metadata', 'OSINT-ImageForensics', 'OSINT-Documents',
          'OSINT-Frameworks', 'OSINT-Forensics', 'OSINT-Geo', 'OSINT-DarkWeb',
          'OSINT-CryptoHash', 'OSINT-DataAnalysis', 'OPSEC-Privacy', 'Media-Video']"

    _gfolder() {
        local id="$1" name="$2"; shift 2
        local fpath="/org/gnome/desktop/app-folders/folders/${id}/"
        gsettings set "${base}.folder:${fpath}" name  "$name"
        local list; list=$(printf "'%s'," "$@"); list="[${list%,}]"
        gsettings set "${base}.folder:${fpath}" apps  "$list"
        gsettings set "${base}.folder:${fpath}" categories "['Network','Security']" 2>/dev/null || true
    }

    _gfolder "OSINT-Social" "Social Media OSINT" \
        "sherlock.desktop" "socialscan.desktop" "maigret.desktop" \
        "blackbird.desktop" "whatsmyname.desktop" "osintgram.desktop" \
        "linkedin2username.desktop" "holehe.desktop" "bdfr.desktop" \
        "twayback.desktop" "crosslinked.desktop" "telepathy.desktop"

    _gfolder "OSINT-Email" "Email & Breach" \
        "ghunt.desktop" "h8mail.desktop" "emailfinder.desktop" "holehe.desktop"

    _gfolder "OSINT-Web" "Web Recon & Archival" \
        "photon.desktop" "gallery-dl.desktop" "instaloader.desktop" \
        "toutatis.desktop" "waybackpy.desktop" "waybackpack.desktop" \
        "archivebox.desktop" "ia.desktop" "httrack.desktop"

    _gfolder "OSINT-DNS" "DNS & Subdomain" \
        "dnstwist.desktop" "amass.desktop" "sublist3r.desktop" \
        "subfinder.desktop" "dnsx.desktop" "httpx.desktop"

    _gfolder "OSINT-Phone" "Phone OSINT" \
        "phoneinfoga.desktop"

    _gfolder "OSINT-Metadata" "Metadata Analysis" \
        "metagoofil.desktop" "mat2.desktop" "xeuledoc.desktop"

    _gfolder "OSINT-ImageForensics" "Image Forensics" \
        "stegoveritas.desktop" "steghide.desktop" "binwalk.desktop" "sherloq.desktop"

    _gfolder "OSINT-Documents" "Document Analysis" \
        "oletools.desktop" "ocrmypdf.desktop" "pdfimages.desktop"

    _gfolder "OSINT-Frameworks" "OSINT Frameworks" \
        "spiderfoot.desktop" "recon-ng.desktop" "maltego.desktop"

    _gfolder "OSINT-Forensics" "Digital Forensics" \
        "volatility3.desktop" "wireshark.desktop" "autopsy.desktop"

    _gfolder "OSINT-Geo" "Geolocation" \
        "geospy.desktop" "google-earth-pro.desktop" "qgis.desktop"

    _gfolder "OSINT-DarkWeb" "Dark Web & Anonymity" \
        "org.torproject.torbrowser-launcher.desktop" \
        "org.onionshare.OnionShare.desktop" \
        "kalitorify.desktop"

    _gfolder "OSINT-CryptoHash" "Crypto & Hashing" \
        "search-that-hash.desktop" "name-that-hash.desktop" \
        "keepassxc.desktop" "org.cryptomator.Cryptomator.desktop"

    _gfolder "OSINT-DataAnalysis" "Data Analysis" \
        "sqlitebrowser.desktop" "openrefine.desktop" \
        "org.gephi.Gephi.desktop" "cyberchef.desktop"

    _gfolder "OPSEC-Privacy" "OPSEC & Privacy" \
        "signal-desktop.desktop" "im.riot.Riot.desktop" \
        "firetools.desktop" "keepassxc.desktop"

    _gfolder "Media-Video" "Media & Video" \
        "vlc.desktop" "com.obsproject.Studio.desktop" \
        "kazam.desktop" "org.flameshot.Flameshot.desktop"
}
track_warn "gnome-app-folders" _configure_gnome_app_folders

_write_category_readmes() {
    local _now; _now=$(date +%Y-%m-%d)

    _readme() {
        cat > "$1/README.md" << RDEOF
Generated by OSINT+OPSEC VM Bootstrap — ${_now}

Tools in this directory were installed as Python virtual environments.
To run a tool, open the corresponding .desktop launcher or:

  cd <tool-dir>
  source .venv/bin/activate
  python <entry-point> --help
RDEOF
    }

    for _d in "$T_SOCIAL" "$T_EMAIL" "$T_WEB" "$T_DNS" "$T_PHONE" \
               "$T_METADATA" "$T_IMGFORE" "$T_DOCS" "$T_FRAMEWORKS" \
               "$T_FORENSICS" "$T_GEO" "$T_DARKWEB" "$T_CRYPTO" \
               "$T_DATA" "$T_OPSEC" "$T_MEDIA"; do
        _readme "$_d"
    done
}
track "category-readmes" _write_category_readmes


section_header 28 "Firefox Extensions (OSINT Techniques 11th Ed.)"

_install_firefox_extensions() {

    local -a EXTENSIONS=(
        "Firefox Multi-Account Containers|multi-account-containers|@testpilot-containers"
        "uBlock Origin|ublock-origin|uBlock0@raymondhill.net"
        "DownThemAll|downthemall|{DDC359D1-844A-42a7-9AA1-88A850A938A8}"
        "Bulk Media Downloader|bulk-media-downloader|bulk_media_downloader@engy.us"
        "FireShot|fireshot|fireshot@pagehelper.net"
        "Nimbus Screenshot|nimbus-screenshot|{5c3ef43b-9671-4cc8-a57a-e027e16c9d0b}"
        "SingleFile|single-file|{531906d3-e22f-4a6c-a102-8057b88a1a63}"
        "Exif Viewer Classic|exif-viewer|exif-viewer-classic@no.email"
        "User-Agent Switcher and Manager|user-agent-string-switcher|{a6c4a591-f1b2-4f03-b3ff-767e5bedf4e7}"
        "Image Search Options|image-search-options|image_search_options@saucefactory.net"
        "Search By Image|search_by_image|{2e5ff8c8-32fe-46d0-9fc8-6b8986621f3c}"
        "Web Archives|view-page-archive|{B9FE2A24-D51B-4FE4-B5A6-47DCE9CC32B7}"
        "Copy Selected Links|copy-selected-links|copy-selected-links@erisin.es"
        "OneTab|onetab|onetab@james.gc.ca"
        "Stream Detector|hls-stream-detector|{19c5d5ea-b7cc-4057-b4c5-dd09c1f0282d}"
        "The m3u8 Stream Detector|the-m3u8-stream-detector|the-m3u8-stream-detector@mozilla"
    )

    local profile_glob="$HOME/.mozilla/firefox/*.default-esr*"
    local profile_dir
    profile_dir="$(ls -d $profile_glob 2>/dev/null | head -1)"

    if [ -z "$profile_dir" ]; then
        info "firefox-ext: launching Firefox briefly to initialise default profile..."
        timeout 8 firefox-esr --headless --no-remote >/dev/null 2>&1 || true
        profile_dir="$(ls -d $profile_glob 2>/dev/null | head -1)"
    fi

    if [ -z "$profile_dir" ]; then
        warn "firefox-ext: could not locate Firefox ESR profile dir — skipping"
        return 1
    fi
    info "firefox-ext: profile found at $profile_dir"

    local template_url="https://inteltechniques.com/data/osintvm/ff-template.zip"
    local template_zip="$HOME/Downloads/Programs/ff-template.zip"
    local template_dir="$HOME/.mozilla/firefox/ff-template"

    if curl -fsSL --max-time 30 -o "$template_zip" "$template_url" 2>/dev/null; then
        info "firefox-ext: ff-template.zip downloaded — applying profile..."
        unzip -qo "$template_zip" -d "$HOME/.mozilla/firefox/" 2>/dev/null || true
        if [ -d "$template_dir" ]; then
            cp -Rf "$template_dir"/. "$profile_dir/"
            info "firefox-ext: Bazzell ff-template profile applied"
        else
            warn "firefox-ext: ff-template dir missing after unzip (non-fatal — policies.json will handle install)"
        fi
        rm -f "$template_zip"
    else
        warn "firefox-ext: ff-template.zip unavailable — policies.json force-install will handle all extensions"
    fi


    local amo_base="https://addons.mozilla.org/firefox/downloads/latest"

    local ext_json=""
    for entry in "${EXTENSIONS[@]}"; do
        local slug id
        slug="$(echo "$entry" | cut -d'|' -f2)"
        id="$(echo "$entry"   | cut -d'|' -f3)"
        ext_json+="      \"${id}\": {
        \"installation_mode\": \"force_installed\",
        \"install_url\": \"${amo_base}/${slug}/addon-${slug}-latest.xpi\"
      },"$'\n'
    done
    ext_json="${ext_json%,$'\n'}"

    local policies_json
    policies_json="$(cat <<POLICY
{
  "policies": {
    "ExtensionSettings": {
${ext_json}
    },
    "BlockAboutConfig": false,
    "DisableFirefoxStudies": true,
    "DisableTelemetry": true
  }
}
POLICY
)"

    for policies_dir in "/etc/firefox-esr/policies" "/etc/firefox/policies"; do
        if sudo mkdir -p "$policies_dir" 2>/dev/null; then
            echo "$policies_json" | sudo tee "$policies_dir/policies.json" > /dev/null
            info "firefox-ext: policies.json (force_installed) written to $policies_dir"
        fi
    done


    _normalise_id() {
        echo "$1" | tr '[:upper:]' '[:lower:]' | tr '@{}.' '____'
    }

    local widget_list=""
    for entry in "${EXTENSIONS[@]}"; do
        local id norm widget
        id="$(echo "$entry" | cut -d'|' -f3)"
        norm="$(_normalise_id "$id")"
        widget="${id}_${norm}-browser-action"
        widget_list+="\"${widget}\","
    done
    widget_list="${widget_list%,}"

    local navbar_currentset
    navbar_currentset="back-button,forward-button,stop-reload-button,urlbar-container,downloads-button,${widget_list},unified-extensions-button"

    local xulstore_file="$profile_dir/xulstore.json"
    python3 - "$xulstore_file" "$navbar_currentset" <<'PYEOF'
import sys, json, os

xulstore_path = sys.argv[1]
currentset    = sys.argv[2]

if os.path.isfile(xulstore_path):
    try:
        with open(xulstore_path) as f:
            data = json.load(f)
    except Exception:
        data = {}
else:
    data = {}

chrome_url = "chrome://browser/content/browser.xhtml"
data.setdefault(chrome_url, {})
data[chrome_url].setdefault("nav-bar", {})
data[chrome_url]["nav-bar"]["currentset"] = currentset
data[chrome_url]["nav-bar"]["customized"] = "true"

with open(xulstore_path, "w") as f:
    json.dump(data, f, indent=2)

print(f"xulstore.json updated: {xulstore_path}")
PYEOF
    info "firefox-ext: xulstore.json written — all extension buttons pinned to NavBar"


    local userjs="$profile_dir/user.js"
    cat >> "$userjs" <<'USERJS'

// ── OSINT VM: Firefox Extension Auto-Activation (v11) ──────────────────
// Suppress permission doorhangers so force_installed extensions activate
// silently on first launch without requiring any user click.
user_pref("extensions.autoDisableScopes", 0);
user_pref("extensions.enabledScopes", 15);
user_pref("extensions.startupScanScopes", 15);
user_pref("extensions.ui.lastCategory", "addons://list/extension");
user_pref("extensions.pendingOperations", false);
// Disable the "new extension added" notification banner
user_pref("extensions.webextPermissionPrompts", false);
user_pref("extensions.postDownloadThirdPartyPrompt", false);
// Ensure toolbar customisation state is respected
user_pref("browser.uiCustomization.state", "");
USERJS
    info "firefox-ext: user.js extension prefs written — doorhangers suppressed"

    info "firefox-ext: setup complete — all extensions will be enabled and toolbar-pinned on next Firefox launch"
}
track "firefox-extensions" _install_firefox_extensions


print_summary

echo ""
echo "${BOLD}${YELLOW}  ╔══════════════════════════════════════════════════════════════╗${RESET}"
echo "${BOLD}${YELLOW}  ║  ⚠  REBOOT REQUIRED                                         ║${RESET}"
echo "${BOLD}${YELLOW}  ║                                                              ║${RESET}"
echo "${BOLD}${YELLOW}  ║  Please reboot to finalize:                                  ║${RESET}"
echo "${BOLD}${YELLOW}  ║    • Wireshark group membership                              ║${RESET}"
echo "${BOLD}${YELLOW}  ║    • AppArmor / auditd service activation                    ║${RESET}"
echo "${BOLD}${YELLOW}  ║    • MAC spoof dispatcher (if enabled)                       ║${RESET}"
echo "${BOLD}${YELLOW}  ║    • GNOME extension reload                                  ║${RESET}"
echo "${BOLD}${YELLOW}  ╚══════════════════════════════════════════════════════════════╝${RESET}"
echo ""
echo "  ${DIM}Tools installed to: ~/Tools/<category>/${RESET}"
echo "  ${DIM}App launchers in:   ~/.local/share/applications/${RESET}"
echo "  ${DIM}Full log:           $LOG_FILE${RESET}"
echo ""