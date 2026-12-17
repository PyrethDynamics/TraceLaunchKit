# Third-Party Software Notices

TraceLaunchKit (maintained by **Pyreth Dynamics**) installs, configures, organizes, or references third-party software developed and maintained by independent authors and organizations.

Unless explicitly stated otherwise:

- no claim of ownership is made over third-party software;
- no third-party component is relicensed by this repository;
- each third-party component remains subject to its own license, terms of use, and acceptable use policies; and
- inclusion of a third-party component does not imply endorsement by its authors, maintainers, or distributors.

This repository is an automation/bootstrap project and does **not** redistribute third-party software. Every component is fetched at install time from its official channel: Debian repositories, Flathub, PyPI (via `pipx` / `uv` / `pip` inside project-local virtual environments), upstream Git repositories, upstream release downloads, vendor apt repositories (Brave, Signal, sn0int), or Mozilla Add-ons.

## Methodology Credit

TraceLaunchKit is inspired in part by OSINT workstation methodology and investigative workflow concepts associated with Michael Bazzell and IntelTechniques.

Michael Bazzell and IntelTechniques remain the owners of their own work, names, and materials. This repository is not affiliated with, endorsed by, or sponsored by IntelTechniques. Optional steps that download IntelTechniques material (search-tool pages, the Firefox profile template when `TLK_FF_TEMPLATE=1`, or credential-protected helper scripts) fetch it directly from inteltechniques.com; it is not included in this repository.

## Third-Party Tools

The tables below list the upstream projects installed by `setup.sh` (v12). Licenses were taken from each project's repository or package metadata at the time of the v12 update (December 2026); the upstream project is always the authoritative source. The list is a practical attribution record, not an exhaustive inventory of every dependency.

### Username, Social Media and Email OSINT

| Tool | Upstream Project | Install method | Listed License |
|---|---|---|---|
| Sherlock | sherlock-project/sherlock | pipx | MIT |
| SocialScan | iojw/socialscan | pipx | MIT |
| Maigret | soxoj/maigret | pipx | MIT |
| Blackbird | p1ngul1n0/blackbird | git + venv | No license file published upstream |
| WhatsMyName-Python | C3n7ral051nt4g3ncy/WhatsMyName-Python | pipx (git) | MIT |
| Osintgram | Datalux/Osintgram | git + venv | GPL-3.0 |
| linkedin2username | initstring/linkedin2username | git + venv | MIT |
| Telepathy | jordanwildon/Telepathy (Telepathy Community) | pipx | MIT |
| BDFR | aliparlakci/bulk-downloader-for-reddit | pipx | GPL-3.0 |
| CrossLinked | m8sec/CrossLinked | pipx | GPL-3.0-or-later |
| Mr.Holmes | Lucksi/Mr.Holmes | git + venv | GPL-3.0 |
| GHunt | mxrch/GHunt | pipx | AGPL-3.0 |
| H8mail | khast3x/h8mail | pipx | BSD |
| Holehe | megadose/holehe | pipx | GPL-3.0 |
| EmailFinder | Josue87/EmailFinder | pipx | GPL-3.0-or-later |
| Eyes | N0rz3/Eyes | git + venv | GPL-3.0 |

### Web Recon, Archival and Media Download

| Tool | Upstream Project | Install method | Listed License |
|---|---|---|---|
| theHarvester | laramies/theHarvester | uv tool (Python 3.14) | GPL-2.0 |
| Photon | s0md3v/Photon | git + venv | GPL-3.0 |
| EyeWitness | RedSiege/EyeWitness | pipx (git) | GPL-3.0 |
| Carbon14 | Lazza/Carbon14 | pipx | GPL-3.0 |
| HTTrack | xroche/httrack | apt | GPL-3.0 |
| changedetection.io | dgtlmoon/changedetection.io | pipx | Apache-2.0 |
| ArchiveBox | ArchiveBox/ArchiveBox | pipx | MIT |
| internetarchive (ia) | jjjake/internetarchive | pipx | AGPL-3.0 |
| yt-dlp | yt-dlp/yt-dlp | pipx | Unlicense |
| Gallery-DL | mikf/gallery-dl | pipx | GPL-2.0 |
| Instaloader | instaloader/instaloader | pipx | MIT |
| Toutatis | megadose/toutatis | pipx | GPL-3.0 |
| Streamlink | streamlink/streamlink | pipx | BSD-2-Clause |
| waybackpy | akamhy/waybackpy | pipx | MIT |
| waybackpack | jsvine/waybackpack | pipx | MIT |
| RipMe | RipMeApp/ripme | release download | MIT |
| geckodriver | mozilla/geckodriver | release download | MPL-2.0 |

