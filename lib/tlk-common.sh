#!/usr/bin/env bash
# shellcheck disable=SC2034
# =============================================================================
#  TraceLaunchKit — shared library (paths, tool catalog, launcher generation)
#  Copyright (c) 2026 Pyreth Dynamics — MIT License (see LICENSE.md)
#
#  Sourced by setup.sh and navigation.sh. It is the single source of truth
#  for where tools live, how each tool is detected, and how it is launched.
# =============================================================================

TLK_VERSION="12.0.0"
TLK_REPO_URL="https://github.com/PyrethDynamics/TraceLaunchKit"

# --- Directory layout --------------------------------------------------------
TOOLS_DIR="${TLK_TOOLS_DIR:-$HOME/Tools}"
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
T_BROWSERS="$TOOLS_DIR/17-Browsers"

TLK_CATEGORY_DIRS=(
    "$T_SOCIAL" "$T_EMAIL" "$T_WEB" "$T_DNS" "$T_PHONE" "$T_METADATA"
    "$T_IMGFORE" "$T_DOCS" "$T_FRAMEWORKS" "$T_FORENSICS" "$T_GEO"
    "$T_DARKWEB" "$T_CRYPTO" "$T_DATA" "$T_OPSEC" "$T_MEDIA" "$T_BROWSERS"
)

PROGRAMS_DIR="$HOME/Downloads/Programs"
TLK_HOME="$HOME/.local/share/tracelaunchkit"
TLK_APPS_DIR="$HOME/.local/share/applications"
TLK_BIN="$HOME/.local/bin/tlk"

# pipx / uv tools live here
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) PATH="$HOME/.local/bin:$PATH" ;; esac
export PATH

# --- Categories --------------------------------------------------------------
# key|Title|icon|tool directory|GNOME app-folder id
TLK_CATEGORIES=(
    "social|Username & Social Media OSINT|👤|$T_SOCIAL|OSINT-Social"
    "email|Email & Breach Intelligence|📧|$T_EMAIL|OSINT-Email"
    "web|Web Recon & Crawling|🌐|$T_WEB|OSINT-Web"
    "media_dl|Media Download & Archival|📥|$T_WEB|OSINT-Archival"
    "dns|DNS & Subdomain Enumeration|🔍|$T_DNS|OSINT-DNS"
    "phone|Phone Number OSINT|📱|$T_PHONE|OSINT-Phone"
    "metadata|Metadata Analysis|🏷️|$T_METADATA|OSINT-Metadata"
    "imgfore|Image Forensics & Steganography|🔬|$T_IMGFORE|OSINT-ImageForensics"
    "docs|Document & File Analysis|📄|$T_DOCS|OSINT-Documents"
    "network|Network & IP Intelligence|🕸️|$T_FRAMEWORKS|OSINT-Frameworks"
    "crypto|Crypto & Hash Tools|🔐|$T_CRYPTO|OSINT-CryptoHash"
    "forensics|Digital Forensics|🧪|$T_FORENSICS|OSINT-Forensics"
    "geo|Geolocation & Mapping|🗺️|$T_GEO|OSINT-Geo"
    "darkweb|Dark Web & Anonymity|🧅|$T_DARKWEB|OSINT-DarkWeb"
    "opsec|OPSEC & Privacy Hardening|🛡️|$T_OPSEC|OPSEC-Privacy"
    "media_rec|Media & Screen Recording|🎬|$T_MEDIA|Media-Video"
    "data|Data Analysis & Link Tools|📊|$T_DATA|OSINT-DataAnalysis"
    "browsers|Browsers|🌍|$T_BROWSERS|OSINT-Browsers"
)

