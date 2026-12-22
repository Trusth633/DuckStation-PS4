# PS4 UI redesign — v1.0.1


## GreyStation app identity and side-by-side installation

The v1.0.1 package is branded **GreyStation** and must install alongside the user's existing DuckStation app.

- SFO title: `GreyStation`.
- Unique PS4 Title ID: `GRYS00001` (the current DuckStation package uses a different Title ID).
- PS4 package version metadata increases with the semantic patch version (`v1.0.1` → `01.01`, `v1.0.2` → `01.02`) so later GreyStation packages can update the same app identity.
- Package filename: `GreyStation-v1.0.1.pkg` for the first redesign release; subsequent packages follow `GreyStation-v1.0.X.pkg`.
- Generate new `icon0.png`, `pic0.png`, and `pic1.png` artwork without reusing DuckStation's duck icon or branded artwork. Also generate `resources/images/greystation.png` and point the fullscreen UI logo texture at it.
- Use a separate persistent data directory: `/data/GreyStation`. Do not read, overwrite, migrate, or delete `/data/DuckStation`; users may manually copy their own BIOS and game files if desired.
- Keep internal upstream build target names (for example `duckstation-nogui`) unchanged unless a technical reason requires otherwise; these are not the installed app identity.

The package identity and data directory are separate requirements: both must be correct before claiming side-by-side installation is safe.

## Goal

Replace the generic DuckStation landing menu with a polished, controller-first PS4 launcher focused on the physical PS1 disc currently in the optical drive. Preserve the emulator core and the proven physical-CD implementation.

## Visual direction: DawnStation-inspired

Use DawnStation as a UX reference for a modern console frontend: clear top-level tabs, large artwork, readable game details, simple controller navigation, and settings grouped into understandable sections. Do not copy its branding or assets.

Top-level navigation:
- DISC — default tab and first screen at every cold launch.
- LIBRARY — installed game files, with the existing grid/list/carousel views.
- SAVES — save states and memory-card access.
- SYSTEM — global settings, controller settings, interface settings, and exit.

The DISC page is not the library. It represents the actual disc currently inserted in the physical drive.

## DISC home screen

- At startup, inspect the USB optical drive at the exact device path `/dev/cd1`; do not assume `/dev/cd0` is the user's USB drive. Identify its disc before drawing the home screen. The metadata scan is synchronous and does not preload the full disc.
- When a disc is recognized, show its title, serial, region, prominent box cover, and a separate disc image if a reliable local image exists.
- Show the optical drive/media status clearly.
- Provide one prominent PLAY action and a secondary GAME SETTINGS action.
- PLAY must boot the exact detected `/dev/cdN` device path. It must not launch a library copy, create an ISO/BIN/CHD, or preload the entire disc.
- If no disc is identified, show "NO DISC OR UNRECOGNISED DISC", a short connection hint, and no PLAY action. If no optical device exists, show "NO OPTICAL DRIVE FOUND".
- If a disc is readable but not identified, show generic PS1 cover/disc artwork and only reliable metadata. Never guess artwork from a partial title or serial.
- Do not show a manual REFRESH button. While the launcher is idle, on every launcher screen (DISC, LIBRARY, SAVES, and SYSTEM), poll `/dev/cd1` with a short-timeout SCSI TEST UNIT READY probe. When the drive transitions from not-ready (tray open/no media) to ready (disc inserted and tray closed), perform one full metadata scan and update the title, serial, region, cover, and disc art.

## Automatic disc-change detection

- The USB optical drive is `/dev/cd1`. Never select `devices.front()` or assume `/dev/cd0`.
- While the launcher is idle, regardless of which launcher tab/window is open, check media readiness approximately once per second using a short-timeout SCSI TEST UNIT READY command through the existing CAM pass-through path.
- The readiness probe returns four states: Ready, NoMedia, Changed, and Unknown. Only the explicit SCSI sense response NOT READY / MEDIUM NOT PRESENT (SK=2, ASC=3A) is treated as NoMedia; UNIT ATTENTION / MEDIUM MAY HAVE CHANGED (SK=6, ASC=28) forces a fresh identification. USB/CAM errors and all other sense responses are Unknown and must preserve the currently displayed game. It uses a short-lived descriptor and must not read the TOC, select a READ CD mode, or access disc sectors. Its command timeout is 1000 ms.
- **Do not call `GameList::PopulateEntryFromPath()` on every polling tick.** Call it only after a Ready transition or explicit Changed/Unit Attention response, and at startup/return from gameplay. Unknown transport errors do not clear or replace the current game details.
- When the tray is opened or media is removed, clear the displayed game and artwork. When a new disc is inserted and the tray is closed, identify it once and update title, serial, region, cover, and disc art automatically.
- Do not poll or reopen the optical drive during active gameplay. When a game shuts down and the launcher returns, force a fresh scan immediately.
- This is a source-level implementation and still requires a clean build and PS4 hardware testing before it can be called verified. Some USB drives may not expose the expected Unit Attention / MEDIUM CHANGED response after a fast tray open/close; confirm this with the actual drive. If it does not, investigate a drive-specific media-change signal without changing the proven CD-read path.

## Game settings