### DNS, Network and Frameworks

| Tool | Upstream Project | Install method | Listed License |
|---|---|---|---|
| Amass | owasp-amass/amass | release download | Apache-2.0 |
| Subfinder / dnsx / httpx | projectdiscovery | release download | MIT |
| Sublist3r | aboul3la/Sublist3r | apt | GPL-2.0 |
| dnstwist | elceef/dnstwist | pipx | Apache-2.0 |
| PhoneInfoga | sundowndev/phoneinfoga | release download | GPL-3.0 |
| SpiderFoot | smicallef/spiderfoot | git + venv (Python 3.11 via uv) | MIT |
| Recon-ng | lanmaster53/recon-ng | apt | GPL-3.0 |
| sn0int | kpcyrd/sn0int | vendor apt repo | GPL-3.0 |
| Nmap | nmap.org | apt | Nmap Public Source License |
| Masscan | robertdavidgraham/masscan | apt | AGPL-3.0 |

### Metadata, Documents, Image and Digital Forensics

| Tool | Upstream Project | Install method | Listed License |
|---|---|---|---|
| ExifTool | exiftool.org | apt | Perl Artistic / GPL |
| MAT2 | 0xacab.org/jvoisin/mat2 | apt | LGPL-3.0 |
| xeuledoc | Malfrats/xeuledoc | pipx | GPL-3.0 |
| Metagoofil | opsdisk/metagoofil | git + venv | GPL-3.0 |
| oletools | decalage2/oletools | pipx | BSD-2-Clause |
| OCRmyPDF | ocrmypdf/OCRmyPDF | apt | MPL-2.0 |
| Volatility 3 | volatilityfoundation/volatility3 | pipx | Volatility Software License (VSL) |
| Binwalk | ReFirmLabs/binwalk | apt | MIT |
| Stegseek | RickdeJager/stegseek | release .deb / source | GPL-2.0 |
| StegoVeritas | bannsec/stegoVeritas | pipx | MIT |
| Sherloq | GuidoBartoli/sherloq | git + venv (Python 3.11 via uv) | GPL-3.0 |
| Wireshark | wireshark.org | apt | GPL-2.0 |
| YARA | VirusTotal/yara | apt | BSD-3-Clause |
| The Sleuth Kit / Autopsy 2 | sleuthkit.org | apt | IPL / CPL / GPL (mixed) |

### Crypto, Privacy and Security Utilities

| Tool | Upstream Project | Install method | Listed License |
|---|---|---|---|
| Search-That-Hash | HashPals/Search-That-Hash | pipx | GPL-3.0-or-later |
| Name-That-Hash | HashPals/Name-That-Hash | pipx | GPL-3.0-or-later |
| hashcat | hashcat/hashcat | apt | MIT |
| John the Ripper | openwall/john | apt | GPL-2.0 |
| KeePassXC | keepassxreboot/keepassxc | apt | GPL-2.0 / GPL-3.0 |
| VeraCrypt | veracrypt/VeraCrypt | release .deb | Apache-2.0 / TrueCrypt License 3.0 |
| Signal Desktop | signalapp/Signal-Desktop | vendor apt repo | AGPL-3.0 |
| Cryptomator | cryptomator/cryptomator | Flatpak | GPL-3.0 |
| Element | element-hq/element-desktop | Flatpak | AGPL-3.0 / GPL-3.0 |
| OnionShare | onionshare/onionshare | Flatpak | GPL-3.0 |
| Tor Browser Launcher | torproject/torbrowser-launcher | Flatpak | MIT |
| Kalitorify | brainfucksec/kalitorify | git (archived upstream) | GPL-3.0 |