# --- Tool catalog ------------------------------------------------------------
# Each entry (one per line, '|' separated):
#   category|id|Label|Description|check|command|mode|desktop|system-desktop-ids
#
#   check   cmd:<bin> | dir:<path> | file:<path> | glob:<pattern> | flatpak:<app-id>
#   mode    cli    run the command in a terminal, then drop into a shell
#           venv   activate <dir>/.venv, run the command there, then a shell
#                  (check must be dir:<tool-dir>/.venv)
#           wait   run in the foreground and wait for Enter (services, audits)
#           gui    start detached and return to the menu immediately
#   desktop y = TraceLaunchKit writes a tlk-<id>.desktop launcher for it
#   system-desktop-ids  comma-separated .desktop ids that the package itself
#                       installs (used for the GNOME app folders / dock)
TLK_CATALOG=(
# ---- Username & social media ------------------------------------------------
"social|sherlock|Sherlock|Username hunt across 400+ sites|cmd:sherlock|sherlock --help|cli|y|"
"social|socialscan|SocialScan|Email/username availability checker|cmd:socialscan|socialscan --help|cli|y|"
"social|maigret|Maigret|Deep username OSINT (3000+ sites)|cmd:maigret|maigret --help|cli|y|"
"social|blackbird|Blackbird|Username & email search across platforms|dir:$T_SOCIAL/blackbird/.venv|python blackbird.py --help|venv|y|"
"social|whatsmyname|WhatsMyName|Username enumeration (WhatsMyName dataset)|cmd:whatsmyname|whatsmyname --help|cli|y|"
"social|osintgram|Osintgram|Instagram OSINT web app on http://127.0.0.1:8000|dir:$T_SOCIAL/Osintgram/.venv|python -m uvicorn src.web.app:app --host 127.0.0.1 --port 8000|venv|y|"
"social|linkedin2username|LinkedIn2Username|LinkedIn username list generator|dir:$T_SOCIAL/linkedin2username/.venv|python linkedin2username.py --help|venv|y|"
"social|telepathy|Telepathy|Telegram chat archiving & OSINT|cmd:telepathy|telepathy --help|cli|y|"
"social|bdfr|BDFR|Bulk Reddit downloader|cmd:bdfr|bdfr --help|cli|y|"
"social|crosslinked|CrossLinked|LinkedIn name/email enumeration|cmd:crosslinked|crosslinked --help|cli|y|"
"social|mrholmes|Mr.Holmes|Username/phone/domain OSINT|dir:$T_SOCIAL/Mr.Holmes/.venv|python MrHolmes.py|venv|y|"
# ---- Email & breach ---------------------------------------------------------
"email|ghunt|GHunt|Google account OSINT|cmd:ghunt|ghunt --help|cli|y|"
"email|h8mail|H8mail|Email breach hunting|cmd:h8mail|h8mail --help|cli|y|"
"email|holehe|Holehe|Email-to-registered-account finder|cmd:holehe|holehe --help|cli|y|"
"email|emailfinder|EmailFinder|Corporate email harvester (search engines)|cmd:emailfinder|emailfinder --help|cli|y|"
"email|eyes|Eyes|Email to account/profile lookup|dir:$T_EMAIL/eyes/Eyes/.venv|python eyes.py -h|venv|y|"
# ---- Web recon ---------------------------------------------------------------
"web|photon|Photon|Fast OSINT web crawler|dir:$T_WEB/Photon/.venv|python photon.py --help|venv|y|"
"web|eyewitness|EyeWitness|Website screenshots & report|cmd:eyewitness|eyewitness --help|cli|y|"
"web|theharvester|theHarvester|Emails/hosts/subdomains from public sources|cmd:theHarvester|theHarvester -h|cli|y|"
"web|carbon14|Carbon14|Date a web page from its images|cmd:carbon14|carbon14 --help|cli|y|"
"web|httrack|HTTrack|Website copier / offline mirror|cmd:httrack|httrack --help|cli|y|webhttrack.desktop"
"web|changedetection|ChangeDetection.io|Web page change monitor (http://127.0.0.1:5000)|cmd:changedetection.io|changedetection.io -d \"\$HOME/.changedetection\" -p 5000|wait|y|"
"web|archivebox|ArchiveBox|Self-hosted web archiver|cmd:archivebox|archivebox help|cli|y|"
# ---- Media download & archival ---------------------------------------------
"media_dl|yt-dlp|yt-dlp|Video downloader (YouTube & 1800+ sites)|cmd:yt-dlp|yt-dlp --help|cli|y|"
"media_dl|gallery-dl|Gallery-DL|Bulk image/gallery downloader|cmd:gallery-dl|gallery-dl --help|cli|y|"
"media_dl|instaloader|Instaloader|Instagram downloader|cmd:instaloader|instaloader --help|cli|y|"
"media_dl|toutatis|Toutatis|Instagram account information|cmd:toutatis|toutatis --help|cli|y|"
"media_dl|streamlink|Streamlink|Live stream extractor/recorder|cmd:streamlink|streamlink --help|cli|y|"
"media_dl|waybackpy|Waybackpy|Wayback Machine API client|cmd:waybackpy|waybackpy --help|cli|y|"
"media_dl|waybackpack|Waybackpack|Download a site's full Wayback history|cmd:waybackpack|waybackpack --help|cli|y|"
"media_dl|ia|Internet Archive CLI|Search/upload/download archive.org items|cmd:ia|ia --help|cli|y|"
"media_dl|ripme|RipMe|Bulk album/media ripper (GUI)|file:$PROGRAMS_DIR/ripme/ripme.jar|java -jar '$PROGRAMS_DIR/ripme/ripme.jar'|gui|y|"
"media_dl|ffmpeg|FFmpeg|Media conversion & processing|cmd:ffmpeg|ffmpeg -hide_banner -version|cli|n|"
# ---- DNS & subdomains --------------------------------------------------------
"dns|subfinder|Subfinder|Fast passive subdomain discovery|cmd:subfinder|subfinder -h|cli|y|"
"dns|amass|Amass|Attack-surface & subdomain mapping|cmd:amass|amass -h|cli|y|"
"dns|sublist3r|Sublist3r|Subdomain enumeration|cmd:sublist3r|sublist3r -h|cli|y|"
"dns|dnstwist|DNSTwist|Domain typosquatting / phishing finder|cmd:dnstwist|dnstwist --help|cli|y|"
"dns|dnsx|dnsx|Fast multi-purpose DNS toolkit|cmd:dnsx|dnsx -h|cli|y|"
"dns|httpx|httpx|HTTP probing toolkit|file:/usr/local/bin/httpx|/usr/local/bin/httpx -h|cli|y|"
"dns|whois|Whois|Domain registration lookup|cmd:whois|whois --help|cli|n|"
"dns|dig|dig|DNS lookup utility|cmd:dig|dig -h|cli|n|"
# ---- Phone ------------------------------------------------------------------
"phone|phoneinfoga|PhoneInfoga|Phone number OSINT (CLI + web UI)|cmd:phoneinfoga|phoneinfoga --help|cli|y|"
# ---- Metadata ----------------------------------------------------------------
"metadata|exiftool|ExifTool|Read/write metadata in almost any file|cmd:exiftool|exiftool -ver|cli|y|"
"metadata|mat2|MAT2|Metadata removal tool|cmd:mat2|mat2 --help|cli|y|"
"metadata|mediainfo|MediaInfo|Media file metadata viewer|cmd:mediainfo|mediainfo --help|cli|n|mediainfo-gui.desktop"
"metadata|xeuledoc|Xeuledoc|Google Docs/Drive document metadata|cmd:xeuledoc|xeuledoc --help|cli|y|"
"metadata|metagoofil|Metagoofil|Public document finder & downloader|dir:$T_METADATA/metagoofil/.venv|python metagoofil.py -h|venv|y|"
# ---- Image forensics -----------------------------------------------------------
"imgfore|sherloq|Sherloq|Digital image forensics toolset (GUI)|dir:$T_IMGFORE/sherloq/.venv|python sherloq.py|venv|y|"
"imgfore|stegseek|Stegseek|Fast steghide cracker|cmd:stegseek|stegseek --help|cli|y|"
"imgfore|steghide|Steghide|Steganography hide/extract|cmd:steghide|steghide --help|cli|y|"
"imgfore|stegoveritas|StegoVeritas|Multi-technique stego analysis|cmd:stegoveritas|stegoveritas -h|cli|y|"
"imgfore|binwalk|Binwalk|Embedded file analysis & extraction|cmd:binwalk|binwalk --help|cli|y|"
"imgfore|foremost|Foremost|File carving|cmd:foremost|foremost -h|cli|y|"
"imgfore|exiv2|Exiv2|Image metadata read/write|cmd:exiv2|exiv2 --help|cli|n|"
"imgfore|imagemagick|ImageMagick|Image manipulation suite|cmd:magick|magick -version|cli|n|display-im7.q16.desktop"
# ---- Documents ---------------------------------------------------------------
"docs|oletools|OLETools (olevba)|Office macro/malware analysis|cmd:olevba|olevba --help|cli|y|"
"docs|ocrmypdf|OCRmyPDF|Add a searchable text layer to PDFs|cmd:ocrmypdf|ocrmypdf --help|cli|y|"
"docs|pdfimages|pdfimages|Extract images from PDFs|cmd:pdfimages|pdfimages -h|cli|y|"
"docs|pdfinfo|pdfinfo|PDF metadata viewer|cmd:pdfinfo|pdfinfo -h|cli|n|"
"docs|qpdf|qpdf|PDF transformation & inspection|cmd:qpdf|qpdf --help|cli|n|"
"docs|strings|strings|Printable strings from binaries|cmd:strings|strings --help|cli|n|"
"docs|tesseract|Tesseract OCR|Text from images|cmd:tesseract|tesseract --help|cli|n|"
# ---- Network & frameworks -----------------------------------------------------
"network|nmap|Nmap|Network discovery & port scanner|cmd:nmap|nmap --help|cli|y|"
"network|masscan|Masscan|High-speed port scanner|cmd:masscan|masscan --help|cli|n|"
"network|spiderfoot|SpiderFoot|Automated OSINT framework (http://127.0.0.1:5001)|dir:$T_FRAMEWORKS/spiderfoot/.venv|python sf.py -l 127.0.0.1:5001|venv|y|"
"network|recon-ng|Recon-ng|Web reconnaissance framework|cmd:recon-ng|recon-ng|wait|y|"
"network|sn0int|sn0int|Semi-automatic OSINT framework|cmd:sn0int|sn0int --help|cli|y|"
"network|netdiscover|netdiscover|ARP network scanner|cmd:netdiscover|sudo netdiscover -h|cli|n|"
"network|traceroute|traceroute|Network path tracer|cmd:traceroute|traceroute --help|cli|n|"
# ---- Crypto & hashing ---------------------------------------------------------
"crypto|search-that-hash|Search-That-Hash|Identify & look up hashes|cmd:sth|sth --help|cli|y|"
"crypto|name-that-hash|Name-That-Hash|Hash type identifier|cmd:nth|nth --help|cli|y|"
"crypto|hashcat|hashcat|GPU/CPU password recovery|cmd:hashcat|hashcat --help|cli|y|"
"crypto|john|John the Ripper|Password auditing|cmd:john|john|cli|y|"
"crypto|keepassxc|KeePassXC|Password manager (GUI)|cmd:keepassxc|keepassxc|gui|n|org.keepassxc.KeePassXC.desktop"
"crypto|age|age|Modern file encryption|cmd:age|age --help|cli|n|"
"crypto|gocryptfs|gocryptfs|Encrypted overlay filesystem|cmd:gocryptfs|gocryptfs -help|cli|n|"
# ---- Digital forensics ----------------------------------------------------------
"forensics|volatility3|Volatility 3|Memory forensics framework|cmd:vol|vol -h|cli|y|"
"forensics|wireshark|Wireshark|Network packet analyser (GUI)|cmd:wireshark|wireshark|gui|n|org.wireshark.Wireshark.desktop,wireshark.desktop"
"forensics|tshark|tshark|Terminal packet analyser|cmd:tshark|tshark --help|cli|n|"
"forensics|yara|YARA|Pattern matching for malware research|cmd:yara|yara --help|cli|y|"
"forensics|autopsy|Autopsy 2|Forensic browser for Sleuth Kit (http://localhost:9999/autopsy)|cmd:autopsy|autopsy|wait|y|"
"forensics|sleuthkit|SleuthKit|File system analysis tools (mmls, fls, icat…)|cmd:mmls|mmls -V|cli|n|"
# ---- Geolocation ----------------------------------------------------------------
"geo|geointel|GeoIntel (GeoSpy)|AI image geolocation (Gemini API key needed)|cmd:geointel|geointel --help|cli|y|"
"geo|google-earth|Google Earth Pro|Satellite imagery & mapping|cmd:google-earth-pro|google-earth-pro|gui|n|google-earth-pro.desktop"
"geo|qgis|QGIS|Open-source GIS platform|cmd:qgis|qgis|gui|n|org.qgis.qgis.desktop,qgis.desktop"
"geo|gdal|GDAL Tools|Geospatial data processing (gdalinfo…)|cmd:gdalinfo|gdalinfo --version|cli|n|"
# ---- Dark web & anonymity ---------------------------------------------------------
"darkweb|torbrowser|Tor Browser|Anonymous browser (.onion access)|flatpak:org.torproject.torbrowser-launcher|flatpak run org.torproject.torbrowser-launcher|gui|n|org.torproject.torbrowser-launcher.desktop"
"darkweb|tor|Tor Daemon|Status of the Tor service (SOCKS 127.0.0.1:9050)|cmd:tor|systemctl status tor --no-pager; echo; echo 'start: sudo systemctl start tor  /  stop: sudo systemctl stop tor'|wait|n|"
"darkweb|torsocks|torsocks|Route a command through Tor|cmd:torsocks|torsocks --help|cli|y|"
"darkweb|proxychains4|proxychains4|Proxy any TCP connection|cmd:proxychains4|proxychains4 --help|cli|n|"
"darkweb|kalitorify|Kalitorify|Transparent proxy through Tor (legacy, iptables)|file:$T_DARKWEB/kalitorify/kalitorify.sh|sudo bash '$T_DARKWEB/kalitorify/kalitorify.sh' --help|cli|y|"
"darkweb|onionshare|OnionShare|Share files securely over Tor|flatpak:org.onionshare.OnionShare|flatpak run org.onionshare.OnionShare|gui|n|org.onionshare.OnionShare.desktop"
"darkweb|brave-tor|Brave (Tor window)|Private window with Tor in Brave|cmd:brave-browser|brave-browser --tor|gui|n|"
# ---- OPSEC & privacy --------------------------------------------------------------
"opsec|signal|Signal|Encrypted messaging|cmd:signal-desktop|signal-desktop|gui|n|signal-desktop.desktop"
"opsec|element|Element|Matrix encrypted chat|flatpak:im.riot.Riot|flatpak run im.riot.Riot|gui|n|im.riot.Riot.desktop"
"opsec|veracrypt|VeraCrypt|Disk/volume encryption|cmd:veracrypt|veracrypt|gui|n|veracrypt.desktop"
"opsec|cryptomator|Cryptomator|Cloud file encryption|flatpak:org.cryptomator.Cryptomator|flatpak run org.cryptomator.Cryptomator|gui|n|org.cryptomator.Cryptomator.desktop"
"opsec|firejail|Firejail|Sandbox any application|cmd:firejail|firejail --help|cli|n|"
"opsec|firetools|Firetools|Firejail GUI|cmd:firetools|firetools|gui|n|firetools.desktop"
"opsec|ufw|UFW|Firewall status|cmd:ufw|sudo ufw status verbose|wait|n|"
"opsec|lynis|Lynis|Security audit of this system|cmd:lynis|sudo lynis audit system|wait|y|"
"opsec|rkhunter|rkhunter|Rootkit hunter|cmd:rkhunter|sudo rkhunter --check --sk --nocolors|wait|n|"
"opsec|chkrootkit|chkrootkit|Rootkit scanner|cmd:chkrootkit|sudo chkrootkit|wait|n|"
"opsec|clamav|ClamAV|Antivirus scanner (clamscan)|cmd:clamscan|clamscan --help|cli|n|clamtk.desktop"
"opsec|macchanger|macchanger|MAC address spoofer|cmd:macchanger|macchanger --help|cli|n|"
"opsec|aircrack-ng|aircrack-ng|Wi-Fi security auditing|cmd:aircrack-ng|aircrack-ng --help|cli|n|"
# ---- Media & screen recording -----------------------------------------------------
"media_rec|vlc|VLC|Media player & stream recorder|cmd:vlc|vlc|gui|n|vlc.desktop"
"media_rec|kazam|Kazam|Screen recorder|cmd:kazam|kazam|gui|n|kazam.desktop"
"media_rec|flameshot|Flameshot|Annotated screenshots|cmd:flameshot|flameshot gui|gui|n|org.flameshot.Flameshot.desktop"
"media_rec|peek|Peek|Animated GIF screen recorder|cmd:peek|peek|gui|n|com.uploadedlobster.peek.desktop"
"media_rec|obs|OBS Studio|Recording & streaming suite|flatpak:com.obsproject.Studio|flatpak run com.obsproject.Studio|gui|n|com.obsproject.Studio.desktop"
# ---- Data analysis ----------------------------------------------------------------
"data|cyberchef|CyberChef|Offline data transformation toolkit|glob:$PROGRAMS_DIR/CyberChef/CyberChef*.html|for f in '$PROGRAMS_DIR'/CyberChef/CyberChef*.html; do xdg-open \"\$f\"; break; done|gui|y|"
"data|sqlitebrowser|DB Browser for SQLite|Visual SQLite editor|cmd:sqlitebrowser|sqlitebrowser|gui|n|sqlitebrowser.desktop,org.sqlitebrowser.sqlitebrowser.desktop"
"data|openrefine|OpenRefine|Messy data cleaning (http://127.0.0.1:3333)|cmd:openrefine|openrefine|wait|y|"
"data|csvkit|csvkit|CSV toolkit (csvlook, csvstat, csvgrep…)|cmd:csvlook|csvlook --help|cli|y|"
"data|yq|yq|YAML/JSON/XML processor|file:/usr/local/bin/yq|/usr/local/bin/yq --help|cli|n|"
"data|jq|jq|JSON processor|cmd:jq|jq --help|cli|n|"
"data|gephi|Gephi|Network graph visualisation|flatpak:org.gephi.Gephi|flatpak run org.gephi.Gephi|gui|n|org.gephi.Gephi.desktop"
"data|graphviz|Graphviz|Graph rendering (dot)|cmd:dot|dot -V|cli|n|"
"data|miller|Miller|awk/sed/cut for CSV & JSON (mlr)|cmd:mlr|mlr --usage|cli|n|"
# ---- Browsers ---------------------------------------------------------------------
"browsers|firefox-esr|Firefox ESR|Primary OSINT browser (extensions preloaded)|cmd:firefox-esr|firefox-esr|gui|n|firefox-esr.desktop"
"browsers|brave|Brave|Chromium-based privacy browser|cmd:brave-browser|brave-browser|gui|n|brave-browser.desktop"
"browsers|torbrowser2|Tor Browser|Anonymous browsing / .onion access|flatpak:org.torproject.torbrowser-launcher|flatpak run org.torproject.torbrowser-launcher|gui|n|org.torproject.torbrowser-launcher.desktop"
)

