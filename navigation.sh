#!/usr/bin/env bash

set -euo pipefail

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

if [ -t 1 ] && command -v tput &>/dev/null && tput colors &>/dev/null 2>&1 && [ "$(tput colors)" -ge 8 ]; then
    _C=1
else
    _C=0
fi
_tc() { [ "$_C" = 1 ] && tput "$@" 2>/dev/null || printf ''; }

RED="$(_tc setaf 1)";   GREEN="$(_tc setaf 2)";  YELLOW="$(_tc setaf 3)"
BLUE="$(_tc setaf 4)";  CYAN="$(_tc setaf 6)";   WHITE="$(_tc setaf 7)"
BOLD="$(_tc bold)";     DIM="$(_tc dim)";         RESET="$(_tc sgr0)"
MAGENTA="$(_tc setaf 5)"

_check() {
    command -v "$1" &>/dev/null && echo "${GREEN}✓${RESET}" || echo "${RED}✗${RESET}"
}

_check_file() {
    [ -f "$1" ] && echo "${GREEN}✓${RESET}" || echo "${RED}✗${RESET}"
}

_check_dir() {
    [ -d "$1" ] && echo "${GREEN}✓${RESET}" || echo "${RED}✗${RESET}"
}

_run() {
    local name="$1"; shift
    clear
    echo ""
    echo "${BOLD}${CYAN}  ┌─ Launching: $name ──────────────────────────────────────────┐${RESET}"
    echo "${BOLD}${CYAN}  │  Press Ctrl+C or close the terminal to stop.                │${RESET}"
    echo "${BOLD}${CYAN}  └─────────────────────────────────────────────────────────────┘${RESET}"
    echo ""
    eval "$@"
    echo ""
    echo "${DIM}  [process exited — press Enter to return]${RESET}"
    read -r
}

_run_venv() {
    local name="$1"
    local venv_dir="$2"
    local entry="$3"
    if [ ! -d "$venv_dir/.venv" ]; then
        echo "${RED}  [✗] venv not found at $venv_dir/.venv — was it installed?${RESET}"
        echo "${DIM}  Press Enter to return.${RESET}"
        read -r
        return
    fi
    _run "$name" "bash -c 'source \"$venv_dir/.venv/bin/activate\" && cd \"$venv_dir\" && $entry; exec bash'"
}

_header() {
    clear
    echo ""
    echo "${BOLD}${CYAN}  ╔══════════════════════════════════════════════════════════════╗${RESET}"
    echo "${BOLD}${CYAN}  ║    ██████╗ ███████╗██╗███╗   ██╗████████╗                    ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ██╔═══██╗██╔════╝██║████╗  ██║╚══██╔══╝                    ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ██║   ██║███████╗██║██╔██╗ ██║   ██║                       ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ██║   ██║╚════██║██║██║╚██╗██║   ██║                       ║${RESET}"
    echo "${BOLD}${CYAN}  ║   ╚██████╔╝███████║██║██║ ╚████║   ██║    + OPSEC            ║${RESET}"
    echo "${BOLD}${CYAN}  ║    ╚═════╝ ╚══════╝╚═╝╚═╝  ╚═══╝   ╚═╝  Tool Navigator       ║${RESET}"
    echo "${BOLD}${CYAN}  ║                                            Debian 13 + GNOME ║${RESET}"
    echo "${BOLD}${CYAN}  ╚══════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
}

_section_header() {
    local icon="$1"
    local title="$2"
    echo ""
    printf "${BOLD}${BLUE}  ┌─ %s  %-56s┐${RESET}\n" "$icon" "$title"
    printf "${BOLD}${BLUE}  └────────────────────────────────────────────────────────────┘${RESET}\n"
    echo ""
}

_prompt() {
    echo ""
    printf "${BOLD}${WHITE}  ❯ ${RESET}"
    read -r CHOICE
    CHOICE="${CHOICE// /}"
}

_invalid() {
    echo ""
    echo "${YELLOW}  [!] Invalid option. Try again.${RESET}"
    sleep 0.8
}

_not_installed() {
    echo ""
    echo "${RED}  [✗] Tool not found. Was it installed during bootstrap?${RESET}"
    echo "${DIM}  Press Enter to return.${RESET}"
    read -r
}

menu_main() {
    while true; do
        _header
        echo "  ${BOLD}Select a category:${RESET}"
        echo ""
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 1" "Username & Social Media OSINT"  "sherlock, maigret, blackbird…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 2" "Email & Breach Intelligence"    "ghunt, h8mail, holehe, eyes…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 3" "Web Recon & Crawling"           "photon, eyewitness, harvester…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 4" "Media Download & Archival"      "yt-dlp, gallery-dl, waybackpy…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 5" "DNS & Subdomain Enumeration"    "subfinder, amass, dnsx…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 6" "Phone Number OSINT"             "phoneinfoga, osint-spy…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 7" "Metadata Analysis"              "exiftool, mat2, metagoofil…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 8" "Image Forensics & Stego"        "sherloq, stegseek, binwalk…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" " 9" "Document & File Analysis"       "oletools, ocrmypdf, pdfimages…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "10" "Network & IP Intelligence"      "nmap, spiderfoot, recon-ng…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "11" "Crypto & Hash Tools"            "search-that-hash, hashcat…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "12" "Digital Forensics"              "volatility3, wireshark, yara…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "13" "Geolocation & Mapping"          "geospy, google-earth, qgis…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "14" "Dark Web & Anonymity"           "tor, torsocks, onionshare…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "15" "OPSEC & Privacy Hardening"      "signal, veracrypt, firejail…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "16" "Media & Screen Recording"       "vlc, obs, kazam, flameshot…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "17" "Data Analysis & Link Tools"     "cyberchef, maltego, csvkit…"
        printf "  ${CYAN}%2s${RESET}  ${BOLD}%-32s${RESET}  %s\n" "18" "Browsers"                       "firefox-esr, brave, tor-browser…"
        echo ""
        printf "  ${DIM}%2s  %-32s${RESET}\n" " q" "Quit"
        _prompt
        case "$CHOICE" in
             1) menu_social     ;;
             2) menu_email      ;;
             3) menu_web        ;;
             4) menu_media_dl   ;;
             5) menu_dns        ;;
             6) menu_phone      ;;
             7) menu_metadata   ;;
             8) menu_imgfore    ;;
             9) menu_docs       ;;
            10) menu_network    ;;
            11) menu_crypto     ;;
            12) menu_forensics  ;;
            13) menu_geo        ;;
            14) menu_darkweb    ;;
            15) menu_opsec      ;;
            16) menu_media_rec  ;;
            17) menu_data       ;;
            18) menu_browsers   ;;
             q|Q) clear; exit 0 ;;
             *) _invalid ;;
        esac
    done
}

