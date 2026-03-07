# LICENSES.md

## Repository Licensing and Third-Party Notices

This document explains:

1. the license that applies to this repository’s **original code and documentation**;
2. the **third-party tools, frameworks, packages, and browser extensions** referenced or installed by the project; and
3. the **credits, attribution, and compliance boundaries** users should understand before using, modifying, or redistributing this repository.

---

## 1. Your Repository’s Own License

The original code, launcher logic, automation flow, folder organization, written documentation, and repo-specific configuration authored for this project should be licensed under the license you chose for the repository’s main `LICENSE` file.

**Recommended interpretation:**
- Your `LICENSE` file applies **only** to the material you wrote for this repository.
- It does **not** relicense third-party tools installed by the script.
- It does **not** grant rights beyond those already granted by each upstream tool’s own license.

### Suggested project notice

You may keep the following notice in your repository:

> Copyright (c) 2026 Shiven Joshi
>
> Except where otherwise noted, the original source code and documentation in this repository are licensed under the terms of the repository’s main `LICENSE` file.
>
> This repository installs, configures, and organizes third-party software. Those third-party components remain the property of their respective authors and are governed by their own licenses and terms.

### Important boundary

This repository is primarily an **automation/bootstrap project**. In most cases, it does **not** redistribute the third-party tools themselves; instead, it installs them through official package managers, upstream repositories, or direct upstream release downloads. The uploaded notices file describes that model explicitly, including `apt`, `flatpak`, `pipx`, `git clone`, and official upstream release downloads. fileciteturn3file2L3-L20

---

## 2. Compliance Model for This Repository

Based on the uploaded notice file, this project is best described as:

- an automation and bootstrap script for publicly available OSINT, security, and investigative tools; and
- a project that generally **does not directly redistribute** most upstream tools. fileciteturn3file2L3-L20

That matters because your compliance obligations are mainly:

- preserve attribution;
- avoid implying ownership of third-party tools;
- keep their license notices intact when redistributing copies of those tools;
- follow copyleft obligations if you ever package, modify, or redistribute GPL/AGPL-covered components yourself; and
- make users aware that Debian packages and Firefox add-ons have their own licensing terms. fileciteturn3file7L66-L119

### Practical rule

If your repo only contains **your scripts and docs**, plus instructions that fetch tools from upstream, your main obligations are:

- include a repo license for your own work;
- include a third-party notices file;
- include attribution/credit where appropriate;
- avoid bundling third-party binaries unless you are prepared to satisfy their redistribution terms.

---

## 3. Credit / Inspiration Notice

The uploaded notice file includes a methodology credit to **Michael Bazzell / IntelTechniques** and states that this project was inspired by the OSINT VM methodology and investigative workflows developed by them, while also making clear that the project is independent and not affiliated with or endorsed by IntelTechniques. fileciteturn3file2L22-L31

### Recommended credit section

You can keep a section like this in the repo:

> This project was inspired by the OSINT VM methodology and investigative workflows developed by Michael Bazzell and IntelTechniques.
>
> Michael Bazzell / IntelTechniques remain the owners of their own work, brand, and materials.
>
> This repository is an independent community project and is **not affiliated with, endorsed by, or sponsored by** IntelTechniques.

This is the right kind of credit because it acknowledges influence without claiming affiliation. fileciteturn3file2L22-L31

---

## 4. Third-Party Software Notice

The uploaded notice file already states the correct overarching position:

- third-party software remains the property of its respective authors;
- users are responsible for complying with each project’s license and terms; and
- inclusion does not imply endorsement. fileciteturn3file2L18-L20 fileciteturn3file7L115-L119

### Recommended master notice

> This project installs, configures, or references third-party software developed and maintained by independent authors.
>
> Unless explicitly stated otherwise, this repository does not claim ownership of those tools and does not relicense them.
>
> Each third-party component is subject to its own license, terms of use, and acceptable use policies.
>
> Users are solely responsible for reviewing and complying with the license and usage conditions of every third-party component they install or use.

---

## 5. Major Third-Party Tools and Licenses

Below is the consolidated list from the uploaded **Third-Party Software Notices** file.

### OSINT and Investigation Tools

| Tool | Upstream | Listed License |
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

