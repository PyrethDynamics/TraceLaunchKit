# OSINT + OPSEC VM Bootstrap

A Debian 13 + GNOME bootstrap project that installs, configures, and organizes a large OSINT, digital investigation, privacy, and defensive security toolkit into a structured workstation.

This repository is designed to automate the setup of a research-focused OSINT and OPSEC environment by:

- installing system dependencies and desktop utilities
- setting up browsers and privacy-oriented tooling
- cloning and configuring many upstream OSINT tools
- organizing tools into category folders under `~/Tools`
- generating launchers for easier access from the desktop environment
- applying GNOME usability tweaks for a dedicated investigation VM
- configuring Firefox ESR with a set of OSINT-oriented extensions
- providing a terminal-based navigator for launching tools by category

This project targets **Debian 13 + GNOME** and presents itself as **OSINT + OPSEC VM Bootstrap v11** with a companion **Tool Navigator** menu script. It also keeps installation logs and distinguishes between required failures and optional skipped items during setup.

---

## Table of Contents

- [Overview](#overview)
- [What This Repository Contains](#what-this-repository-contains)
- [Core Features](#core-features)
- [Supported Environment](#supported-environment)
- [Repository Structure](#repository-structure)
- [Tool Categories](#tool-categories)
- [Setup Workflow](#setup-workflow)
- [Navigator Interface](#navigator-interface)
- [Browsers and Firefox Extensions](#browsers-and-firefox-extensions)
- [Installation](#installation)
- [How Tools Are Installed](#how-tools-are-installed)
- [Outputs and Artifacts](#outputs-and-artifacts)
- [Operational Notes](#operational-notes)
- [Legal, Ethical, and Safety Notice](#legal-ethical-and-safety-notice)
- [Third-Party Software and Attribution](#third-party-software-and-attribution)
- [Troubleshooting](#troubleshooting)
- [Roadmap Ideas](#roadmap-ideas)
- [Contributing](#contributing)
- [Credits](#credits)
- [License and Notices](#license-and-notices)

---

## Overview

This repository is an automation-focused bootstrap system for building a dedicated **OSINT + OPSEC workstation** on Debian. It is intended for:

- open-source intelligence research
- cybersecurity learning and defensive analysis
- digital investigations
- metadata and document analysis
- image forensics
- privacy hardening and compartmentalized browsing
- lab, classroom, and research environments

The project emphasizes convenience and organization rather than bundling software directly. Most tools are installed from their official upstream sources by using package managers, `pipx`, `git clone`, Flatpak, or official release downloads.

---

## What This Repository Contains

This repo is structured around three main documents/scripts:

### 1. Bootstrap setup script
The main setup script performs the end-to-end machine preparation. It:

- updates the system
- installs critical dependencies
- configures GNOME behavior
- installs browsers
- installs dozens of OSINT, privacy, and forensic tools
- creates `.desktop` launchers
- writes category README files
- sets up Firefox ESR extensions
- logs successes, warnings, and failures

### 2. Tool navigator script
The navigator is a menu-driven launcher that groups installed tools into categories and makes them easier to access from a terminal interface.

### 3. Supporting repository documents
This repo also includes:

- `DISCLAIMER.txt` for legal and use limitations
- `THIRD_PARTY_NOTICES.md` / `Third-Party Software Notices.txt` for attribution and upstream license context

---

## Core Features

### Automated workstation bootstrap
Builds out a Debian-based OSINT and privacy workstation with a single setup flow.

### Organized tool layout
Creates category-based directories under `~/Tools`, making it easier to browse the installed toolset.

### Mixed installation strategy
Uses the most practical upstream method available for each tool, including:

- `apt`
- `flatpak`
- `pipx`
- `git clone`
- upstream release archives

### Desktop integration
Creates `.desktop` launchers for many tools and copies them into `~/.local/share/applications`.

### GNOME tuning
Applies desktop settings intended to make the VM more usable as a dedicated research workstation.

### Browser preparation
Installs and configures Firefox ESR, Brave, and Tor Browser support.

### Extension automation
Automates installation of a curated Firefox ESR extension set tailored for archiving, privacy, metadata inspection, screenshots, and web investigation.

### Structured logging
Tracks:

- succeeded steps
- optional skipped steps
- failed required steps

This makes post-run troubleshooting easier.

---

## Supported Environment

This project is written and organized around:

- **Distribution:** Debian 13
- **Desktop:** GNOME
- **Primary shell:** Bash
- **Target use case:** dedicated VM or lab system

It may work on similar Debian-based environments, but the scripts and desktop assumptions are clearly tuned for Debian 13 + GNOME.

---

## Repository Structure

Suggested repository layout:

```text
.
├── README.md
├── setup.sh
├── navigation.sh
├── DISCLAIMER.txt
├── THIRD_PARTY_NOTICES.md
└── ...
```

You may rename files to match your preferred repo style, but a clean and conventional version would be:

- `setup.sh` → main bootstrap installer
- `navigation.sh` → launcher / navigator
- `DISCLAIMER.txt` → legal use notice
- `THIRD_PARTY_NOTICES.md` → upstream attributions and license context

---

## Tool Categories

The navigator script organizes the environment into the following categories:

1. Username & Social Media OSINT  
2. Email & Breach Intelligence  
3. Web Recon & Crawling  
4. Media Download & Archival  
5. DNS & Subdomain Enumeration  
6. Phone Number OSINT  
7. Metadata Analysis  
8. Image Forensics & Steganography  
9. Document & File Analysis  
10. Network & IP Intelligence  
11. Crypto & Hash Tools  
12. Digital Forensics  
13. Geolocation & Mapping  
14. Dark Web & Anonymity  
15. OPSEC & Privacy Hardening  
16. Media & Screen Recording  
17. Data Analysis & Link Tools  
18. Browsers  

These categories are reflected both in directory layout and in the interactive navigator menu.

---

## Setup Workflow

The bootstrap script is not just a package installer. It is a multi-stage provisioning workflow. Based on the uploaded setup document, it includes sections such as:

### Pre-flight cleanup
Removes stale or broken repository entries that could interfere with package installation.

### Base system dependencies
Installs core packages such as:

- `curl`, `wget`, `git`, `unzip`
- `python3`, `python3-pip`, `python3-venv`, `pipx`
- build tools and package-management prerequisites
- utilities such as `jq`, `sqlite3`, `tmux`, `tree`, `ripgrep`, and others

### GNOME desktop configuration
Applies usability settings and dock behavior changes intended for a purpose-built workstation.

### Browser installation
Installs:

- Firefox ESR
- Brave
- Tor Browser launcher via Flatpak

### Category-by-category tool installation
Installs a broad set of tools from upstream sources and places them into the proper folders.

### Launcher creation
Builds `.desktop` launcher files for easy execution of many tools.

### Category README generation
Writes lightweight per-folder README files inside tool category directories.

### Firefox extension deployment
Configures Firefox ESR extensions through a policy-driven method and, where available, an imported Firefox profile template.

---

## Navigator Interface

The navigator script provides a terminal UI that acts as a front end for the installed toolkit.

### What it does

- displays category menus
- checks whether tools are present
- launches installed command-line tools directly
- launches Python-based tools inside their virtual environments
- returns the user to the menu when a process exits

### Why it matters
This makes the VM more practical for regular use. Instead of remembering every command or path, the user can launch tools from a structured menu.

### Example usage model

```bash
chmod +x navigation.sh
./navigation.sh
```

Once opened, the script presents numbered categories and lets the user drill into the relevant tool section.

---

## Browsers and Firefox Extensions

The setup script treats browser preparation as part of the investigation environment.

### Browsers installed

- **Firefox ESR** — primary OSINT browser
- **Brave** — privacy-focused Chromium-based browser
- **Tor Browser** — anonymity-oriented browsing path

### Firefox ESR extension set
The uploaded setup file shows an automated extension installation flow that includes entries such as:

- Firefox Multi-Account Containers
- uBlock Origin
- DownThemAll
- Bulk Media Downloader
- FireShot
- Nimbus Screenshot
- SingleFile
- Exif Viewer Classic
- User-Agent Switcher and Manager
- Image Search Options
- Search By Image
- Web Archives
- Copy Selected Links
- OneTab
- Stream Detector
- The m3u8 Stream Detector

This is useful for:

- preserving web pages
- reducing noise and ads
- separating sessions and identities
- screenshot capture and evidence collection
- metadata inspection
- reverse-image and archive workflows
- detecting downloadable web media streams

---

## Installation

### 1. Clone the repository
```bash
git clone <your-repo-url>
cd <your-repo-folder>
```

### 2. Make the scripts executable
```bash
chmod +x setup.sh
chmod +x navigation.sh
```

### 3. Run the bootstrap
```bash
./setup.sh
```

### 4. Launch the navigator when setup is complete
```bash
./navigation.sh
```

### Recommended usage
Run this inside a **fresh Debian 13 GNOME virtual machine** with a normal sudo-capable user account.

---

## How Tools Are Installed

This repository generally does **not** redistribute third-party tools directly. Instead, it installs from upstream using official or standard delivery methods.

### `apt`
Used for Debian-packaged software and core system dependencies.

### `flatpak`
Used for certain desktop applications and privacy-focused apps.

### `pipx`
Used for isolated Python CLI installs where appropriate.

### `git clone`
Used for repositories that are installed from source or run inside a project-local virtual environment.

### Upstream binary/archive download
Used for certain standalone tools or release artifacts.

This design reduces duplication and makes it clearer that each tool remains governed by its own upstream project and license.

---

## Outputs and Artifacts

After a successful run, the environment will typically include:

### Tool directories
Under:

```text
~/Tools/
```

With category subfolders such as:

```text
~/Tools/01-Social-Media
~/Tools/02-Email-Breach
~/Tools/03-Web-Recon
...
~/Tools/16-Media-Video
```

### Desktop launchers
Generated in category folders and copied into:

```text
~/.local/share/applications/
```

### Installation log
A timestamped log file such as:

```text
~/osint-bootstrap-YYYYMMDD-HHMMSS.log
```

### Category README files
Small helper README files written into category directories.

---

## Operational Notes

### Use a VM
This project is best suited for a dedicated virtual machine rather than a primary personal device.

### Expect some upstream variance
Because many tools come from outside package managers or external repositories, occasional upstream changes may break a particular install step.

### Re-runs are part of the model
The setup script includes logic for updating existing clones and handling optional components, so iterative runs are expected during development.

### Review the log file after installation
The script explicitly distinguishes between required failures and optional skipped steps, which helps diagnose what needs attention.

---

## Legal, Ethical, and Safety Notice

This repository is intended **only for educational, research, legitimate investigative, and defensive security purposes**.

By using this project, you agree that:

- you are solely responsible for how you use the script and installed tools
- you will comply with applicable laws, regulations, and ethical standards
- you will not use this project for unlawful surveillance, harassment, exploitation, or unauthorized access
- the author is not responsible for misuse, damages, legal consequences, or other outcomes arising from use of the repository

This software is provided **AS IS**, without warranty of any kind.

For the full language, see:

- `DISCLAIMER.txt`

---

## Third-Party Software and Attribution

This project installs and configures many third-party tools created by independent authors.

### Important points

- this repository does not claim ownership of those tools
- each tool remains subject to its own license and terms
- users are responsible for complying with upstream requirements
- inclusion of a tool does not imply endorsement by that tool’s authors

### Installation sources used by this repo

- Debian packages
- Flatpak
- `pipx`
- GitHub and other upstream repositories
- official release downloads

### Inspiration credit
This project credits the broader OSINT VM methodology and investigative workflow inspiration associated with **Michael Bazzell / IntelTechniques**, while also stating that the project is independent and not affiliated with or endorsed by IntelTechniques.

### Examples of upstream tools referenced in the notices
The third-party notices mention projects such as:

- Sherlock
- Maigret
- Holehe
- WhatsMyName
- Blackbird
- GHunt
- H8mail
- SpiderFoot
- Recon-ng
- theHarvester
- Photon
- Sublist3r
- Amass
- PhoneInfoga
- dnstwist
- EyeWitness
- ArchiveBox
- Gallery-DL
- Instaloader
- Volatility 3
- Binwalk
- Stegseek
- StegoVeritas
- Sherloq
- Nmap
- Masscan
- Wireshark
- YARA
- KeePassXC
- VeraCrypt
- Signal Desktop
- Cryptomator
- CyberChef
- OpenRefine
- Gephi

For details, see:

- `THIRD_PARTY_NOTICES.md`

---

## Troubleshooting

### A tool did not install
Check the generated bootstrap log and locate the failed step.

### A tool shows as missing in the navigator
The navigator checks whether a binary, directory, or file exists. If installation failed earlier, the navigator will reflect that.

### Firefox extensions did not appear
The setup flow initializes Firefox ESR, locates the profile, and uses policy-driven extension installation. Re-running setup or opening Firefox once manually may help finalize profile initialization if upstream behavior changes.

### A cloned repo exists but is outdated
The setup script is designed to `git pull --ff-only` existing clones when possible.

### A Python repo lacks dependencies
The script attempts automatic virtual-environment installs by checking common requirement file patterns. Some upstream projects may still need manual adjustment if their packaging changes.

---

## Roadmap Ideas

Potential future improvements for the repository:

- split monolithic setup into smaller install modules
- add install profiles such as `minimal`, `standard`, and `full`
- add post-install verification tests
- add export/import support for extension and browser state
- add optional reporting of installed tool versions
- generate a machine-readable manifest of installed components
- improve distro compatibility checks
- add safer rollback or uninstall helpers

---

## Contributing

Contributions that improve reliability, maintainability, or documentation are helpful, especially around:

- dependency fixes
- upstream URL changes
- broken package steps
- launcher improvements
- documentation quality
- safer install defaults
- Debian 13 testing and validation

When submitting changes:

1. keep the repo focused on lawful research and defensive use
2. preserve upstream attribution
3. avoid bundling third-party code unless licensing is clearly handled
4. document any new dependency source or browser extension added

---

## Credits

### Project author
Repository author / maintainer.

### Methodology inspiration
This project acknowledges inspiration from:

- **Michael Bazzell**
- **IntelTechniques**

while remaining independent and unaffiliated.

### Upstream developers
Credit also belongs to the maintainers of the many OSINT, privacy, forensic, browser, and analysis tools installed by this project.

---

## License and Notices

You should keep these files in the repository root:

- `README.md`
- `DISCLAIMER.txt`
- `THIRD_PARTY_NOTICES.md`
- `LICENSE` (if you choose a license for your own original code)

### Important distinction
Your repository may have a license for **your own script and documentation**, but that does **not** replace or override the licenses of installed third-party tools. Those remain under their own terms.

---

## Suggested Root Files

For a polished GitHub repo, the root should ideally contain:

```text
README.md
LICENSE
DISCLAIMER.txt
THIRD_PARTY_NOTICES.md
setup.sh
navigation.sh
```

Optional additions:

```text
CHANGELOG.md
CONTRIBUTING.md
SECURITY.md
screenshots/
```

---

## Example Short Description for GitHub

**OSINT + OPSEC VM Bootstrap for Debian 13 + GNOME — an automated setup script and tool navigator for building a structured research, investigation, and privacy-focused workstation.**

---

## Final Note

This repository is best understood as an **installer and organizer**, not a redistribution bundle. Its value comes from making a large, multi-source OSINT and OPSEC environment reproducible, structured, and easier to operate on a fresh Debian VM.