Keep the first-level options small and controller-friendly:
- Per-game graphics/emulation settings.
- Controller profile.
- Memory-card options.
- Return to the DISC page.

Advanced/global settings remain under SYSTEM rather than cluttering the disc screen.

## Disc identification and artwork

- Reuse `GameList::PopulateEntryFromPath(device_path, &entry)`. The existing implementation delegates to `GetDiscListEntry()`, opens the supplied path with `CDImage::Open()`, reads game details through `System::GetGameDetailsFromImage()`, and resolves the game database entry. Validate this exact path on PS4 before relying on it in the UI.
- `CDImage::GetDeviceList()` only enumerates device nodes such as `/dev/cd0`; it does not prove that a disc is inserted.
- The PS4 CD patch's `CDImageDevicePS4::Open()` issues TEST UNIT READY, reads the TOC, and determines the read mode. It does not preload the whole disc. `System::GetGameDetailsFromImage()` then uses `IsoReader` to read the executable and primary volume descriptor and computes the game hash; it does not read the entire disc. This is the intended metadata path for the launcher.
- Reuse `GameList::GetCoverImagePathForEntry()` for box art. Existing cover lookup checks serial-based assets first in the configured covers directory, then title-based assets.
- Optional local disc art is read from `/data/GreyStation/discart/<serial>.png`, keyed by the exact game serial. The generic disc texture is used when no local image exists.
- Do not require internet access on the console. Missing artwork must never block detection or launching.

## Confirmed repository architecture

- The PS4 build uses `duckstation-nogui` and the core `FullscreenUI`; the Qt frontend is not the PS4 UI integration point.
- `NoGUIHost::CPUThreadEntryPoint()` initializes `FullscreenUI`. While idle, `CPUThreadMainLoop()` pumps UI events and renders frames.
- `FullscreenUI::Initialize()` selects `MainWindowType::Landing` when no game is running. The v1.0.1 launcher patch replaces the generic landing menu with the DISC-first page.
- `FullscreenUI::Render()` dispatches the landing screen. `FullscreenUI::OnSystemDestroyed()` returns to it after a game closes, making it the natural point to force a new disc scan.
- The PS4 patch already extends the library screen with a controller-driven Game Carousel and cover rendering. Reuse its UI and artwork-cache patterns, but keep the physical-disc page separate from the library.
- `FullscreenUI::DoStartDisc(std::string path)` already boots the exact path using `System::BootSystem()`. The new PLAY action should reuse this flow with the detected `/dev/cdN` path.
- `GameList::PopulateEntryFromPath()` is public and can populate a temporary entry from the device path without adding the optical device to the scanned game library.

## Implementation targets

- `patches/duckstation-greystation-media-detect.patch`: add the isolated TEST UNIT READY media probe API without modifying the original physical-CD patch.
- `patches/duckstation-greystation-disc-home.patch`: add the DISC-first landing screen, fixed `/dev/cd1` selection, startup/return scans, metadata, cover and optional disc-art display, one-second idle media-state polling, automatic refresh on tray close, navigation, PLAY, and GAME SETTINGS. No manual REFRESH button.
- `src/core/fullscreen_ui.h`: add declarations only if required by the implementation.
- `src/core/game_list.cpp/.h`: prefer existing metadata and cover helpers; avoid changes unless a narrowly scoped helper is required.
- `patches/duckstation-ps4.patch`: keep UI changes as a narrow, reviewable diff against the pinned upstream source.
- `patches/duckstation-greystation-branding.patch`: apply the GreyStation user-facing name and in-app logo changes after the PS4 and CD patches.
- `patches/duckstation-ps4-cd.patch`: do not modify; keep it byte-for-byte identical. The media probe is a separate overlay patch applied after it.

## Safety and compatibility

- Build #37 remains the known-good reference and must not be modified.
- All UI work happens on `feature/ps4-ui-v1.0.1`, branched from the exact Build #37 commit.
- Preserve `patches/duckstation-ps4-cd.patch` byte-for-byte. It contains the proven PS4 CAM/SCSI optical-drive implementation.
- Avoid unrelated core, storage, memory, or optical-drive changes.
- Do not publish a release or replace the backup while the UI is experimental.
- Each future version increments the patch component: v1.0.1, v1.0.2, v1.0.3, etc.
- A build is not ready until source review, clean build, package inspection, and PS4 testing have passed. Do not describe a build as tested unless those checks actually happened.

## Acceptance checklist

- [ ] App opens directly to DISC, showing the actual optical-disc game first.
- [ ] A physical disc is identified without copying it or preloading the entire disc.
- [ ] Replacing the disc while idle automatically updates the displayed game and artwork without restarting the app.
- [ ] Returning from gameplay to the launcher triggers an immediate rescan.
- [ ] Title, serial, and region are correct when identifiable.
- [ ] Artwork matches the exact game; otherwise generic artwork is shown.
- [ ] PLAY boots directly from the physical disc.
- [ ] No-disc and unreadable-disc states are clear and recoverable.
- [ ] Game settings open and return without losing disc state.
- [ ] LIBRARY, SAVES, and SYSTEM remain accessible by controller.
- [ ] The physical-CD patch is byte-for-byte unchanged and Build #37 remains intact.