### Geolocation and Data Analysis

| Tool | Upstream Project | Install method | Listed License |
|---|---|---|---|
| GeoIntel (formerly GeoSpy) | atiilla/geospy | pipx | MIT |
| QGIS | qgis.org | apt | GPL-2.0 |
| Google Earth Pro | Google | vendor .deb | Proprietary (Google terms) |
| CyberChef | gchq/CyberChef | release download | Apache-2.0 |
| OpenRefine | OpenRefine/OpenRefine | apt | BSD-3-Clause |
| Gephi | gephi/gephi | Flatpak | CDDL-1.0 / GPL-3.0 dual license |
| csvkit | wireservice/csvkit | pipx | MIT |
| yq | mikefarah/yq | release download | MIT |

### Helper Tooling

| Tool | Upstream Project | Install method | Listed License |
|---|---|---|---|
| uv | astral-sh/uv | pipx | MIT OR Apache-2.0 |
| pipx | pypa/pipx | apt | MIT |
| Dash to Dock | micheleg/dash-to-dock | apt | GPL-2.0 |
| Desktop Icons NG | rastersoft/desktop-icons-ng | apt | GPL-3.0 |
| Brave Browser | brave/brave-browser | vendor apt repo | MPL-2.0 |
| Firefox ESR | Mozilla | apt | MPL-2.0 |

## Browser Extensions

`setup.sh` writes a Firefox enterprise policy that installs the following add-ons directly from Mozilla Add-ons (addons.mozilla.org). Add-on IDs were verified against the AMO API in December 2026.

- Firefox Multi-Account Containers
- uBlock Origin
- DownThemAll!
- FireShot
- Nimbus Screenshot
- SingleFile
- Exif Viewer
- User-Agent Switcher and Manager
- Image Search Options
- Search by Image
- Web Archives
- Copy Selected Links
- OneTab
- Stream Detector

Each browser extension remains subject to its own listing terms, publisher conditions, and license. The authoritative source for those terms is the official extension listing and the publisher's repository or documentation.

## Removed in v12

These components were referenced by earlier versions and are no longer installed because they were discontinued or broken upstream: `twayback` (no longer published on PyPI), `ntscraper` (depends on Nitter, which shut down), `OSINT-SPY` (unmaintained since 2020; its Clearbit backend was discontinued), the "The m3u8 Stream Detector" add-on (removed from Mozilla Add-ons), and the Bulk Media Downloader add-on (its only release dates from 2017 and current Firefox rejects its legacy signature).

## Package Sources and Distribution Channels

License terms for software obtained through these channels are determined by the original maintainers and distributors of each component.

For Debian-packaged software, package-specific copyright and licensing information is available on an installed system under:

```text
/usr/share/doc/<package>/copyright
```

For Python packages, Flatpaks, browser extensions, and upstream Git repositories, the authoritative license source remains the upstream project's repository, package metadata, or official documentation.

## Scope and Completeness

This notice file identifies major upstream projects and provides a practical attribution record. It may not be a complete inventory of every Debian package, transitive Python dependency, Flatpak runtime, extension dependency, or shared library installed during setup. Those components remain governed by their own notices and licenses.

## Redistribution Notice

This repository contains only original scripts, documentation, and configuration that fetch third-party software from official upstream sources. If you redistribute a built VM image or bundle third-party binaries, copied source trees, packaged browser extensions, or proprietary installers (for example Google Earth Pro), additional obligations apply depending on each component's license — particularly copyleft, network-copyleft (AGPL), dual-license, and proprietary terms.

## No Endorsement

Reference to any third-party project, company, author, maintainer, or distributor is provided for attribution and notice purposes only. No endorsement, sponsorship, affiliation, or certification is claimed or implied unless explicitly stated by the relevant rights holder.

## Related Repository Files

- `LICENSE.md`
- `DISCLAIMER.md`
- `README.md`
- `CHANGELOG.md`

This document does not replace the actual license text of any third-party project. The definitive licensing terms for each component remain the official license and notices distributed by that component's maintainers.