# --- Catalog helpers -------------------------------------------------------------
# tlk_field <entry> <n>   (1-based)
tlk_field() { local IFS='|'; local -a f; read -r -a f <<< "$1"; printf '%s' "${f[$(( $2 - 1 ))]:-}"; }

# Split one catalog entry into the TLK_E_* variables.
tlk_parse() {
    local IFS='|'
    read -r TLK_E_CAT TLK_E_ID TLK_E_LABEL TLK_E_DESC TLK_E_CHECK TLK_E_CMD TLK_E_MODE TLK_E_DESKTOP TLK_E_SYSDESK <<< "$1"
}

tlk_entry_by_id() {
    local e
    for e in "${TLK_CATALOG[@]}"; do
        [ "$(tlk_field "$e" 2)" = "$1" ] && { printf '%s' "$e"; return 0; }
    done
    return 1
}

tlk_category_field() { # <key> <n>
    local c
    for c in "${TLK_CATEGORIES[@]}"; do
        [ "$(tlk_field "$c" 1)" = "$1" ] && { tlk_field "$c" "$2"; return 0; }
    done
    return 1
}

# tlk_check <check-spec>  → 0 when the tool is present
tlk_check() {
    local spec="$1" kind val
    kind="${spec%%:*}"; val="${spec#*:}"
    case "$kind" in
        cmd)     command -v "$val" >/dev/null 2>&1 ;;
        dir)     [ -d "$val" ] ;;
        file)    [ -f "$val" ] ;;
        glob)    compgen -G "$val" >/dev/null 2>&1 ;;
        flatpak) command -v flatpak >/dev/null 2>&1 && flatpak info "$val" >/dev/null 2>&1 ;;
        *)       return 1 ;;
    esac
}

