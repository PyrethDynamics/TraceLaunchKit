# TraceLaunchKit Beginner Setup Guide

This guide walks you through:

1. Downloading Debian
2. Creating a Debian Linux virtual machine in VirtualBox
3. Installing Debian with GNOME
4. Updating the VM
5. Cloning and setting up the `TraceLaunchKit` GitHub repository
6. Running the toolkit and checking the results

Commands are shown one per block so you can copy them one at a time.

---

## What You Are Setting Up

`TraceLaunchKit` (by Pyreth Dynamics) is a Debian 13 + GNOME bootstrap project that installs, configures, and organizes a large OSINT, digital investigation, privacy, and defensive security toolkit into a structured workstation. The repository is designed for a fresh Debian 13 GNOME environment and is best used inside a dedicated VM.

Repository:

- https://github.com/PyrethDynamics/TraceLaunchKit

---

## Before You Start

You need:

- A Windows, macOS, or Linux computer with enough free disk space
- A stable internet connection
- Oracle VirtualBox installed on your host machine
- The Debian ISO installer
- At least **8 GB RAM on the host computer** (16 GB is more comfortable)
- At least **80 GB free disk space** (the toolkit itself needs about 25–30 GB inside the VM)

### Recommended VM specs for TraceLaunchKit

These settings are not the absolute minimum, but they are a good beginner-friendly target:

- **OS type:** Debian (64-bit)
- **RAM:** 8192 MB recommended, 4096 MB minimum
- **CPU cores:** 4 recommended, 2 minimum
- **Video memory:** 128 MB
- **Storage:** 80 GB dynamically allocated VDI
- **Network:** NAT is fine for most users

If your computer is weaker, reduce RAM to 4096 MB and CPU cores to 2.

---

## Part 1: Download Debian

### 1. Download the Debian installer

Go to Debian's official download page:

- https://www.debian.org/download

For most people, the correct file is the **64-bit PC (amd64) netinst ISO** of Debian 13 "trixie" (a file named like `debian-13.x.x-amd64-netinst.iso`).

If your computer is an Apple Silicon Mac (M1/M2/M3/M4), use the **arm64** ISO and UTM or VirtualBox 7.1+ instead; TraceLaunchKit runs on arm64, but a few amd64-only tools (Signal Desktop, Google Earth Pro, the stegseek package) are skipped or built from source.

Why use the netinst ISO?

- It is the standard Debian installer for most modern PCs
- It downloads packages during installation
- It is a good fit for a VM with internet access

### 2. Save the ISO somewhere easy to find

Examples:

- `Downloads`
- `Desktop`
- a folder called `ISOs`

Do **not** unzip the ISO. Leave it as a `.iso` file.

---

## Part 2: Install VirtualBox

If VirtualBox is not already installed, get it from the official site:

- https://www.virtualbox.org/wiki/Downloads

Install it normally for your operating system.

### Optional: Extension Pack

You do **not** need the Extension Pack just to install Debian and run TraceLaunchKit. For a beginner setup, you can skip it.

---

## Part 3: Create the Debian VM in VirtualBox

### 1. Open VirtualBox

Launch VirtualBox and click **New**.

### 2. Name the VM

Use a name such as:

```text
Debian-TraceLaunchKit
```

### 3. Choose the ISO

When VirtualBox asks for an ISO image:

- Browse to the Debian `.iso` file you downloaded
- Select it

### 4. Set the operating system

Use:

- **Type:** Linux
- **Version:** Debian (64-bit)

### 5. Skip Unattended Installation

VirtualBox 7 offers an **Unattended Installation** with a username/password form. Tick **Skip Unattended Installation** (or leave the form unused) and install Debian yourself in Part 5.

Why: the unattended Debian install can leave your user **without `sudo` rights** and may not install GNOME the way TraceLaunchKit expects. Installing manually takes ten extra minutes and avoids both problems.

### 6. Allocate memory and processors

Suggested:

- **Base Memory:** 8192 MB
- **Processors:** 4

If your host computer cannot handle that, use:

- **Base Memory:** 4096 MB
- **Processors:** 2

### 7. Create the virtual hard disk

Suggested:

- **Disk size:** 80 GB
- **Disk type:** VDI
- **Storage mode:** Dynamically allocated

### 8. Finish creation

Click **Finish**.

---

## Part 4: Adjust VM Settings Before First Boot

Before starting the VM, click the VM and then **Settings**.

### System

- Make sure EFI is **off** unless you specifically want it on
- Boot order can stay default

### Display

- Set **Video Memory** to **128 MB**

### Storage

- Confirm the Debian ISO is attached

### Network

- Adapter 1 should usually be **Enabled**
- **Attached to:** NAT

NAT is the easiest option for most users.

### Shared Clipboard and Drag'n'Drop

Optional:

- Shared Clipboard: **Bidirectional**
- Drag'n'Drop: **Bidirectional**

These can make it easier to move commands and text between host and VM.

