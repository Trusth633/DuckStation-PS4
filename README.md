# DuckStation for PS4

<p align="center">
  <strong>A PlayStation 1 emulator for jailbroken PlayStation 4 consoles.</strong><br>
  Play your PS1 library on PS4 — including original discs from a compatible USB CD/DVD drive.
</p>

<p align="center">
  <a href="https://github.com/Trusth633/DuckStation-PS4/releases/latest"><strong>⬇ Download latest release</strong></a> ·
  <a href="https://github.com/stenzek/duckstation">DuckStation</a> ·
  <a href="https://github.com/NeomaMonroy/DuckStation-PS4">Original PS4 port</a> ·
  <a href="https://github.com/Trusth633/DuckStation-PS4/actions">Builds</a>
</p>

**This is an unofficial PS4 port/fork of [DuckStation](https://github.com/stenzek/duckstation)**, based on the PS4 work by [NeomaMonroy](https://github.com/NeomaMonroy) and adapted from [RSDuck's Switch fork](https://github.com/RSDuck/duckstation). It runs DuckStation's Big Picture interface full-screen at 1920×1080 on jailbroken PS4 consoles running **GoldHEN**.

## The highlight: play original PS1 CDs

This version supports **direct playback from physical PlayStation 1 discs** using a compatible USB CD/DVD drive connected to the PS4.

1. Connect the compatible USB optical drive to the PS4.
2. Insert an original PlayStation 1 game disc.
3. Open DuckStation and select the physical disc/optical drive.
4. Play directly from the disc.

**No ISO, BIN, CHD or other disc image needs to be created or copied to the console.** The game is read from the physical CD while you play.

> USB optical-drive compatibility can vary by hardware. The drive must be detected by the PS4 and exposed as a CD device. This project has been tested with a working USB optical drive; it does not claim that every USB drive model is compatible.

## What is DuckStation for PS4?

DuckStation is a PlayStation 1 emulator. This port brings its emulation features and interface to jailbroken PS4 hardware, allowing you to play PS1 games from physical discs or supported game-image formats stored on the console or USB storage.

**Status:** physical PS1 CD playback has been tested successfully on the maintainer's PS4 setup. Emulator performance and compatibility may vary by game and console configuration.

**You must provide your own PS1 BIOS and games.** No BIOS, games, copyrighted disc images or Sony system files are included in this repository or its packages.

## Features

- Vulkan hardware renderer on the PS4 GPU (Mesa's RADV driver), with resolution scaling up to 16x
- PGXP (fixes the PS1's wobbly polygons and warped textures), true color, texture filtering (xBR, bilinear and more)
- Fast CPU recompiler (JIT), with the interpreter as a fallback
- **Original PS1 CDs**, read directly from a compatible USB CD/DVD drive — no ripping or image conversion required
- CUE/BIN, CHD, PBP and ISO games, from the PS4's internal storage or a USB drive
- Two DualShock 4 controllers with rumble, analog sticks and the touch pad
- Memory cards per game, save states, and resume where you left off
- Saved shader and pipeline caches, so games start faster after the first time
- Box art downloaded for your whole library in one go (Settings > Interface > Download Covers)
- RetroAchievements
- Menu in English, Spanish (Latin America or Spain) and Brazilian Portuguese (Settings > Interface > UI Language)
- A carousel view of your games, besides the grid and the list (the TV button at the top of the game list)

## Download and install

<blockquote>
  **Get DuckStation for PS4:** [Open the Releases page](https://github.com/Trusth633/DuckStation-PS4/releases/latest) and download the latest `.pkg` file when a release is published.
</blockquote>

1. Download the `.pkg` file from **Releases**.
2. Copy it to a USB drive.
3. On your jailbroken PS4, install it using GoldHEN's **Package Installer**.
4. Launch DuckStation.

You need a jailbroken PS4 running a compatible version of GoldHEN.

**Important:** this repository does not include a PS1 BIOS or games. Add your own BIOS to `/data/DuckStation/bios/`
before launching games. To play an original disc, connect a compatible USB CD/DVD drive and insert your PS1 CD.

If the Releases page does not show a downloadable package yet, a public release has not been published.

## Setting up the console

The first start creates `/data/DuckStation` on the PS4. Put your files there over FTP (GoldHEN's FTP server, port
2121) or with a file manager.

| What | Where |
|---|---|
| PS1 BIOS (`scph5501.bin`, `scph1001.bin`, `scph101.bin`, ...) | `/data/DuckStation/bios/` |
| Games (folders are fine) | `/data/DuckStation/games/` |
| Games on a USB drive | `PS1` folder on the drive (`/mnt/usb0/PS1`, `/mnt/usb1/PS1`) |
| Settings | `/data/DuckStation/settings.ini` |
| Per-game settings | `/data/DuckStation/gamesettings/` |
| Memory cards / save states | `/data/DuckStation/memcards/`, `/data/DuckStation/savestates/` |
| Logs | `/data/DuckStation/duckstation.log` and `ps4.log`, crashes in `crash.log`, freezes in `freeze.log` |

**Controls:** the PS4 buttons match the PS1 ones. Options = Start, touch pad click = Select. **L3 + R3** opens
DuckStation's menu in a game (settings, save states, quit).

**Covers:** with the PS4 online, open Settings > Interface > **Download Covers**. Every game without a cover gets
its box art from libretro's thumbnails (the same pictures RetroArch uses), saved in `/data/DuckStation/covers/`. You
can also copy your own covers there, named after the game's serial (`SCUS-94227.jpg`), file name or title.

**RetroAchievements:** turn on Settings > Achievements > **Enable Achievements**, then pick **Login**: the PS4's
keyboard opens for your user name, then for your password. Only RetroAchievements' login token is kept, never the
password. The PS4's date and time must be right for the secure connection to work.

If the keyboard doesn't open, add these lines under `[Cheevos]` in `/data/DuckStation/settings.ini` and start
DuckStation: it logs in once and then deletes the password from the file.

```ini
Enabled = true
Username = your RetroAchievements name
Password = your password
```

**Default settings:** recompiler, Vulkan at 3x resolution, PGXP on, VSync. Everything can be changed in the menu.

## Build it yourself

### Option 1: in the cloud, no setup (any PC, including Windows)

GitHub builds the package for you. Nothing is installed on your PC.

1. Open the **Actions** tab of this repository.
2. Pick **Build PS4 package** on the left, then **Run workflow > Run workflow**.
3. Wait for the green check mark. The first build takes 2 to 3 hours, because it also builds the PS4 toolchain.
   Later builds reuse the toolchain and are much faster.
4. Open the finished run and download **DuckStation-PS4-pkg** under **Artifacts**. It's a ZIP with the `.pkg` inside.

To publish a release, type a version such as `00.04` in the **Version** box before clicking the green
**Run workflow** button. The package is attached to a new release automatically, as `DuckStation-v00.04.pkg`.

To build from your own copy, click **Fork** at the top of this page first, then run the steps above on your fork.

### Option 2: Windows with WSL

The build runs inside Ubuntu on Windows (WSL 2). Windows 10 (2004 or newer) or Windows 11.

1. Open **PowerShell as Administrator** and run:

   ```powershell
   wsl --install -d Ubuntu-24.04
   ```

   Restart the PC when it asks, then open **Ubuntu 24.04** from the Start menu and pick a user name and password.
2. On this GitHub page, click **Code > Download ZIP**.
3. In File Explorer's address bar, type `\\wsl$\Ubuntu-24.04\home\<your Ubuntu user name>` and copy the ZIP there.
   Keep everything inside Ubuntu's home folder: building from `C:\` is many times slower and breaks on paths with spaces.
4. In the Ubuntu window:

   ```bash
   sudo apt update && sudo apt install -y unzip
   cd ~
   unzip -o DuckStation-PS4-main.zip
   rm -rf duckstation-ps4 && mv DuckStation-PS4-main duckstation-ps4
   cd duckstation-ps4
   chmod +x setup-everything.sh
   ./setup-everything.sh
   ```

5. When it finishes, run `explorer.exe out` to open the folder with **`DuckStation-vXX.YY.pkg`** in Windows.

If the build runs out of memory, create `C:\Users\<you>\.wslconfig` with these lines, run `wsl --shutdown` in
PowerShell, and open Ubuntu again (add `JOBS=4` in front of the build command too):

```ini
[wsl2]
memory=12GB
swap=16GB
```

### Option 3: Windows with a virtual machine

If WSL isn't available (older Windows, or virtualization blocked for WSL), install
[VirtualBox](https://www.virtualbox.org/) and create an **Ubuntu 24.04** virtual machine with at least 8 GB of RAM,
4 CPU cores and 60 GB of disk. Then follow the Linux steps below inside it.

### Linux (Ubuntu 24.04)

Needs the shared PS4 toolchain folder `~/dk64-build` (OpenOrbis via PacBrew, clang 21, the PS4 sysroot and RADV).
The first run installs or builds whatever is missing.

```bash
cd ~/duckstation-ps4
./setup-everything.sh                               # makes out/DuckStation-vXX.YY.pkg
PKG_OUT=/media/$USER/USB ./setup-everything.sh      # put the .pkg somewhere else
PS4_HOST=<your PS4's IP> ./setup-everything.sh      # also send it to the PS4 over Wi-Fi
```

If a step fails, fix it and run the same command again: finished steps are skipped.

## Repository layout

| Folder | Contents |
|---|---|
| `patches/` | The PS4 changes to DuckStation and to Mesa |
| `ps4/` | PS4 host layer (JIT memory, shared memory, logs, monitor), Vulkan swapchain on VideoOut (`ps4_wsi.cpp`) |
| `port/` | PS4 runtime fixes: heap, threads, files, networking, crash log, RADV's PS4 GPU backend |
| `cmake/`, `toolchain/` | PS4 build setup and toolchain |
| `scripts/` | Build, package and upload steps |
| `assets/` | Package artwork |

## Credits and licenses

DuckStation is by Stenzek and its contributors. This port is based on RSDuck's Switch fork, which is GPL-3.0, so this
port is GPL-3.0 too (see [LICENSE](LICENSE)). Mesa is MIT, glslang is BSD-3-Clause and other permissive licenses,
and the VideoOut swapchain is adapted from Vita3K (GPL-2.0-or-later). The cover downloader, the
PS4 network layer and the Mbed TLS fix are adapted from [EmuSuNi](https://github.com/arturofuentes1988/EmuSuNi)
(GPL-2.0-or-later). Built with the [OpenOrbis](https://github.com/OpenOrbis/OpenOrbis-PS4-Toolchain) toolchain from
PacBrew, with curl (curl license) and Mbed TLS (Apache-2.0).

PlayStation is a trademark of Sony Interactive Entertainment. This fan project has no ties to Sony or to the
DuckStation project. Only play games you own.
