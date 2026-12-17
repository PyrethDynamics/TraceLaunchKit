# Changelog

All notable changes to TraceLaunchKit are documented here.

## v12.0.0 — 2026-12-17

A full maintenance update after ~9 months without changes. Every tool, download URL, package name, and browser add-on was re-checked against its upstream source and tested on Debian 13 (trixie) with its current Python 3.13 and Firefox ESR 153.

### Fixed — things that were broken in v11

- **Failures were reported as "ok".** Bash ignores `set -e` inside functions called from an `if`, so multi-command steps (virtual-env installs, Firefox setup, downloads) could fail and still print `✓ ok`; `safe_pipx` also ended in `|| true`. Steps now run in an isolated subshell with error checking active, and the log names the exact failing command.
- **Firefox extensions:** 9 of the 16 add-on IDs in the policy were wrong (Bulk Media Downloader, FireShot, Nimbus Screenshot, Exif Viewer, Image Search Options, Web Archives, Copy Selected Links, OneTab, Stream Detector), so those add-ons could never install. All IDs are now verified against addons.mozilla.org, and all 14 remaining add-ons were confirmed to install and run on Firefox ESR 153. "The m3u8 Stream Detector" was removed because it no longer exists on AMO. Bulk Media Downloader was removed because its only release (2017) carries a legacy signature that Firefox now rejects ("install rejected due to the package not including a strong cryptographic signature").
- **Firefox policy location:** Firefox ESR on Debian reads `/etc/firefox/policies/`, not `/etc/firefox-esr/policies/`. The policy is now written to `/etc/firefox/policies/` and Firefox's `distribution/` folder, and the stale v11 copy is removed.
- **Firefox profile not found:** Firefox ESR 153 stores profiles in `~/.config/mozilla/firefox` (XDG). The profile step now checks both locations.
- **Toolbar pinning** used an obsolete `xulstore.json` hack and blanked `browser.uiCustomization.state`; it now uses the policy's `default_area: navbar`. `user.js` is updated in place instead of being appended to on every run.
- **theHarvester** now requires Python 3.14 → installed with `uv` (`theHarvester` command).
- **SpiderFoot** could not install on Python 3.13 (its constraint hack contradicted its own `lxml<5` pin, and `cryptography<4` has no 3.13 build) → Python 3.11 venv via `uv`.
- **Sherloq** pins Python 3.11 libraries (TensorFlow 2.16, pandas 1.5) and moved its entry point to `sherloq.py` → Python 3.11 venv via `uv`.
- **EyeWitness** moved to `RedSiege/EyeWitness` and dropped `Python/setup/setup.sh` → installed with pipx plus Debian's Chromium/ChromeDriver.
- **Stegseek:** v11 tried releases `v0.6.2` / `v0.6.1`, which never existed, then a source build without `cmake` → uses the real `v0.6` package (verified on trixie), with a working source-build fallback.
- **Mr.Holmes** has no `mr.holmes.sh`; it now gets a venv and runs `MrHolmes.py`. Its interactive installer used to be the only thing that wrote `Configuration/Configuration.ini` (without it Mr.Holmes crashes at start-up); setup now writes the installer's default settings, keeping any existing ones.
- **Osintgram** became a local web app (FastAPI) → launched with uvicorn on `127.0.0.1:8000`.
- **GeoSpy** was renamed **GeoIntel** and published on PyPI (`geointel`).
- **Telepathy**, **WhatsMyName-Python** and **Carbon14** are now proper packages → installed with pipx. Telepathy pins an old `httpx` that imports the `cgi` module removed in Python 3.13; the `legacy-cgi` drop-in is injected so it starts.
- **Dash to Dock** was built from upstream `master` (targets newer GNOME than trixie's 48) and never enabled → Debian's `gnome-shell-extension-dashtodock`, enabled automatically. The mystery extension `2087` is Desktop Icons NG → Debian package `gnome-shell-extension-desktop-icons-ng`.
- **h8mail** config was generated in whatever directory the script happened to be in and then edited in `$HOME`.
- **sn0int**'s key was dropped into `/etc/apt/trusted.gpg.d` (trusted for *all* repositories). It now uses a `signed-by` keyring scoped to its repo.
- **rkhunter:** Debian disables its web updates (`WEB_CMD=/bin/false`), so the `rkhunter --update` step could never succeed. It now records a file-properties baseline (`rkhunter --propupd`) after all packages are installed.
- **Signal / Brave** apt entries migrated to the vendors' current deb822 `.sources` files; Signal is skipped on non-amd64 (no build exists).
- **Hostname change** left `/etc/hosts` stale, making `sudo` print "unable to resolve host".
- **Flatpak installs** could stop at a password dialog → system-wide, non-interactive.
- **apt** could prompt for configuration (it ran under `sudo`, which dropped `DEBIAN_FRONTEND`) and failed when the dpkg lock was busy on a fresh VM → non-interactive with a 10-minute lock wait.
- `dnsutils` is only a virtual package on trixie → `bind9-dnsutils`. Added the missing `file` and `cmake` dependencies.
- Navigator checks for ClamAV, csvkit, Miller, Brave, OBS and other Flatpak apps always showed ✗; launch commands for Mr.Holmes, OSINT-SPY, Sherloq, theHarvester, Amass and Recon-ng pointed at files that do not exist. When a tool exited with an error, the menu also reported "Tool not found".
- `setup.sh` changed the user's global git `credential.helper`; it no longer touches `~/.gitconfig`.
- `DISCLAIMER.md` contained leftover citation markers and referenced files that do not exist.
- `THIRD_PARTY_NOTICES.md` listed wrong licenses for GHunt (AGPL-3.0) and H8mail (BSD).

### Removed — discontinued upstream

- `twayback` (no longer published on PyPI)
- `ntscraper` (depends on Nitter, which shut down; it was also never exposed in the navigator)
- `OSINT-SPY` (unmaintained since 2020, pinned 2019 libraries; its Clearbit API was discontinued)
- `gnome-extensions-cli` (replaced by Debian extension packages)

### Changed

- Versions of Amass, geckodriver, Subfinder/dnsx/httpx, PhoneInfoga and VeraCrypt are resolved from upstream Git tags at run time, with pinned fallbacks. VeraCrypt now uses the Debian 13 package. Recon-ng and Sublist3r come from Debian, Volatility 3 from PyPI.
- Amass and PhoneInfoga install to `/usr/local/bin`; RipMe to `~/Downloads/Programs/ripme/`; Carbon14 moved from the email category to web recon.
- `tesseract-ocr-all` (several GB of language packs) is now optional; English OCR is always installed.
- IntelTechniques Firefox profile template is now opt-in (`TLK_FF_TEMPLATE=1`) and copies only preferences/containers/bookmarks — copying its lock files, cookies and macOS version stamps could corrupt a Linux profile.
- GNOME app folders are merged with the user's existing folders instead of replacing them, and dock favourites only list apps that actually exist.
- Branding updated to **TraceLaunchKit by Pyreth Dynamics**; copyright and repository links point to Pyreth Dynamics.

### Added

- `lib/tlk-common.sh`: one tool catalog shared by the setup script and the navigator (detection, launch command, category, desktop file).
- `tlk` command: the navigator installed to `~/.local/bin`, with `--status`, `--missing`, `--list` and `--run <id>`.
- Desktop launchers `tlk-<id>.desktop` for every installed tool, plus a "TraceLaunchKit Navigator" launcher. CLI tools open with their help text and a ready shell instead of a terminal that closes immediately.
- `setup.sh --list`, `--only`, `--skip`, `--help`, `--version`; `TLK_HOSTNAME`, `TLK_FF_TEMPLATE`, `TLK_TOOLS_DIR` and `GITHUB_TOKEN` options.
- Pre-flight checks: refuses to run as root, warns on non-Debian-13 systems, checks connectivity and free disk space, comments out the installer's `cdrom:` apt source.
- New tools: hashcat and John the Ripper (the menu already advertised hashcat), `uv`, Chromium/ChromeDriver/Xvfb for EyeWitness, `tshark`.
- Generated category READMEs now list each tool, its install status and the exact command to run it.
- A `tlk --status` report is appended to the setup log; the script exits non-zero when a required step failed.

## v11 — 2026-03

Initial public release (OSINT + OPSEC VM Bootstrap v11 with Tool Navigator).