---

## Part 5: Install Debian with GNOME

Start the VM.

If you see multiple install choices, select the normal graphical installer.

### During Debian installation

Use these general choices:

#### Language, region, keyboard

Pick your preferred settings.

#### Hostname

Example:

```text
tracelaunchkit-vm
```

#### Domain name

You can usually leave this blank.

#### Root account

If Debian asks about the root account separately, the safe beginner choice is either:

- set one and remember it, or
- follow the installer's default modern flow and use your normal user with `sudo`

Your normal user account matters most for this guide.

#### User account

Create your normal desktop account.

Example:

```text
Full name: Your Name
Username: analyst
```

#### Partitioning

For a beginner VM setup, choose:

- **Guided - use entire disk**

Since this is a virtual disk, that is the easiest option.

#### Software selection

This part matters a lot.

Make sure Debian installs:

- **GNOME desktop environment**
- **standard system utilities**
- **SSH server** is optional

The repository is tuned for **Debian 13 + GNOME**, so GNOME should be installed.

### Finish the install

When Debian finishes:

- let it reboot
- if prompted, remove the installation ISO or just let VirtualBox handle it automatically
- log into your new Debian desktop

---

## Part 6: First Boot Tasks Inside Debian

Open a terminal after logging in.

### 1. Make sure your user can use sudo

Run:

```bash
sudo -v
```

If it asks for your password and returns without an error, you are fine. If it says your user **is not in the sudoers file**, fix it once as root:

```bash
su -
```

```bash
apt install -y sudo && usermod -aG sudo analyst
```

(replace `analyst` with your username), then type `exit`, **log out and log back in**, and run `sudo -v` again.

### 2. Update package lists and install basics

Run:

```bash
sudo apt update
sudo apt full-upgrade -y
sudo apt install -y git curl wget
```

Then reboot once:

```bash
sudo reboot
```

After reboot, log back in.

---

## Part 7: Optional but Helpful - Install VirtualBox Guest Additions

This step is optional, but it can improve:

- screen resizing
- clipboard sharing
- mouse integration
- general VM usability

### 1. Install dependencies

```bash
sudo apt update
sudo apt install -y build-essential dkms linux-headers-$(uname -r)
```

### 2. Insert Guest Additions CD image

In the VirtualBox menu at the top of the VM window:

```text
Devices -> Insert Guest Additions CD Image...
```

### 3. Run the installer

If the disk auto-opens, use it. Otherwise run:

```bash
sudo mkdir -p /mnt/cdrom
sudo mount /dev/cdrom /mnt/cdrom
sudo sh /mnt/cdrom/VBoxLinuxAdditions.run
```

### 4. Reboot

```bash
sudo reboot
```

If Guest Additions gives you trouble, skip it and continue. It is not required for TraceLaunchKit.

---

## Part 8: Clone the TraceLaunchKit Repository

Open a terminal in Debian and run:

```bash
git clone https://github.com/PyrethDynamics/TraceLaunchKit.git
cd TraceLaunchKit
```

To confirm the files are there:

```bash
ls
```

You should see files including:

- `README.md`
- `setup.sh`
- `navigation.sh`

---

## Part 9: Make the Scripts Executable

Run:

```bash
chmod +x setup.sh
chmod +x navigation.sh
```

You can verify with:

```bash
ls -l setup.sh navigation.sh
```

---

## Part 10: Run TraceLaunchKit Setup

The repository's README says to run the setup script like this:

```bash
./setup.sh
```

Run it now:

```bash
./setup.sh
```

### Important notes

- Run it as your **normal user**, not with `sudo ./setup.sh`. It asks for your password once and uses `sudo` internally. (Running it as root is refused.)
- Run it from the **Terminal app inside the GNOME desktop**, not over SSH, so it can also configure the dock and app folders.
- You can see all the steps it will run with `./setup.sh --list`, and re-run only some of them later, for example `./setup.sh --only 11`.

### What the script does

According to the repository documentation, the setup process can:

- update the system
- install core dependencies
- configure GNOME settings
- install Firefox ESR (with OSINT extensions), Brave, and Tor Browser
- install about 120 OSINT, privacy, and forensic tools
- create app launchers and GNOME app folders
- organize tools under `~/Tools`
- install the `tlk` tool navigator
- generate logs for troubleshooting

At the end it prints a summary: `✓ ok` steps worked, `⚠ skipped` steps are optional extras that were not installed, and `✗ FAILED` steps are required ones that need attention (see Part 14). When it finishes, **reboot** the VM.

### How long it may take

The repository notes that setup may take roughly **30 minutes to 2 hours** depending on internet speed and machine performance.

Do not panic if it looks busy for a while.

---

## Part 11: Run the Tool Navigator

After the reboot, open a terminal and start the navigator:

```bash
tlk
```

(From the repository folder, `./navigation.sh` does the same.)