# Directory a venv-mode tool runs from (check is dir:<tool>/.venv)
tlk_venv_dir() { local d="${1#dir:}"; printf '%s' "${d%/.venv}"; }

# First existing system .desktop id from a comma separated candidate list
tlk_find_desktop() {
    local id d
    local -a dirs=("$TLK_APPS_DIR" /usr/share/applications /usr/local/share/applications
                   /var/lib/flatpak/exports/share/applications
                   "$HOME/.local/share/flatpak/exports/share/applications")
    local IFS=','
    for id in $1; do
        for d in "${dirs[@]}"; do
            [ -f "$d/$id" ] && { printf '%s' "$id"; return 0; }
        done
    done
    return 1
}

# --- Desktop launchers -------------------------------------------------------------
# Writes ~/.local/share/applications/tlk-<id>.desktop for every installed catalog
# entry that wants one (desktop=y), plus a copy in the tool's category folder.
tlk_install_launchers() {
    local e n=0 cat_dir icon terminal exec_line
    mkdir -p "$TLK_APPS_DIR"
    # Launchers from an earlier run are regenerated from scratch.
    rm -f "$TLK_APPS_DIR"/tlk-*.desktop
    for e in "${TLK_CATALOG[@]}"; do
        tlk_parse "$e"
        [ "$TLK_E_DESKTOP" = "y" ] || continue
        tlk_check "$TLK_E_CHECK" || continue
        cat_dir="$(tlk_category_field "$TLK_E_CAT" 4)"
        icon="utilities-terminal"; terminal="true"
        if [ "$TLK_E_MODE" = "gui" ]; then icon="applications-internet"; terminal="false"; fi
        exec_line="\"$TLK_BIN\" --run $TLK_E_ID"
        cat > "$TLK_APPS_DIR/tlk-${TLK_E_ID}.desktop" <<DESKTOP_EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=${TLK_E_LABEL}
Comment=${TLK_E_DESC}
Exec=${exec_line}
Icon=${icon}
Terminal=${terminal}
Categories=Network;Security;
Keywords=osint;tracelaunchkit;${TLK_E_ID};
StartupNotify=false
X-TraceLaunchKit=${TLK_VERSION}
DESKTOP_EOF
        chmod +x "$TLK_APPS_DIR/tlk-${TLK_E_ID}.desktop"
        if [ -n "$cat_dir" ]; then
            mkdir -p "$cat_dir"
            cp -f "$TLK_APPS_DIR/tlk-${TLK_E_ID}.desktop" "$cat_dir/"
        fi
        n=$((n + 1))
    done
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$TLK_APPS_DIR" >/dev/null 2>&1 || true
    echo "TraceLaunchKit: wrote $n desktop launchers to $TLK_APPS_DIR"
}