menu_social() {
    while true; do
        _header
        _section_header "👤" "Username & Social Media OSINT"
        printf "  ${CYAN}%2s${RESET}  $(_check sherlock)  ${BOLD}%-28s${RESET}  %s\n"  " 1" "Sherlock"          "Username hunt across 300+ sites"
        printf "  ${CYAN}%2s${RESET}  $(_check socialscan)  ${BOLD}%-28s${RESET}  %s\n" " 2" "SocialScan"       "Email/username availability checker"
        printf "  ${CYAN}%2s${RESET}  $(_check maigret)  ${BOLD}%-28s${RESET}  %s\n"   " 3" "Maigret"           "Deep username OSINT (500+ sites)"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_SOCIAL/blackbird")  ${BOLD}%-28s${RESET}  %s\n" " 4" "Blackbird"   "Multi-platform username search"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_SOCIAL/WhatsMyName-Python")  ${BOLD}%-28s${RESET}  %s\n" " 5" "WhatsMyName" "Username enumeration (community list)"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_SOCIAL/Osintgram")  ${BOLD}%-28s${RESET}  %s\n" " 6" "Osintgram"  "Instagram OSINT toolkit"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_SOCIAL/linkedin2username")  ${BOLD}%-28s${RESET}  %s\n" " 7" "LinkedIn2Username" "LinkedIn email/username harvester"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_SOCIAL/Telepathy")  ${BOLD}%-28s${RESET}  %s\n" " 8" "Telepathy"   "Telegram OSINT tool"
        printf "  ${CYAN}%2s${RESET}  $(_check bdfr)  ${BOLD}%-28s${RESET}  %s\n"      " 9" "BDFR"              "Bulk Reddit downloader"
        printf "  ${CYAN}%2s${RESET}  $(_check twayback)  ${BOLD}%-28s${RESET}  %s\n" "10" "Twayback"           "Twitter/X archive OSINT"
        printf "  ${CYAN}%2s${RESET}  $(_check crosslinked)  ${BOLD}%-28s${RESET}  %s\n" "11" "CrossLinked"   "LinkedIn email harvester"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_SOCIAL/Mr.Holmes")  ${BOLD}%-28s${RESET}  %s\n" "12" "Mr.Holmes"  "Username/email/domain OSINT"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1)  command -v sherlock &>/dev/null && _run "Sherlock" "sherlock" || _not_installed ;;
            2)  command -v socialscan &>/dev/null && _run "SocialScan" "socialscan" || _not_installed ;;
            3)  command -v maigret &>/dev/null && _run "Maigret" "maigret" || _not_installed ;;
            4)  _run_venv "Blackbird" "$T_SOCIAL/blackbird" "python blackbird.py" ;;
            5)  _run_venv "WhatsMyName" "$T_SOCIAL/WhatsMyName-Python" "python whatsmyname.py" ;;
            6)  _run_venv "Osintgram" "$T_SOCIAL/Osintgram" "python main.py" ;;
            7)  _run_venv "LinkedIn2Username" "$T_SOCIAL/linkedin2username" "python linkedin2username.py" ;;
            8)  _run_venv "Telepathy" "$T_SOCIAL/Telepathy" "python telepathy.py" ;;
            9)  command -v bdfr &>/dev/null && _run "BDFR" "bdfr" || _not_installed ;;
            10) command -v twayback &>/dev/null && _run "Twayback" "twayback" || _not_installed ;;
            11) command -v crosslinked &>/dev/null && _run "CrossLinked" "crosslinked" || _not_installed ;;
            12) [ -d "$T_SOCIAL/Mr.Holmes" ] && _run "Mr.Holmes" "cd '$T_SOCIAL/Mr.Holmes' && bash mr.holmes.sh" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_email() {
    while true; do
        _header
        _section_header "📧" "Email & Breach Intelligence"
        printf "  ${CYAN}%2s${RESET}  $(_check ghunt)  ${BOLD}%-28s${RESET}  %s\n"     " 1" "GHunt"         "Google account OSINT"
        printf "  ${CYAN}%2s${RESET}  $(_check h8mail)  ${BOLD}%-28s${RESET}  %s\n"    " 2" "H8mail"        "Email breach lookup tool"
        printf "  ${CYAN}%2s${RESET}  $(_check holehe)  ${BOLD}%-28s${RESET}  %s\n"    " 3" "Holehe"        "Email-to-account finder"
        printf "  ${CYAN}%2s${RESET}  $(_check emailfinder)  ${BOLD}%-28s${RESET}  %s\n" " 4" "EmailFinder" "Corporate email harvester"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_EMAIL/eyes/Eyes")  ${BOLD}%-28s${RESET}  %s\n" " 5" "Eyes"  "Email breach searcher"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_EMAIL/Carbon14")  ${BOLD}%-28s${RESET}  %s\n"  " 6" "Carbon14" "Dating a web page by its links"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v ghunt &>/dev/null && _run "GHunt" "ghunt" || _not_installed ;;
            2) command -v h8mail &>/dev/null && _run "H8mail" "h8mail" || _not_installed ;;
            3) command -v holehe &>/dev/null && _run "Holehe" "holehe" || _not_installed ;;
            4) command -v emailfinder &>/dev/null && _run "EmailFinder" "emailfinder" || _not_installed ;;
            5) _run_venv "Eyes" "$T_EMAIL/eyes/Eyes" "python eyes.py" ;;
            6) _run_venv "Carbon14" "$T_EMAIL/Carbon14" "python carbon14.py" ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_web() {
    while true; do
        _header
        _section_header "🌐" "Web Recon & Crawling"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_WEB/Photon")  ${BOLD}%-28s${RESET}  %s\n"       " 1" "Photon"       "Fast OSINT web crawler"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_WEB/EyeWitness")  ${BOLD}%-28s${RESET}  %s\n"   " 2" "EyeWitness"   "Web screenshot & recon"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_WEB/theHarvester")  ${BOLD}%-28s${RESET}  %s\n" " 3" "theHarvester" "Email/hostname/subdomain harvester"
        printf "  ${CYAN}%2s${RESET}  $(_check httrack)  ${BOLD}%-28s${RESET}  %s\n"                   " 4" "HTTrack"      "Website copier/offline browser"
        printf "  ${CYAN}%2s${RESET}  $(_check waybackpy)  ${BOLD}%-28s${RESET}  %s\n"                 " 5" "Waybackpy"    "Wayback Machine API client"
        printf "  ${CYAN}%2s${RESET}  $(_check waybackpack)  ${BOLD}%-28s${RESET}  %s\n"               " 6" "Waybackpack"  "Bulk Wayback Machine downloader"
        printf "  ${CYAN}%2s${RESET}  $(_check archivebox)  ${BOLD}%-28s${RESET}  %s\n"                " 7" "ArchiveBox"   "Self-hosted web archiver"
        printf "  ${CYAN}%2s${RESET}  $(_check ia)  ${BOLD}%-28s${RESET}  %s\n"                        " 8" "Internet Archive CLI" "IA upload/download"
        printf "  ${CYAN}%2s${RESET}  $(_check_file "$HOME/Downloads/ripme.jar")  ${BOLD}%-28s${RESET}  %s\n" " 9" "RipMe" "Bulk media ripper"
        printf "  ${CYAN}%2s${RESET}  $(_check changedetection)  ${BOLD}%-28s${RESET}  %s\n"           "10" "ChangeDetection" "Web page change monitor"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1)  _run_venv "Photon" "$T_WEB/Photon" "python photon.py" ;;
            2)  [ -d "$T_WEB/EyeWitness" ] && _run "EyeWitness" "cd '$T_WEB/EyeWitness/Python' && python EyeWitness.py" || _not_installed ;;
            3)  _run_venv "theHarvester" "$T_WEB/theHarvester" "python theHarvester.py" ;;
            4)  command -v httrack &>/dev/null && _run "HTTrack" "httrack" || _not_installed ;;
            5)  command -v waybackpy &>/dev/null && _run "Waybackpy" "waybackpy" || _not_installed ;;
            6)  command -v waybackpack &>/dev/null && _run "Waybackpack" "waybackpack" || _not_installed ;;
            7)  command -v archivebox &>/dev/null && _run "ArchiveBox" "archivebox" || _not_installed ;;
            8)  command -v ia &>/dev/null && _run "Internet Archive CLI" "ia" || _not_installed ;;
            9)  [ -f "$HOME/Downloads/ripme.jar" ] && _run "RipMe" "java -jar '$HOME/Downloads/ripme.jar'" || _not_installed ;;
            10) command -v changedetection &>/dev/null && _run "ChangeDetection" "changedetection" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_media_dl() {
    while true; do
        _header
        _section_header "📥" "Media Download & Archival"
        printf "  ${CYAN}%2s${RESET}  $(_check yt-dlp)  ${BOLD}%-28s${RESET}  %s\n"      " 1" "yt-dlp"       "Video downloader (YouTube & more)"
        printf "  ${CYAN}%2s${RESET}  $(_check gallery-dl)  ${BOLD}%-28s${RESET}  %s\n"  " 2" "Gallery-DL"   "Bulk image/gallery downloader"
        printf "  ${CYAN}%2s${RESET}  $(_check instaloader)  ${BOLD}%-28s${RESET}  %s\n" " 3" "Instaloader"  "Instagram downloader"
        printf "  ${CYAN}%2s${RESET}  $(_check toutatis)  ${BOLD}%-28s${RESET}  %s\n"    " 4" "Toutatis"     "Instagram account info OSINT"
        printf "  ${CYAN}%2s${RESET}  $(_check streamlink)  ${BOLD}%-28s${RESET}  %s\n"  " 5" "Streamlink"   "Live stream downloader"
        printf "  ${CYAN}%2s${RESET}  $(_check ffmpeg)  ${BOLD}%-28s${RESET}  %s\n"      " 6" "FFmpeg"       "Media conversion & processing"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v yt-dlp &>/dev/null && _run "yt-dlp" "yt-dlp" || _not_installed ;;
            2) command -v gallery-dl &>/dev/null && _run "Gallery-DL" "gallery-dl" || _not_installed ;;
            3) command -v instaloader &>/dev/null && _run "Instaloader" "instaloader" || _not_installed ;;
            4) command -v toutatis &>/dev/null && _run "Toutatis" "toutatis" || _not_installed ;;
            5) command -v streamlink &>/dev/null && _run "Streamlink" "streamlink" || _not_installed ;;
            6) command -v ffmpeg &>/dev/null && _run "FFmpeg" "ffmpeg" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_dns() {
    while true; do
        _header
        _section_header "🔍" "DNS & Subdomain Enumeration"
        printf "  ${CYAN}%2s${RESET}  $(_check subfinder)  ${BOLD}%-28s${RESET}  %s\n"  " 1" "Subfinder"  "Fast passive subdomain discovery"
        printf "  ${CYAN}%2s${RESET}  $(_check_file "$HOME/Downloads/Programs/Amass/amass")  ${BOLD}%-28s${RESET}  %s\n" " 2" "Amass" "In-depth attack surface mapper"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_DNS/Sublist3r")  ${BOLD}%-28s${RESET}  %s\n" " 3" "Sublist3r" "Subdomain enumeration tool"
        printf "  ${CYAN}%2s${RESET}  $(_check dnstwist)  ${BOLD}%-28s${RESET}  %s\n"   " 4" "DNSTwist"   "Domain typosquatting scanner"
        printf "  ${CYAN}%2s${RESET}  $(_check dnsx)  ${BOLD}%-28s${RESET}  %s\n"       " 5" "dnsx"       "Fast DNS toolkit"
        printf "  ${CYAN}%2s${RESET}  $(_check httpx)  ${BOLD}%-28s${RESET}  %s\n"      " 6" "httpx"      "HTTP probing tool"
        printf "  ${CYAN}%2s${RESET}  $(_check whois)  ${BOLD}%-28s${RESET}  %s\n"      " 7" "Whois"      "Domain registration lookup"
        printf "  ${CYAN}%2s${RESET}  $(_check nslookup)  ${BOLD}%-28s${RESET}  %s\n"   " 8" "nslookup"   "DNS lookup utility"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v subfinder &>/dev/null && _run "Subfinder" "subfinder" || _not_installed ;;
            2) [ -f "$HOME/Downloads/Programs/Amass/amass" ] && _run "Amass" "'$HOME/Downloads/Programs/Amass/amass'" || _not_installed ;;
            3) _run_venv "Sublist3r" "$T_DNS/Sublist3r" "python sublist3r.py" ;;
            4) command -v dnstwist &>/dev/null && _run "DNSTwist" "dnstwist" || _not_installed ;;
            5) command -v dnsx &>/dev/null && _run "dnsx" "dnsx" || _not_installed ;;
            6) command -v httpx &>/dev/null && _run "httpx" "httpx" || _not_installed ;;
            7) command -v whois &>/dev/null && _run "Whois" "whois" || _not_installed ;;
            8) command -v nslookup &>/dev/null && _run "nslookup" "nslookup" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_phone() {
    while true; do
        _header
        _section_header "📱" "Phone Number OSINT"
        printf "  ${CYAN}%2s${RESET}  $(_check phoneinfoga)  ${BOLD}%-28s${RESET}  %s\n" " 1" "PhoneInfoga"  "Phone number OSINT scanner"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_PHONE/OSINT-SPY")  ${BOLD}%-28s${RESET}  %s\n" " 2" "OSINT-SPY" "Multi-source phone/email/IP OSINT"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v phoneinfoga &>/dev/null && _run "PhoneInfoga" "phoneinfoga" || _not_installed ;;
            2) _run_venv "OSINT-SPY" "$T_PHONE/OSINT-SPY" "python osintspy.py" ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_metadata() {
    while true; do
        _header
        _section_header "🏷️ " "Metadata Analysis"
        printf "  ${CYAN}%2s${RESET}  $(_check exiftool)  ${BOLD}%-28s${RESET}  %s\n"   " 1" "ExifTool"     "Read/write metadata in any file"
        printf "  ${CYAN}%2s${RESET}  $(_check mat2)  ${BOLD}%-28s${RESET}  %s\n"       " 2" "MAT2"         "Metadata removal tool"
        printf "  ${CYAN}%2s${RESET}  $(_check mediainfo)  ${BOLD}%-28s${RESET}  %s\n"  " 3" "MediaInfo"    "Media file metadata viewer"
        printf "  ${CYAN}%2s${RESET}  $(_check xeuledoc)  ${BOLD}%-28s${RESET}  %s\n"   " 4" "Xeuledoc"     "Google Docs metadata extractor"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_METADATA/metagoofil")  ${BOLD}%-28s${RESET}  %s\n" " 5" "Metagoofil" "Public document metadata extractor"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v exiftool &>/dev/null && _run "ExifTool" "exiftool" || _not_installed ;;
            2) command -v mat2 &>/dev/null && _run "MAT2" "mat2" || _not_installed ;;
            3) command -v mediainfo &>/dev/null && _run "MediaInfo" "mediainfo" || _not_installed ;;
            4) command -v xeuledoc &>/dev/null && _run "Xeuledoc" "xeuledoc" || _not_installed ;;
            5) _run_venv "Metagoofil" "$T_METADATA/metagoofil" "python metagoofil.py" ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_imgfore() {
    while true; do
        _header
        _section_header "🔬" "Image Forensics & Steganography"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_IMGFORE/sherloq")  ${BOLD}%-28s${RESET}  %s\n" " 1" "Sherloq"       "GUI image forensics toolkit"
        printf "  ${CYAN}%2s${RESET}  $(_check stegseek)  ${BOLD}%-28s${RESET}  %s\n"                 " 2" "Stegseek"      "Fast steghide password cracker"
        printf "  ${CYAN}%2s${RESET}  $(_check steghide)  ${BOLD}%-28s${RESET}  %s\n"                 " 3" "Steghide"      "Steganography hide/extract"
        printf "  ${CYAN}%2s${RESET}  $(_check stegoveritas)  ${BOLD}%-28s${RESET}  %s\n"             " 4" "StegOveritas"  "Multi-format stego analysis"
        printf "  ${CYAN}%2s${RESET}  $(_check binwalk)  ${BOLD}%-28s${RESET}  %s\n"                  " 5" "Binwalk"       "Firmware/binary analysis & extraction"
        printf "  ${CYAN}%2s${RESET}  $(_check foremost)  ${BOLD}%-28s${RESET}  %s\n"                 " 6" "Foremost"      "File carving tool"
        printf "  ${CYAN}%2s${RESET}  $(_check exiv2)  ${BOLD}%-28s${RESET}  %s\n"                    " 7" "Exiv2"         "Image metadata read/write"
        printf "  ${CYAN}%2s${RESET}  $(_check convert)  ${BOLD}%-28s${RESET}  %s\n"                  " 8" "ImageMagick"   "Image manipulation suite"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) _run_venv "Sherloq" "$T_IMGFORE/sherloq/gui" "python sherloq.py" ;;
            2) command -v stegseek &>/dev/null && _run "Stegseek" "stegseek" || _not_installed ;;
            3) command -v steghide &>/dev/null && _run "Steghide" "steghide" || _not_installed ;;
            4) command -v stegoveritas &>/dev/null && _run "StegOveritas" "stegoveritas" || _not_installed ;;
            5) command -v binwalk &>/dev/null && _run "Binwalk" "binwalk" || _not_installed ;;
            6) command -v foremost &>/dev/null && _run "Foremost" "foremost" || _not_installed ;;
            7) command -v exiv2 &>/dev/null && _run "Exiv2" "exiv2" || _not_installed ;;
            8) command -v convert &>/dev/null && _run "ImageMagick" "convert" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_docs() {
    while true; do
        _header
        _section_header "📄" "Document & File Analysis"
        printf "  ${CYAN}%2s${RESET}  $(_check olevba)  ${BOLD}%-28s${RESET}  %s\n"    " 1" "OLETools / olevba"  "Office macro/malware analysis"
        printf "  ${CYAN}%2s${RESET}  $(_check ocrmypdf)  ${BOLD}%-28s${RESET}  %s\n"  " 2" "OCRmyPDF"           "Add searchable text to PDFs"
        printf "  ${CYAN}%2s${RESET}  $(_check pdfimages)  ${BOLD}%-28s${RESET}  %s\n" " 3" "pdfimages"          "Extract images from PDFs"
        printf "  ${CYAN}%2s${RESET}  $(_check pdfinfo)  ${BOLD}%-28s${RESET}  %s\n"   " 4" "pdfinfo"            "PDF metadata viewer"
        printf "  ${CYAN}%2s${RESET}  $(_check qpdf)  ${BOLD}%-28s${RESET}  %s\n"      " 5" "qpdf"               "PDF transformation tool"
        printf "  ${CYAN}%2s${RESET}  $(_check strings)  ${BOLD}%-28s${RESET}  %s\n"   " 6" "strings"            "Extract printable strings from files"
        printf "  ${CYAN}%2s${RESET}  $(_check tesseract)  ${BOLD}%-28s${RESET}  %s\n" " 7" "Tesseract OCR"      "OCR engine (text from images)"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v olevba &>/dev/null && _run "OLETools" "olevba" || _not_installed ;;
            2) command -v ocrmypdf &>/dev/null && _run "OCRmyPDF" "ocrmypdf" || _not_installed ;;
            3) command -v pdfimages &>/dev/null && _run "pdfimages" "pdfimages" || _not_installed ;;
            4) command -v pdfinfo &>/dev/null && _run "pdfinfo" "pdfinfo" || _not_installed ;;
            5) command -v qpdf &>/dev/null && _run "qpdf" "qpdf" || _not_installed ;;
            6) command -v strings &>/dev/null && _run "strings" "strings" || _not_installed ;;
            7) command -v tesseract &>/dev/null && _run "Tesseract" "tesseract" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_network() {
    while true; do
        _header
        _section_header "🕸️ " "Network & IP Intelligence"
        printf "  ${CYAN}%2s${RESET}  $(_check nmap)  ${BOLD}%-28s${RESET}  %s\n"                    " 1" "Nmap"       "Network discovery & port scanner"
        printf "  ${CYAN}%2s${RESET}  $(_check masscan)  ${BOLD}%-28s${RESET}  %s\n"                 " 2" "Masscan"    "High-speed port scanner"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_FRAMEWORKS/spiderfoot")  ${BOLD}%-28s${RESET}  %s\n" " 3" "SpiderFoot" "Automated OSINT framework (web UI)"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_FRAMEWORKS/recon-ng")  ${BOLD}%-28s${RESET}  %s\n"   " 4" "Recon-ng"  "Web reconnaissance framework"
        printf "  ${CYAN}%2s${RESET}  $(_check sn0int)  ${BOLD}%-28s${RESET}  %s\n"                  " 5" "sn0int"     "Semi-automatic OSINT framework"
        printf "  ${CYAN}%2s${RESET}  $(_check netdiscover)  ${BOLD}%-28s${RESET}  %s\n"             " 6" "netdiscover" "ARP network scanner"
        printf "  ${CYAN}%2s${RESET}  $(_check traceroute)  ${BOLD}%-28s${RESET}  %s\n"              " 7" "traceroute" "Network path tracer"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v nmap &>/dev/null && _run "Nmap" "nmap" || _not_installed ;;
            2) command -v masscan &>/dev/null && _run "Masscan" "masscan" || _not_installed ;;
            3) _run_venv "SpiderFoot" "$T_FRAMEWORKS/spiderfoot" "python sf.py -l 127.0.0.1:5001" ;;
            4) _run_venv "Recon-ng" "$T_FRAMEWORKS/recon-ng" "python recon-ng" ;;
            5) command -v sn0int &>/dev/null && _run "sn0int" "sn0int" || _not_installed ;;
            6) command -v netdiscover &>/dev/null && _run "netdiscover" "sudo netdiscover" || _not_installed ;;
            7) command -v traceroute &>/dev/null && _run "traceroute" "traceroute" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_crypto() {
    while true; do
        _header
        _section_header "🔐" "Crypto & Hash Tools"
        printf "  ${CYAN}%2s${RESET}  $(_check search-that-hash)  ${BOLD}%-28s${RESET}  %s\n" " 1" "Search-That-Hash"  "Identify & crack hashes fast"
        printf "  ${CYAN}%2s${RESET}  $(_check nth)  ${BOLD}%-28s${RESET}  %s\n"              " 2" "Name-That-Hash"    "Hash type classifier"
        printf "  ${CYAN}%2s${RESET}  $(_check keepassxc)  ${BOLD}%-28s${RESET}  %s\n"        " 3" "KeePassXC"         "Password manager (GUI)"
        printf "  ${CYAN}%2s${RESET}  $(_check age)  ${BOLD}%-28s${RESET}  %s\n"              " 4" "age"               "Modern file encryption"
        printf "  ${CYAN}%2s${RESET}  $(_check gocryptfs)  ${BOLD}%-28s${RESET}  %s\n"        " 5" "gocryptfs"         "Encrypted filesystem"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v search-that-hash &>/dev/null && _run "Search-That-Hash" "search-that-hash" || _not_installed ;;
            2) command -v nth &>/dev/null && _run "Name-That-Hash" "nth" || _not_installed ;;
            3) command -v keepassxc &>/dev/null && _run "KeePassXC" "keepassxc" || _not_installed ;;
            4) command -v age &>/dev/null && _run "age" "age" || _not_installed ;;
            5) command -v gocryptfs &>/dev/null && _run "gocryptfs" "gocryptfs" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_forensics() {
    while true; do
        _header
        _section_header "🧪" "Digital Forensics & Memory Analysis"
        printf "  ${CYAN}%2s${RESET}  $(_check vol)  ${BOLD}%-28s${RESET}  %s\n"        " 1" "Volatility 3"  "Memory forensics framework"
        printf "  ${CYAN}%2s${RESET}  $(_check wireshark)  ${BOLD}%-28s${RESET}  %s\n"  " 2" "Wireshark"     "Network packet analyser (GUI)"
        printf "  ${CYAN}%2s${RESET}  $(_check tshark)  ${BOLD}%-28s${RESET}  %s\n"     " 3" "tshark"        "Terminal packet analyser"
        printf "  ${CYAN}%2s${RESET}  $(_check yara)  ${BOLD}%-28s${RESET}  %s\n"       " 4" "YARA"          "Malware identification tool"
        printf "  ${CYAN}%2s${RESET}  $(_check autopsy)  ${BOLD}%-28s${RESET}  %s\n"    " 5" "Autopsy"       "Digital forensics platform"
        printf "  ${CYAN}%2s${RESET}  $(_check mmls)  ${BOLD}%-28s${RESET}  %s\n"       " 6" "SleuthKit"     "File system analysis tools"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v vol &>/dev/null && _run "Volatility 3" "vol" || _not_installed ;;
            2) command -v wireshark &>/dev/null && _run "Wireshark" "wireshark" || _not_installed ;;
            3) command -v tshark &>/dev/null && _run "tshark" "tshark" || _not_installed ;;
            4) command -v yara &>/dev/null && _run "YARA" "yara" || _not_installed ;;
            5) command -v autopsy &>/dev/null && _run "Autopsy" "autopsy" || _not_installed ;;
            6) command -v mmls &>/dev/null && _run "SleuthKit" "mmls" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_geo() {
    while true; do
        _header
        _section_header "🗺️ " "Geolocation & Mapping"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_GEO/geospy")  ${BOLD}%-28s${RESET}  %s\n" " 1" "GeoSpy"          "AI-powered image geolocation"
        printf "  ${CYAN}%2s${RESET}  $(_check google-earth-pro)  ${BOLD}%-28s${RESET}  %s\n"    " 2" "Google Earth Pro" "Satellite imagery & mapping"
        printf "  ${CYAN}%2s${RESET}  $(_check qgis)  ${BOLD}%-28s${RESET}  %s\n"                " 3" "QGIS"             "Open-source GIS platform"
        printf "  ${CYAN}%2s${RESET}  $(_check gdal-config)  ${BOLD}%-28s${RESET}  %s\n"         " 4" "GDAL Tools"       "Geospatial data processing"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) _run_venv "GeoSpy" "$T_GEO/geospy" "python geospy.py" ;;
            2) command -v google-earth-pro &>/dev/null && _run "Google Earth Pro" "google-earth-pro" || _not_installed ;;
            3) command -v qgis &>/dev/null && _run "QGIS" "qgis" || _not_installed ;;
            4) command -v gdal-config &>/dev/null && _run "GDAL" "gdal-config --version && bash" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_darkweb() {
    while true; do
        _header
        _section_header "🧅" "Dark Web & Anonymity"
        printf "  ${CYAN}%2s${RESET}  $(_check torbrowser-launcher)  ${BOLD}%-28s${RESET}  %s\n" " 1" "Tor Browser"    "Anonymous browser (.onion access)"
        printf "  ${CYAN}%2s${RESET}  $(_check tor)  ${BOLD}%-28s${RESET}  %s\n"                 " 2" "Tor Daemon"     "Start/stop the Tor service"
        printf "  ${CYAN}%2s${RESET}  $(_check torsocks)  ${BOLD}%-28s${RESET}  %s\n"            " 3" "torsocks"       "Route any app through Tor"
        printf "  ${CYAN}%2s${RESET}  $(_check proxychains4)  ${BOLD}%-28s${RESET}  %s\n"        " 4" "proxychains4"   "Proxy any TCP connection"
        printf "  ${CYAN}%2s${RESET}  $(_check_dir "$T_DARKWEB/kalitorify")  ${BOLD}%-28s${RESET}  %s\n" " 5" "Kalitorify" "Route all traffic through Tor"
        printf "  ${CYAN}%2s${RESET}  $(_check onionshare)  ${BOLD}%-28s${RESET}  %s\n"          " 6" "OnionShare"     "Securely share files over Tor"
        printf "  ${CYAN}%2s${RESET}  $(_check brave)  ${BOLD}%-28s${RESET}  %s\n"               " 7" "Brave (Tor tab)" "Open private Tor window in Brave"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) _run "Tor Browser" "flatpak run org.torproject.torbrowser-launcher" ;;
            2) _run "Tor Daemon" "sudo systemctl status tor; echo; echo 'start: sudo systemctl start tor | stop: sudo systemctl stop tor'; bash" ;;
            3) command -v torsocks &>/dev/null && _run "torsocks" "torsocks bash" || _not_installed ;;
            4) command -v proxychains4 &>/dev/null && _run "proxychains4" "proxychains4 bash" || _not_installed ;;
            5) [ -d "$T_DARKWEB/kalitorify" ] && _run "Kalitorify" "cd '$T_DARKWEB/kalitorify' && sudo bash kalitorify.sh" || _not_installed ;;
            6) _run "OnionShare" "flatpak run org.onionshare.OnionShare" ;;
            7) command -v brave &>/dev/null && _run "Brave" "brave --tor" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_opsec() {
    while true; do
        _header
        _section_header "🛡️ " "OPSEC & Privacy Hardening"
        printf "  ${CYAN}%2s${RESET}  $(_check signal-desktop)  ${BOLD}%-28s${RESET}  %s\n"   " 1" "Signal"      "Encrypted messaging"
        printf "  ${CYAN}%2s${RESET}  $(_check veracrypt)  ${BOLD}%-28s${RESET}  %s\n"        " 2" "VeraCrypt"   "Disk/volume encryption"
        printf "  ${CYAN}%2s${RESET}  $(_check firejail)  ${BOLD}%-28s${RESET}  %s\n"         " 3" "Firejail"    "Sandbox any application"
        printf "  ${CYAN}%2s${RESET}  $(_check firetools)  ${BOLD}%-28s${RESET}  %s\n"        " 4" "Firetools"   "Firejail GUI"
        printf "  ${CYAN}%2s${RESET}  $(_check ufw)  ${BOLD}%-28s${RESET}  %s\n"              " 5" "UFW"         "Uncomplicated firewall"
        printf "  ${CYAN}%2s${RESET}  $(_check lynis)  ${BOLD}%-28s${RESET}  %s\n"            " 6" "Lynis"       "Security auditing tool"
        printf "  ${CYAN}%2s${RESET}  $(_check rkhunter)  ${BOLD}%-28s${RESET}  %s\n"         " 7" "rkhunter"    "Rootkit detector"
        printf "  ${CYAN}%2s${RESET}  $(_check chkrootkit)  ${BOLD}%-28s${RESET}  %s\n"       " 8" "chkrootkit"  "Rootkit scanner"
        printf "  ${CYAN}%2s${RESET}  $(_check clamav)  ${BOLD}%-28s${RESET}  %s\n"           " 9" "ClamAV"      "Antivirus scanner"
        printf "  ${CYAN}%2s${RESET}  $(_check macchanger)  ${BOLD}%-28s${RESET}  %s\n"       "10" "macchanger"  "MAC address spoofer"
        printf "  ${CYAN}%2s${RESET}  $(_check aircrack-ng)  ${BOLD}%-28s${RESET}  %s\n"      "11" "aircrack-ng" "Wi-Fi security auditing"
        printf "  ${CYAN}%2s${RESET}  $(_check cryptomator)  ${BOLD}%-28s${RESET}  %s\n"      "12" "Cryptomator" "Cloud file encryption (GUI)"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1)  command -v signal-desktop &>/dev/null && _run "Signal" "signal-desktop" || _not_installed ;;
            2)  command -v veracrypt &>/dev/null && _run "VeraCrypt" "veracrypt" || _not_installed ;;
            3)  command -v firejail &>/dev/null && _run "Firejail" "firejail bash" || _not_installed ;;
            4)  command -v firetools &>/dev/null && _run "Firetools" "firetools" || _not_installed ;;
            5)  command -v ufw &>/dev/null && _run "UFW" "sudo ufw status verbose" || _not_installed ;;
            6)  command -v lynis &>/dev/null && _run "Lynis" "sudo lynis audit system" || _not_installed ;;
            7)  command -v rkhunter &>/dev/null && _run "rkhunter" "sudo rkhunter --check --nocolors" || _not_installed ;;
            8)  command -v chkrootkit &>/dev/null && _run "chkrootkit" "sudo chkrootkit" || _not_installed ;;
            9)  command -v clamav &>/dev/null && _run "ClamAV" "clamscan" || _not_installed ;;
            10) command -v macchanger &>/dev/null && _run "macchanger" "sudo macchanger" || _not_installed ;;
            11) command -v aircrack-ng &>/dev/null && _run "aircrack-ng" "aircrack-ng" || _not_installed ;;
            12) _run "Cryptomator" "flatpak run org.cryptomator.Cryptomator" ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_media_rec() {
    while true; do
        _header
        _section_header "🎬" "Media & Screen Recording"
        printf "  ${CYAN}%2s${RESET}  $(_check vlc)  ${BOLD}%-28s${RESET}  %s\n"         " 1" "VLC"         "Media player & stream recorder"
        printf "  ${CYAN}%2s${RESET}  $(_check kazam)  ${BOLD}%-28s${RESET}  %s\n"       " 2" "Kazam"       "Screen recorder & screenshotter"
        printf "  ${CYAN}%2s${RESET}  $(_check flameshot)  ${BOLD}%-28s${RESET}  %s\n"   " 3" "Flameshot"   "Annotated screenshot tool"
        printf "  ${CYAN}%2s${RESET}  $(_check peek)  ${BOLD}%-28s${RESET}  %s\n"        " 4" "Peek"        "Animated GIF screen recorder"
        printf "  ${CYAN}%2s${RESET}  $(_check obs-studio)  ${BOLD}%-28s${RESET}  %s\n"  " 5" "OBS Studio"  "Professional stream/record suite"
        printf "  ${CYAN}%2s${RESET}  $(_check ffmpeg)  ${BOLD}%-28s${RESET}  %s\n"      " 6" "FFmpeg"      "Media conversion (CLI)"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v vlc &>/dev/null && _run "VLC" "vlc" || _not_installed ;;
            2) command -v kazam &>/dev/null && _run "Kazam" "kazam" || _not_installed ;;
            3) command -v flameshot &>/dev/null && _run "Flameshot" "flameshot gui" || _not_installed ;;
            4) command -v peek &>/dev/null && _run "Peek" "peek" || _not_installed ;;
            5) _run "OBS Studio" "flatpak run com.obsproject.Studio" ;;
            6) command -v ffmpeg &>/dev/null && _run "FFmpeg" "ffmpeg -version && bash" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_data() {
    while true; do
        _header
        _section_header "📊" "Data Analysis & Link Tools"
        printf "  ${CYAN}%2s${RESET}  $(_check_file "$(find "$HOME/Downloads/Programs/CyberChef" -name 'CyberChef_*.html' 2>/dev/null | head -1)")  ${BOLD}%-28s${RESET}  %s\n" " 1" "CyberChef"      "Local data transformation tool"
        printf "  ${CYAN}%2s${RESET}  $(_check sqlitebrowser)  ${BOLD}%-28s${RESET}  %s\n"  " 2" "SQLite Browser"  "Visual SQLite database editor"
        printf "  ${CYAN}%2s${RESET}  $(_check openrefine)  ${BOLD}%-28s${RESET}  %s\n"     " 3" "OpenRefine"      "Messy data cleaning & transformation"
        printf "  ${CYAN}%2s${RESET}  $(_check csvkit)  ${BOLD}%-28s${RESET}  %s\n"         " 4" "csvkit"          "CSV analysis & processing toolkit"
        printf "  ${CYAN}%2s${RESET}  $(_check yq)  ${BOLD}%-28s${RESET}  %s\n"             " 5" "yq"              "YAML/JSON/XML processor"
        printf "  ${CYAN}%2s${RESET}  $(_check jq)  ${BOLD}%-28s${RESET}  %s\n"             " 6" "jq"              "JSON processor"
        printf "  ${CYAN}%2s${RESET}  $(_check gephi)  ${BOLD}%-28s${RESET}  %s\n"          " 7" "Gephi"           "Network graph visualisation"
        printf "  ${CYAN}%2s${RESET}  $(_check dot)  ${BOLD}%-28s${RESET}  %s\n"            " 8" "Graphviz"        "Graph/diagram rendering"
        printf "  ${CYAN}%2s${RESET}  $(_check miller)  ${BOLD}%-28s${RESET}  %s\n"         " 9" "Miller"          "Data processing like awk/sed for CSV"
        echo ""
        printf "  ${BOLD}${YELLOW}  ℹ  Maltego CE: download manually → https://www.maltego.com/downloads/${RESET}\n"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1)
                local cc_html
                cc_html=$(find "$HOME/Downloads/Programs/CyberChef" -name "CyberChef_*.html" 2>/dev/null | head -1)
                if [ -n "$cc_html" ]; then
                    _run "CyberChef" "xdg-open '$cc_html'"
                else
                    _not_installed
                fi
                ;;
            2) command -v sqlitebrowser &>/dev/null && _run "SQLite Browser" "sqlitebrowser" || _not_installed ;;
            3) command -v openrefine &>/dev/null && _run "OpenRefine" "openrefine" || _not_installed ;;
            4) command -v csvkit &>/dev/null && _run "csvkit" "bash" || _not_installed ;;
            5) command -v yq &>/dev/null && _run "yq" "yq" || _not_installed ;;
            6) command -v jq &>/dev/null && _run "jq" "jq" || _not_installed ;;
            7) _run "Gephi" "flatpak run org.gephi.Gephi" ;;
            8) command -v dot &>/dev/null && _run "Graphviz" "dot -V && bash" || _not_installed ;;
            9) command -v miller &>/dev/null && _run "Miller" "mlr" || _not_installed ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_browsers() {
    while true; do
        _header
        _section_header "🌍" "Browsers"
        printf "  ${CYAN}%2s${RESET}  $(_check firefox-esr)  ${BOLD}%-28s${RESET}  %s\n"           " 1" "Firefox ESR"    "Primary OSINT browser (configured)"
        printf "  ${CYAN}%2s${RESET}  $(_check brave)  ${BOLD}%-28s${RESET}  %s\n"                 " 2" "Brave"          "Chromium-based privacy browser"
        printf "  ${CYAN}%2s${RESET}  $(_check torbrowser-launcher)  ${BOLD}%-28s${RESET}  %s\n"   " 3" "Tor Browser"    "Anonymous browsing / .onion access"
        echo ""
        printf "  ${DIM}%2s  %-28s${RESET}\n" " b" "Back to main menu"
        _prompt
        case "$CHOICE" in
            1) command -v firefox-esr &>/dev/null && _run "Firefox ESR" "firefox-esr" || _not_installed ;;
            2) command -v brave &>/dev/null && _run "Brave" "brave" || _not_installed ;;
            3) _run "Tor Browser" "flatpak run org.torproject.torbrowser-launcher" ;;
            b|B) return ;;
            *) _invalid ;;
        esac
    done
}

menu_main