This opens the menu: pick a category number, then a tool number. Command-line tools show their help and give you a shell to use them in — type `exit` to go back to the menu.

Useful extras:

```bash
tlk --status
```

shows every tool with ✓ (installed) or ✗ (missing).

You can also open tools without a terminal: press the **Super** (Windows) key, and you will find a folder per category in the app grid, plus a **TraceLaunchKit Navigator** app.

---

## Part 12: Where the Installed Files Go

After a successful run, the repository documentation says you should typically find:

### Tool folders

```text
~/Tools/
```

With category folders inside it.

### Desktop launchers

```text
~/.local/share/applications/tlk-*.desktop
```

### The `tlk` command

```text
~/.local/bin/tlk
```

### Installation log

A log file similar to:

```text
~/osint-bootstrap-YYYYMMDD-HHMMSS.log
```

That log is one of the first places to check if something fails.

---

## Part 13: Basic Verification Checklist

Use this checklist after setup:

### Check Debian version

```bash
cat /etc/os-release
```

You want to confirm you are on Debian.

### Check the repo folder

```bash
cd ~/TraceLaunchKit
ls
```

### Check the tool directory

```bash
ls ~/Tools
```

### Check the applications folder

```bash
ls ~/.local/share/applications
```

### Check the log file

```bash
ls ~/*.log
```

Or more specifically:

```bash
ls ~/osint-bootstrap-*.log
```

---

## Part 14: Troubleshooting

### Problem: `git: command not found`

Fix:

```bash
sudo apt update
sudo apt install -y git
```

### Problem: `Permission denied` when running the scripts

Fix:

```bash
chmod +x setup.sh
chmod +x navigation.sh
```

### Problem: Some steps show ✗ FAILED

Check the generated log file:

```bash
ls ~/osint-bootstrap-*.log
```

Then open the newest one:

```bash
nano ~/osint-bootstrap-YYYYMMDD-HHMMSS.log
```

Or use:

```bash
less ~/osint-bootstrap-YYYYMMDD-HHMMSS.log
```

Search for the step name (press `/` in `less` and type it). Each step starts with a `──── step: name ────` line and a failure says which command failed. Often the cause is a temporary network problem: re-run just that section, for example:

```bash
./setup.sh --only 11
```

### Problem: `tlk: command not found`

Log out and back in (or reboot) so your `PATH` includes `~/.local/bin`. Until then you can run:

```bash
~/.local/bin/tlk
```

### Problem: `... is not in the sudoers file`

See Part 6, step 1.

### Problem: Debian feels slow

Possible fixes:

- increase VM RAM
- increase CPU cores
- enable Guest Additions
- close heavy apps on the host machine

### Problem: Screen is too small

Try Guest Additions, then reboot.

### Problem: No internet inside the VM

Check VirtualBox settings:

- VM powered off
- Settings -> Network
- Adapter 1 enabled
- Attached to NAT

---

## Part 15: Recommended Workflow for Beginners

A safe beginner routine is:

1. Start the VM
2. Log in to Debian
3. Open Terminal
4. Go to the repo folder:

```bash
cd ~/TraceLaunchKit
```

5. Update the repo later when needed:

```bash
git pull
```

6. Re-run setup if the project changes:

```bash
./setup.sh
```

7. Launch the navigator:

```bash
tlk
```

---

## Part 16: Safety and Usage Notes

This repository is meant for educational, research, legitimate investigative, and defensive security purposes. Read the repository's disclaimer and notices before using the installed tools.

Files to review inside the repo:

- `DISCLAIMER.md`
- `THIRD_PARTY_NOTICES.md`
- `LICENSE.md`
- `CHANGELOG.md`

Use the VM responsibly and legally.

---

## Part 17: Full Command Block

If you already finished the Debian + GNOME install and just want the exact terminal commands, use this block:

```bash
sudo apt update
sudo apt full-upgrade -y
sudo apt install -y git curl wget
git clone https://github.com/PyrethDynamics/TraceLaunchKit.git
cd TraceLaunchKit
chmod +x setup.sh
chmod +x navigation.sh
./setup.sh
sudo reboot
```

After the reboot:

```bash
tlk
```

---

## Part 18: Quick Summary

- Install VirtualBox (skip the unattended install)
- Download the official Debian 13 amd64 netinst ISO
- Create a Debian VM
- Install **Debian with GNOME**
- Update Debian and install `git`
- Clone `TraceLaunchKit`
- Make `setup.sh` and `navigation.sh` executable
- Run `./setup.sh`, then reboot
- Run `tlk`
- Check `~/Tools` and the setup log if you need to troubleshoot

---

## Sources

- Debian download page: https://www.debian.org/download
- Debian distribution page: https://www.debian.org/distrib/
- VirtualBox downloads: https://www.virtualbox.org/wiki/Downloads
- VirtualBox manual: https://www.virtualbox.org/manual/
- TraceLaunchKit repository: https://github.com/PyrethDynamics/TraceLaunchKit