# All .desktop ids (TraceLaunchKit + system) that exist for one category
tlk_category_desktop_ids() {
    local key="$1" e sys
    for e in "${TLK_CATALOG[@]}"; do
        tlk_parse "$e"
        [ "$TLK_E_CAT" = "$key" ] || continue
        if [ "$TLK_E_DESKTOP" = "y" ] && [ -f "$TLK_APPS_DIR/tlk-${TLK_E_ID}.desktop" ]; then
            printf '%s\n' "tlk-${TLK_E_ID}.desktop"
        fi
        if [ -n "$TLK_E_SYSDESK" ] && sys="$(tlk_find_desktop "$TLK_E_SYSDESK")"; then
            printf '%s\n' "$sys"
        fi
    done | awk '!seen[$0]++'
}

# GNOME app-grid folders, one per category. Existing (non-TraceLaunchKit)
# folders such as "Utilities" and "System" are preserved.
tlk_gnome_folders() {
    command -v gsettings >/dev/null 2>&1 || { echo "gsettings not available"; return 1; }
    local base="org.gnome.desktop.app-folders" c key title fid ids list current merged
    current="$(gsettings get "$base" folder-children 2>/dev/null || echo "@as []")"
    merged="$(python3 - "$current" "${TLK_CATEGORIES[@]}" <<'PY'
import ast, sys
cur = sys.argv[1].replace("@as ", "")
try:
    items = list(ast.literal_eval(cur))
except Exception:
    items = []
ours = [c.split("|")[4] for c in sys.argv[2:]]
legacy = {"OSINT-Social","OSINT-Email","OSINT-Web","OSINT-DNS","OSINT-Phone","OSINT-Metadata",
          "OSINT-ImageForensics","OSINT-Documents","OSINT-Frameworks","OSINT-Forensics","OSINT-Geo",
          "OSINT-DarkWeb","OSINT-CryptoHash","OSINT-DataAnalysis","OPSEC-Privacy","Media-Video",
          "OSINT-Archival","OSINT-Browsers"}
keep = [i for i in items if i not in legacy and i not in ours]
print(str(keep + ours))
PY
)"
    gsettings set "$base" folder-children "$merged"
    for c in "${TLK_CATEGORIES[@]}"; do
        key="$(tlk_field "$c" 1)"; title="$(tlk_field "$c" 2)"; fid="$(tlk_field "$c" 5)"
        ids="$(tlk_category_desktop_ids "$key")"
        list="$(printf '%s\n' "$ids" | awk 'NF{printf "%s\x27%s\x27", (n++?", ":""), $0}')"
        local path="/org/gnome/desktop/app-folders/folders/${fid}/"
        gsettings set "${base}.folder:${path}" name "$title"
        gsettings set "${base}.folder:${path}" apps "[${list}]"
        gsettings set "${base}.folder:${path}" translate false 2>/dev/null || true
    done
    echo "TraceLaunchKit: GNOME app folders configured"
}