These tool names and licenses are listed in the uploaded third-party notices file. fileciteturn3file2L32-L133

### Digital Forensics Tools

| Tool | Upstream | Listed License |
|---|---|---|
| Volatility 3 | volatilityfoundation/volatility3 | VSL (Volatility Software License) |
| Binwalk | ReFirmLabs/binwalk | MIT |
| Stegseek | RickdeJager/stegseek | GPL-2.0 |
| StegoVeritas | bannsec/stegoVeritas | MIT |
| Sherloq | GuidoBartoli/sherloq | GPL-3.0 |

These licenses are also listed in the uploaded notices file. fileciteturn3file2L134-L159

### Network and Security Tools

| Tool | Upstream | Listed License |
|---|---|---|
| Nmap | nmap.org | Nmap Public Source License |
| Masscan | robertdavidgraham/masscan | AGPL-3.0 |
| Wireshark | wireshark.org | GPL-2.0 |
| YARA | VirusTotal/yara | Apache 2.0 |

Listed in the uploaded notices file. fileciteturn3file7L5-L26

### Privacy and Security Utilities

| Tool | Upstream | Listed License |
|---|---|---|
| KeePassXC | keepassxreboot/keepassxc | GPL-2.0 |
| VeraCrypt | veracrypt/VeraCrypt | Apache 2.0 |
| Signal Desktop | signalapp/Signal-Desktop | AGPL-3.0 |
| Cryptomator | cryptomator/cryptomator | GPL-3.0 |

Listed in the uploaded notices file. fileciteturn3file7L27-L48

### Data Analysis Tools

| Tool | Upstream | Listed License |
|---|---|---|
| CyberChef | gchq/CyberChef | Apache 2.0 |
| OpenRefine | OpenRefine/OpenRefine | BSD |
| Gephi | gephi/gephi | CDDL / GPL dual license |

Listed in the uploaded notices file. fileciteturn3file7L49-L65

---

## 6. Additional Tools and Categories Referenced by the Project

The tool navigator and setup workflow show that the repository covers a much broader OSINT/OPSEC workstation layout, including 18 categories such as social OSINT, email/breach, web recon, DNS/subdomains, phone OSINT, metadata, image forensics, documents, network intelligence, crypto, digital forensics, geolocation, dark web, OPSEC/privacy, media recording, data analysis/link tools, and browsers. fileciteturn3file12L1-L10

The navigation script also references tools such as GeoSpy, Google Earth Pro, QGIS, GDAL, Tor Browser, torsocks, proxychains, Volatility 3, Wireshark, tshark, YARA, Autopsy, SleuthKit, SpiderFoot, Recon-ng, sn0int, netdiscover, traceroute, and others. fileciteturn3file10L1-L17 fileciteturn3file11L1-L31 fileciteturn3file13L1-L19

### Important note about completeness

The uploaded third-party notices file is a **major-upstream-tools** list, not necessarily an exhaustive inventory of every package or helper installed by the setup script. It also states that many tools are installed via Debian repositories under varying licenses, with package-specific copyright details available on the installed system at `/usr/share/doc/<package>/copyright`. fileciteturn3file7L92-L113

So for legal clarity, your `LICENSES.md` should state:

> This file lists the major upstream projects explicitly documented by the repository. It may not be a complete inventory of every Debian package, Python package, Flatpak, browser extension, or dependency installed transitively during setup.
>
> For package-level licensing after installation, consult the package metadata on the host system and the upstream repositories for each project.

---

## 7. Browser Extensions

The uploaded third-party notices file states that several Firefox extensions are installed directly from Mozilla Add-ons and that each extension remains licensed under its respective author’s license as defined in the Mozilla Add-ons repository. Examples named in the notice file include:

- uBlock Origin
- Firefox Multi-Account Containers
- SingleFile
- DownThemAll
- FireShot
- Web Archives
- Image Search Options
- Stream Detector fileciteturn3file7L66-L91

### Recommended notice for extensions

> Firefox extensions installed by this project are obtained from Mozilla Add-ons or other official upstream sources.
>
> Each extension remains subject to its own listing terms, license, and publisher conditions.
>
> Users should review the Mozilla Add-ons page for each extension before redistribution, modification, or commercial packaging.

---

## 8. Debian, APT, Flatpak, pipx, and Other Package Sources

