# THIRD_PARTY_NOTICES.md

## Third-Party Software Notices

This repository installs, configures, organizes, or references third-party software developed and maintained by independent authors and organizations.

Unless explicitly stated otherwise:

- no claim of ownership is made over third-party software;
- no third-party component is relicensed by this repository;
- each third-party component remains subject to its own license, terms of use, and acceptable use policies; and
- inclusion of a third-party component does not imply endorsement by its authors, maintainers, or distributors.

In most cases, this repository functions as an automation/bootstrap project and does not directly redistribute the third-party software itself. Software may be installed through official package managers, upstream repositories, upstream release downloads, browser extension stores, or other official distribution channels.

## Methodology Credit

This project is an independent community repository inspired in part by OSINT workstation methodology and investigative workflow concepts associated with Michael Bazzell and IntelTechniques.

Michael Bazzell and IntelTechniques remain the owners of their own work, names, and materials. This repository is not affiliated with, endorsed by, or sponsored by IntelTechniques.

## Major Third-Party Tools

The following list identifies major upstream projects referenced or installed by this repository. It is intended as a practical notice and attribution record, not necessarily as an exhaustive inventory of every dependency, helper package, or transitive component.

### OSINT and Investigation Tools

| Tool | Upstream Project | Listed License |
|---|---|---|
| Sherlock | sherlock-project/sherlock | MIT |
| Maigret | soxoj/maigret | MIT |
| Holehe | megadose/holehe | GPL-3.0 |
| WhatsMyName | C3n7ral051nt4g3ncy/WhatsMyName | MIT |
| Blackbird | p1ngul1n0/blackbird | MIT |
| GHunt | mxrch/GHunt | GPL-3.0 |
| H8mail | khast3x/h8mail | GPL-3.0 |
| SpiderFoot | smicallef/spiderfoot | MIT |
| Recon-ng | lanmaster53/recon-ng | GPL-3.0 |
| theHarvester | laramies/theHarvester | GPL-2.0 |
| Photon | s0md3v/Photon | GPL-3.0 |
| Sublist3r | aboul3la/Sublist3r | GPL-2.0 |
| Amass | owasp-amass/amass | Apache 2.0 |
| PhoneInfoga | sundowndev/phoneinfoga | GPL-3.0 |
| dnstwist | elceef/dnstwist | Apache 2.0 |
| EyeWitness | ChrisTruncer/EyeWitness | MIT |
| ArchiveBox | ArchiveBox/ArchiveBox | MIT |
| Gallery-DL | mikf/gallery-dl | GPL-2.0 |
| Instaloader | instaloader/instaloader | MIT |

### Digital Forensics Tools

| Tool | Upstream Project | Listed License |
|---|---|---|
| Volatility 3 | volatilityfoundation/volatility3 | VSL (Volatility Software License) |
| Binwalk | ReFirmLabs/binwalk | MIT |
| Stegseek | RickdeJager/stegseek | GPL-2.0 |
| StegoVeritas | bannsec/stegoVeritas | MIT |
| Sherloq | GuidoBartoli/sherloq | GPL-3.0 |

### Network and Security Tools

| Tool | Upstream Project | Listed License |
|---|---|---|
| Nmap | nmap.org | Nmap Public Source License |
| Masscan | robertdavidgraham/masscan | AGPL-3.0 |
| Wireshark | wireshark.org | GPL-2.0 |
| YARA | VirusTotal/yara | Apache 2.0 |

### Privacy and Security Utilities

| Tool | Upstream Project | Listed License |
|---|---|---|
| KeePassXC | keepassxreboot/keepassxc | GPL-2.0 |
| VeraCrypt | veracrypt/VeraCrypt | Apache 2.0 |
| Signal Desktop | signalapp/Signal-Desktop | AGPL-3.0 |
| Cryptomator | cryptomator/cryptomator | GPL-3.0 |

### Data Analysis Tools

| Tool | Upstream Project | Listed License |
|---|---|---|
| CyberChef | gchq/CyberChef | Apache 2.0 |
| OpenRefine | OpenRefine/OpenRefine | BSD |
| Gephi | gephi/gephi | CDDL / GPL dual license |

## Browser Extensions

This repository may install or reference browser extensions obtained from official browser extension distribution channels such as Mozilla Add-ons.

Examples referenced in the project materials include:

- uBlock Origin
- Firefox Multi-Account Containers
- SingleFile
- DownThemAll
- FireShot
- Web Archives
- Image Search Options
- Stream Detector

Each browser extension remains subject to its own listing terms, publisher conditions, and license. The authoritative source for those terms is the official extension listing and the publisher’s repository or documentation.

## Package Sources and Distribution Channels

This repository may install or reference software through channels such as:

- Debian or other Linux package repositories
- Flatpak repositories
- Python package tooling including pipx and isolated virtual environments
- direct upstream Git repositories
- direct upstream release downloads
- official browser extension stores

License terms for software obtained through those channels are determined by the original maintainers and distributors of each component.

For Debian-packaged software, package-specific copyright and licensing information is commonly available on an installed system under:

```text
/usr/share/doc/<package>/copyright
```

For Python packages, Flatpaks, browser extensions, and upstream Git repositories, the authoritative license source remains the upstream project’s repository, package metadata, or official documentation.

## Scope and Completeness

This notice file is intended to identify major upstream projects and provide a practical attribution record for public repository publication.

It may not be a complete inventory of:

- every Debian package installed during setup;
- every Python dependency installed transitively;
- every Flatpak runtime or dependency;
- every browser extension dependency;
- every helper script, shared library, or package-manager dependency.

Where additional dependencies are installed by package managers or upstream project installers, those components remain governed by their own notices and licenses.

## Redistribution Notice

If this repository contains only original scripts, documentation, configuration, and commands that fetch third-party software from official upstream sources, the compliance burden is substantially simpler.

If third-party binaries, copied source trees, packaged browser extensions, proprietary installers, or modified upstream components are redistributed directly, additional obligations may apply depending on the license of each component.

Particular care is required for software distributed under copyleft, network copyleft, dual-license, store-specific, or custom-license terms.

## No Endorsement

Reference to any third-party project, company, author, maintainer, or distributor is provided for attribution and notice purposes only.

No endorsement, sponsorship, affiliation, or certification is claimed or implied unless explicitly stated by the relevant rights holder.

## Related Repository Files

This file is intended to be read alongside:

- `LICENSE.md` or `LICENSE`
- `LICENSES.md`
- `DISCLAIMER.md`
- `README.md`

## Final Notice

This document is an attribution and notice file for repository publication. It does not replace the actual license text of any third-party project, package, browser extension, or dependency.

The definitive licensing terms for each third-party component remain the official license and notices distributed by that component’s maintainers.