# Per-category README.md listing what is installed there and how to run it.
tlk_category_readmes() {
    local c key title dir e now
    now="$(date +%Y-%m-%d)"
    for c in "${TLK_CATEGORIES[@]}"; do
        key="$(tlk_field "$c" 1)"; title="$(tlk_field "$c" 2)"; dir="$(tlk_field "$c" 4)"
        [ -n "$dir" ] || continue
        mkdir -p "$dir"
        # media_dl shares a directory with web: append instead of overwrite.
        if [ "$key" = "media_dl" ]; then
            printf '\n' >> "$dir/README.md"
        else
            {
                printf '# %s\n\n' "$(basename "$dir")"
                printf 'Generated by TraceLaunchKit v%s on %s.\n' "$TLK_VERSION" "$now"
                printf 'Run `tlk` for the interactive menu, or `tlk --run <id>` to start one tool.\n'
            } > "$dir/README.md"
        fi
        {
            printf '\n## %s\n\n' "$title"
            printf '| Status | Id | Tool | Description | Command |\n|---|---|---|---|---|\n'
            for e in "${TLK_CATALOG[@]}"; do
                tlk_parse "$e"
                [ "$TLK_E_CAT" = "$key" ] || continue
                local st="missing"; tlk_check "$TLK_E_CHECK" && st="installed"
                local how="$TLK_E_CMD"
                [ "$TLK_E_MODE" = "venv" ] && how="cd $(tlk_venv_dir "$TLK_E_CHECK") && source .venv/bin/activate && $TLK_E_CMD"
                printf '| %s | `%s` | %s | %s | `%s` |\n' "$st" "$TLK_E_ID" "$TLK_E_LABEL" "$TLK_E_DESC" "${how//|/\\|}"
            done
        } >> "$dir/README.md"
    done
    echo "TraceLaunchKit: category READMEs written under $TOOLS_DIR"
}