Your notice file explains that the project installs software using official package managers and upstream release channels including `apt`, `flatpak`, `pipx`, `git clone`, and official release downloads. fileciteturn3file2L5-L17

The setup script also confirms that many dependencies are pulled from Debian package repositories and Python packaging workflows. For example, the bootstrap installs `curl`, `wget`, `git`, `python3`, `python3-venv`, `pipx`, `flatpak`, and many other packages via APT, and uses venv/pip installs and git cloning for additional tools. fileciteturn3file6L23-L49 fileciteturn3file3L10-L33

### Recommended notice for package sources

> This repository may install software through Debian package repositories, Python package tooling, Flatpak, GitHub release downloads, or direct upstream Git repositories.
>
> License terms for those packages are determined by their original maintainers and distributors.
>
> Debian package copyright files, upstream repository LICENSE files, and official package metadata remain the authoritative source for those components.

---

## 9. Redistribution Warning

This is one of the most important parts.

If you keep your repository limited to:

- your own scripts;
- your own docs;
- configuration templates;
- launchers; and
- references or commands that fetch software from upstream,

then your legal burden is much simpler.

If, however, you ever start bundling:

- prebuilt third-party binaries,
- copied upstream source trees,
- browser extension packages,
- patched versions of GPL/AGPL tools,
- proprietary installers, or
- repackaged release archives,

then this `LICENSES.md` alone will **not** be enough. You would need to satisfy each tool’s redistribution requirements separately.

That is especially important for:

- GPL / AGPL tools,
- dual-licensed projects,
- software with custom licenses,
- browser extensions with separate store/listing terms,
- Debian-packaged material that carries extra copyright notices.

---

## 10. Disclaimer / Acceptable Use Tie-In

The uploaded disclaimer file says the project is for educational, research, and legitimate investigative purposes only; that the author does not condone illegal or malicious activity; that users are solely responsible for use and compliance; and that third-party tools remain subject to their own license, terms, and acceptable use policies. fileciteturn3file4L4-L38

### Recommended cross-reference

You should keep this sentence in `LICENSES.md`:

> See `DISCLAIMER.md` or `DISCLAIMER.txt` for the project’s legal-use, liability, and no-warranty disclaimer.

That helps separate:

- **license scope** from
- **acceptable-use / liability language**.

---

## 11. Suggested File Structure for the Repository

For a clean GitHub repo, this is a good legal-doc layout:

```text
/LICENSE
/LICENSES.md
/THIRD_PARTY_NOTICES.md
/DISCLAIMER.md
/README.md
```

### Role of each file

- `LICENSE` → your repo’s own license for your original work
- `LICENSES.md` → human-readable licensing overview and compliance guidance
- `THIRD_PARTY_NOTICES.md` → direct upstream credits / notices / reference list
- `DISCLAIMER.md` → acceptable-use, no-liability, no-warranty statement
- `README.md` → operational overview and installation instructions

---

## 12. Suggested Attribution Block for the Bottom of This File

You can paste this at the end of the repo file if you want a polished version:

> ### Attribution
>
> This repository is an independent OSINT/OPSEC workstation bootstrap and launcher project.
>
> It includes original automation logic, documentation, and environment-setup code authored for this repository, along with installation and integration support for third-party open-source tools.
>
> Third-party software remains the property of its respective authors and is governed by its own licenses and terms.
>
> Inspiration for the methodology and workflow organization is credited to Michael Bazzell and IntelTechniques. This repository is independent and is not affiliated with or endorsed by IntelTechniques or any third-party software author referenced herein.

---

## 13. Maintainer Notes

To keep the repo legally cleaner over time:

- do not commit third-party binaries unless necessary;
- do not copy large amounts of upstream code into your own repo;
- keep `THIRD_PARTY_NOTICES.md` updated when you add or remove major tools;
- add direct upstream links for anything substantial you install;
- note when a tool is fetched from Debian vs GitHub vs Flatpak vs Mozilla Add-ons;
- re-check licenses before public release if the tool list changes materially.

---

## 14. Final Notice

This `LICENSES.md` is an organizational and attribution document. It is **not legal advice** and does not replace the actual license text of any upstream project. The definitive terms for each third-party component remain the official license and notices distributed by that component’s maintainers.
