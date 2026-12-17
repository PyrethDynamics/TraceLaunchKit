# TraceLaunchKit

**TraceLaunchKit (TLK)** by **Pyreth Dynamics** is a Debian 13 + GNOME bootstrap that installs, configures, and organizes a large OSINT, digital-investigation, privacy, and defensive-security toolkit into a structured workstation — ideally a dedicated virtual machine.

It:

- installs system dependencies, desktop utilities, and ~120 tools from their official upstream sources
- sets up Firefox ESR (with 14 OSINT extensions preinstalled by policy), Brave, and Tor Browser
- organizes tools into category folders under `~/Tools`
- creates desktop launchers and GNOME app-grid folders for every installed tool
- applies GNOME usability tweaks for a dedicated investigation VM
- ships the **`tlk` navigator**: a terminal menu that shows what is installed and launches any tool
- logs every step and clearly separates required failures from optional skips

**Current version: v12.0.0** (December 2026) — see [`CHANGELOG.md`](CHANGELOG.md) for what changed since v11.

Basic Linux terminal knowledge is expected (cloning a repo, running scripts, using `sudo`, rebooting). New to Linux or VMs? Follow the step-by-step [beginner guide](<guide(for newbies).md>).

A full run takes roughly **30 minutes to 2 hours** depending on bandwidth and VM resources, and needs about **25–30 GB** of free disk space.

---

## Table of Contents

- [Quick Start](#quick-start)
- [Repository Layout](#repository-layout)
- [Supported Environment](#supported-environment)
- [How setup.sh Works](#how-setupsh-works)
- [Setup Sections](#setup-sections)
- [Options and Environment Variables](#options-and-environment-variables)
- [The tlk Navigator](#the-tlk-navigator)
- [Tool Categories](#tool-categories)
- [Browsers and Firefox Extensions](#browsers-and-firefox-extensions)
- [Outputs and Artifacts](#outputs-and-artifacts)
- [Updating an Existing Install](#updating-an-existing-install)
- [Troubleshooting](#troubleshooting)
- [Legal, Ethical, and Safety Notice](#legal-ethical-and-safety-notice)
- [Third-Party Software and Attribution](#third-party-software-and-attribution)
- [Credits](#credits)
- [License](#license)

---

## Quick Start

On a fresh **Debian 13 (trixie) + GNOME** install, logged in as your normal user:

```bash
sudo apt update && sudo apt install -y git
```

```bash
git clone https://github.com/PyrethDynamics/TraceLaunchKit.git
```

```bash
cd TraceLaunchKit && chmod +x setup.sh navigation.sh && ./setup.sh
```

Then reboot, open a terminal, and run:

```bash
tlk
```

> Run `setup.sh` as your **normal user**, not with `sudo` — it asks for your password once and calls `sudo` itself when needed. Running it as root is refused, because tools would be installed into root's home directory.

> Run it from a terminal **inside the GNOME desktop**. Over SSH or a text console the GNOME tweaks (sections 3 and 27) are skipped; you can apply them later with `./setup.sh --only 3,27` from a GNOME terminal.

---

## Repository Layout

| File | Purpose |
|---|---|
| `setup.sh` | The bootstrap. 28 sections, each made of tracked steps. |
| `navigation.sh` | The interactive tool navigator (installed as `tlk`). |
| `lib/tlk-common.sh` | Shared library: directory layout, the **tool catalog** (how every tool is detected and launched), launcher / app-folder / README generation. |
| `guide(for newbies).md` | Beginner walkthrough: download Debian, build a VirtualBox VM, run TraceLaunchKit. |
| `CHANGELOG.md` | Version history. |
| `DISCLAIMER.md` | Legal, ethical, and use limitations. |
| `THIRD_PARTY_NOTICES.md` | Attribution and licenses of everything the script installs. |
| `LICENSE.md` | MIT license for TraceLaunchKit's own code and docs. |

---

## Supported Environment

- **Distribution:** Debian 13 "trixie" (amd64 recommended; arm64 works with a few amd64-only tools skipped)
- **Desktop:** GNOME 48 (Debian's default GNOME)
- **Shell:** Bash
- **User:** a normal account with `sudo` rights
- **Target:** a dedicated VM or lab machine, not your daily-driver computer

Other Debian-based systems may work, but the package names, Python versions, and GNOME settings are written for Debian 13. The script warns (but continues) when it detects anything else.

---

## How setup.sh Works

`setup.sh` runs a list of numbered **sections**. Each section is made of **steps**, and every step is either:

- **required** (`track`) — shown as `✓ ok` or `✗ FAILED`, and listed under *FAILED STEPS* in the summary, or
- **optional** (`track_warn`) — shown as `✓ ok` or `⚠ skipped`, for components that are nice to have or may not exist on every system.

Each step runs in an isolated subshell with error checking fully active, so a failure inside a step is reported as a failure (earlier versions could report broken installs as "ok"). All output goes to a timestamped log; the screen only shows the step list. The script's exit code is `0` only when no required step failed.

Tools are installed with the most reliable upstream method for each one:

| Method | Used for |
|---|---|
| `apt` | Debian-packaged tools and system dependencies (Nmap, Wireshark, Recon-ng, Sublist3r, QGIS, …) |
| `pipx` | Python command-line tools, each isolated in its own environment (Sherlock, Maigret, GHunt, yt-dlp, …) |
| `uv` | Tools that need a Python version Debian 13 does not ship: theHarvester (Python 3.14), SpiderFoot and Sherloq (Python 3.11) |
| `git clone` + project `.venv` | Repository-based tools run from source (Blackbird, Photon, Osintgram, Metagoofil, …) |
| Release downloads | Single binaries and packages: Amass, Subfinder/dnsx/httpx, PhoneInfoga, geckodriver, VeraCrypt, yq, RipMe, CyberChef |
| Vendor apt repositories | Brave, Signal Desktop, sn0int — each limited to its own signing key (`signed-by`) |
| Flatpak (Flathub) | Tor Browser Launcher, OnionShare, Cryptomator, Element, Gephi, OBS Studio |

Release versions are resolved at run time from the upstream Git tags (falling back to a known-good pinned version), so the script does not go stale as quickly as hard-coded download links.

Re-running `setup.sh` is safe: existing clones are fast-forwarded, pipx tools are upgraded, and launchers are regenerated.

---

## Setup Sections

List them at any time with `./setup.sh --list`.

| # | Section | Highlights |
|---|---|---|
| 1 | Pre-flight checks | Debian 13 check, connectivity, free disk space, removal of stale/unsafe repo entries left by older versions |
| 2 | Base dependencies | build tools, Python, pipx, **uv**, utilities (`jq`, `ripgrep`, `tmux`, `bind9-dnsutils`, …) |
| 3 | GNOME configuration | Dash to Dock + Desktop Icons NG from Debian, dark theme, no screen lock/suspend, window buttons |
| 4 | Browsers | Firefox ESR, Brave (official repo), Tor Browser (Flathub) |
| 5 | Media & video | VLC, FFmpeg, yt-dlp, Streamlink |
| 6 | Social media OSINT | Sherlock, SocialScan, Maigret, Blackbird, WhatsMyName, Osintgram, LinkedIn2Username, Telepathy, BDFR, CrossLinked, Mr.Holmes |
| 7 | Email & breach | GHunt, H8mail, Holehe, EmailFinder, Eyes |
| 8 | Hashing & crypto | Search-That-Hash, Name-That-Hash, hashcat, John the Ripper |
| 9 | Media download & archival | Gallery-DL, Instaloader, Toutatis, waybackpy, waybackpack, changedetection.io, ArchiveBox, Internet Archive CLI, RipMe |
| 10 | Web recon | HTTrack, geckodriver, EyeWitness (+ Chromium), Photon, theHarvester, Carbon14 |
| 11 | DNS & subdomains | Amass, Sublist3r, DNSTwist, Subfinder, dnsx, httpx |
| 12 | Phone OSINT | PhoneInfoga |
| 13 | Metadata | MediaInfo, MAT2, Xeuledoc, Metagoofil (+ ExifTool from §2) |
| 14 | Image forensics | Steghide, Binwalk, Foremost, ImageMagick, Exiv2, StegoVeritas, Stegseek, Sherloq |
| 15 | Documents | Poppler, qpdf, oletools, Tesseract, OCRmyPDF, PDF & threat-intel Python venvs |
| 16 | Network & frameworks | Nmap, Masscan, netdiscover, SpiderFoot, Recon-ng, sn0int |
| 17 | Digital forensics | YARA, Sleuth Kit, Autopsy, Wireshark/tshark, Volatility 3 |
| 18 | Geolocation | QGIS, GDAL, Google Earth Pro, GeoIntel (formerly GeoSpy) |
| 19 | Dark web & anonymity | Tor, torsocks, proxychains4, Kalitorify, OnionShare |
| 20 | OPSEC & hardening | UFW (deny incoming), Firejail, AppArmor, auditd, AIDE, Lynis, rkhunter, chkrootkit, ClamAV, KeePassXC, gocryptfs, age, VeraCrypt, Cryptomator, Element, Signal, WireGuard/OpenVPN, macchanger; disables Bluetooth/CUPS/Avahi; sets the hostname; optional MAC randomisation |
| 21 | Data analysis | Graphviz, Miller, DB Browser for SQLite, OpenRefine, Gephi, yq, csvkit |
| 22 | Screen recording | Flameshot, Kazam, Peek, OBS Studio |
| 23 | CyberChef | Offline copy of GCHQ's CyberChef |
| 24 | Firefox ESR | Extension policy, profile preferences, optional IntelTechniques profile template |
| 25 | IntelTechniques helpers | Search-tool pages; credential-protected helper scripts when `IT_USER`/`IT_PASS` are set |
| 26 | Launchers | Installs `tlk`, writes `tlk-*.desktop` launchers and per-category READMEs |
| 27 | GNOME layout | Dock favourites and one app-grid folder per category |
| 28 | Final update | `apt full-upgrade`, autoremove, Flatpak and pipx updates |

---

## Options and Environment Variables

```text
./setup.sh                  full install
./setup.sh --list           list sections
./setup.sh --only 6,7,12    run only these sections
./setup.sh --skip 20,25     run everything except these sections
./setup.sh --help
```

| Variable | Default | Effect |
|---|---|---|
| `TLK_HOSTNAME` | `osint-vm` | Hostname to set in section 20. Use `TLK_HOSTNAME=keep` to leave it unchanged. |
| `MAC_SPOOF` | `0` | `MAC_SPOOF=1` randomises the MAC address of the primary interface on every connection (macchanger + NetworkManager). |
| `TLK_FF_TEMPLATE` | `0` | `1` also copies preferences, containers and bookmarks from the IntelTechniques Firefox profile template. Extensions are always installed by policy. |
| `IT_USER`, `IT_PASS` | unset | Your IntelTechniques OSINT VM credentials, to download their helper scripts in section 25. |
| `GITHUB_TOKEN` | unset | Optional token for higher GitHub API limits when resolving release assets. |
| `TLK_TOOLS_DIR` | `~/Tools` | Where category folders are created. |

Example:

```bash
TLK_HOSTNAME=keep MAC_SPOOF=1 ./setup.sh --skip 25
```

---

## The tlk Navigator

After setup, the navigator is installed as `tlk` (it is also `./navigation.sh` in the repository):

```text
tlk                  interactive menu (categories → tools, with ✓ / ✗ install status)
tlk --status         installed / missing report for every tool
tlk --missing        only what is missing
tlk --list           every tool id with a description
tlk --run <id>       launch one tool, e.g.  tlk --run sherlock
tlk --help
```

How tools are launched:

- **Command-line tools** print their help, then leave you in a shell (`(tlk:sherlock) ~ $`) to run them; type `exit` to return to the menu.
- **Repository tools** (Blackbird, Photon, SpiderFoot, …) open that shell inside the tool's folder with its virtual environment already activated.
- **Web-UI tools** (SpiderFoot on `127.0.0.1:5001`, Osintgram on `127.0.0.1:8000`, changedetection.io on `127.0.0.1:5000`, OpenRefine on `127.0.0.1:3333`) start their server in the terminal; stop with `Ctrl+C`.
- **GUI applications** start in the background and the menu stays open.

Every desktop launcher (`tlk-<id>.desktop`) simply runs `tlk --run <id>`, so the menu, the app grid and the dock all behave the same way.

---

## Tool Categories

| # | Category | Folder |
|---|---|---|
| 1 | Username & Social Media OSINT | `~/Tools/01-Social-Media` |
| 2 | Email & Breach Intelligence | `~/Tools/02-Email-Breach` |
| 3 | Web Recon & Crawling | `~/Tools/03-Web-Recon` |
| 4 | Media Download & Archival | `~/Tools/03-Web-Recon` |
| 5 | DNS & Subdomain Enumeration | `~/Tools/04-DNS-Subdomain` |
| 6 | Phone Number OSINT | `~/Tools/05-Phone-OSINT` |
| 7 | Metadata Analysis | `~/Tools/06-Metadata` |
| 8 | Image Forensics & Steganography | `~/Tools/07-Image-Forensics` |
| 9 | Document & File Analysis | `~/Tools/08-Documents` |
| 10 | Network & IP Intelligence | `~/Tools/09-OSINT-Frameworks` |
| 11 | Crypto & Hash Tools | `~/Tools/13-Crypto-Hash` |
| 12 | Digital Forensics | `~/Tools/10-Digital-Forensics` |
| 13 | Geolocation & Mapping | `~/Tools/11-Geolocation` |
| 14 | Dark Web & Anonymity | `~/Tools/12-Dark-Web` |
| 15 | OPSEC & Privacy Hardening | `~/Tools/15-OPSEC-Privacy` |
| 16 | Media & Screen Recording | `~/Tools/16-Media-Video` |
| 17 | Data Analysis & Link Tools | `~/Tools/14-Data-Analysis` |
| 18 | Browsers | `~/Tools/17-Browsers` |

Each folder contains a generated `README.md` listing its tools, whether each one is installed, and the exact command to run it, plus a copy of each tool's launcher.

Some tools need your own accounts or API keys before they return results — for example GHunt (Google login cookies), Telepathy (Telegram API ID), Osintgram (HikerAPI key or an Instagram login), GeoIntel (Google Gemini API key), and several theHarvester / SpiderFoot / Amass data sources.

---

## Browsers and Firefox Extensions

| Browser | Source | Notes |
|---|---|---|
| Firefox ESR | Debian | Primary OSINT browser, extensions preinstalled |
| Brave | Brave's official apt repository | Chromium-based; `brave-browser --tor` opens a Tor window |
| Tor Browser | Flathub (`org.torproject.torbrowser-launcher`) | Downloads and verifies Tor Browser on first start |

Firefox extensions are installed through an **enterprise policy** (`/etc/firefox/policies/policies.json`, with a copy in `/usr/lib/firefox-esr/distribution/`). Firefox downloads them from Mozilla Add-ons the next time it starts (give it a minute on the first launch), keeps them updated, and pins them to the toolbar. Every add-on ID below was verified against addons.mozilla.org, and all 14 were confirmed to install and run on Firefox ESR 153:

Firefox Multi-Account Containers · uBlock Origin · DownThemAll! · FireShot · Nimbus Screenshot · SingleFile · Exif Viewer · User-Agent Switcher and Manager · Image Search Options · Search by Image · Web Archives · Copy Selected Links · OneTab · Stream Detector

To remove one, delete its entry from both `policies.json` files (or uninstall the policies entirely) and restart Firefox.

---

## Outputs and Artifacts

| Path | Contents |
|---|---|
| `~/Tools/<NN-Category>/` | Repository-based tools, launcher copies, category `README.md` |
| `~/.local/bin/` | pipx and uv tools, and the `tlk` command |
| `~/.local/share/tracelaunchkit/` | Installed copy of the navigator and its library |
| `~/.local/share/applications/tlk-*.desktop` | Desktop launchers (plus `tracelaunchkit.desktop` for the navigator) |
| `~/Downloads/Programs/` | CyberChef, RipMe, shared PDF / threat-intel Python venvs |
| `/usr/local/bin/` | Amass, Subfinder, dnsx, httpx, PhoneInfoga, geckodriver, yq |
| `~/osint-bootstrap-YYYYMMDD-HHMMSS.log` | Full log of the run, ending with a `tlk --status` report |

---

## Updating an Existing Install

```bash
cd ~/TraceLaunchKit && git pull && ./setup.sh
```

Upgrading from v11 is supported: v12 removes the tools that no longer work, moves relocated ones (EyeWitness, theHarvester, Amass, RipMe, Sherloq's venv, …), replaces v11's launchers with `tlk-*` launchers, and fixes the apt repository entries v11 left behind. To refresh only some sections, use `--only`, for example `./setup.sh --only 6,7`.

---

## Troubleshooting

**A step failed.** Open the log (path shown at the end of the run). Each step starts with a `──── step: <name> ────` header, and a failure line names the exact command that failed. Fix the cause and re-run just that section, e.g. `./setup.sh --only 11`.

**A tool shows ✗ in `tlk`.** `tlk --missing` lists what is missing and how each tool is detected. Re-run the matching section.

**`tlk` or a pipx tool is "command not found".** Log out and back in (or reboot) so `~/.local/bin` is on your `PATH`; until then use `~/.local/bin/tlk`.

**Firefox extensions did not appear.** They are installed the first time Firefox ESR starts with network access. Check `about:policies` — it should show *Active* policies with an `ExtensionSettings` entry.

**GNOME dock or app folders unchanged.** Those steps need a GNOME session. Run `./setup.sh --only 3,27` from a terminal inside GNOME, then log out and back in.

**apt is locked.** On a freshly installed VM, automatic updates may hold the package lock for a few minutes; the script waits up to 10 minutes for it.

**A repository tool lacks dependencies.** Re-running its section recreates or updates its `.venv`. Upstream projects occasionally change their requirements; the log shows the pip error.

---

## Legal, Ethical, and Safety Notice

TraceLaunchKit is intended **only for educational, research, legitimate investigative, and defensive security purposes**.

By using this project, you agree that:

- you are solely responsible for how you use the script and the tools it installs
- you will comply with applicable laws, regulations, platform terms, and ethical standards
- you will not use it for unlawful surveillance, stalking, harassment, exploitation, or unauthorized access
- Pyreth Dynamics is not responsible for misuse, damages, legal consequences, or other outcomes arising from use of this repository

The software is provided **AS IS**, without warranty of any kind. Read the full [`DISCLAIMER.md`](DISCLAIMER.md).

---

## Third-Party Software and Attribution

TraceLaunchKit does not redistribute third-party software; it installs each tool from its official source at run time. Each tool remains the property of its authors and is governed by its own license — inclusion does not imply endorsement by those authors. The full list of installed projects, their sources and licenses is in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

---

## Credits

**Project:** TraceLaunchKit — © 2026 Pyreth Dynamics

**Methodology inspiration:** Michael Bazzell / IntelTechniques (independent; not affiliated with or endorsed by IntelTechniques)

**Upstream developers:** the maintainers of the many OSINT, privacy, forensic, browser, and analysis tools that TraceLaunchKit installs.

Issues and suggestions are welcome on the [GitHub repository](https://github.com/PyrethDynamics/TraceLaunchKit).

---

## License

TraceLaunchKit's own scripts and documentation are released under the [MIT License](LICENSE.md). Third-party tools keep their own licenses (see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)).
