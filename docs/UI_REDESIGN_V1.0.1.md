# PS4 UI redesign — v1.0.1

## Goal

Replace the desktop-oriented first-launch experience with a controller-friendly PS4 launcher focused on physical PlayStation discs. Keep the emulator core and the proven physical-CD reading path unchanged.

## Startup screen

- Open directly into a full-screen, controller-friendly home screen.
- Detect the optical drive and inspect the inserted disc using the existing CD device path and game identification/database facilities.
- Show the detected game title and region when available.
- Show a game cover and disc artwork only when a reliable local artwork match exists. Never guess artwork from a partial title or serial.
- If metadata/artwork is unavailable, show a clean generic PlayStation disc presentation and the detected title/serial, if available.
- Main actions: PLAY and GAME SETTINGS.
- If no disc is present, show NO DISC DETECTED, a short connection hint, and a disabled Play action.

## Game settings

Keep the first-level options small and controller-friendly:
- Per-game graphics/emulation settings.
- Controller profile.
- Memory card options.
- Return to the home screen.

Advanced/global settings remain accessible separately rather than cluttering the main screen.

## Disc handling

- Reuse the existing PS4 optical-drive implementation and the existing CDImage::GetDeviceList() / device boot path.
- Do not introduce a second low-level CD reader or change the proven CD I/O implementation as part of the UI work.
- Refresh the displayed disc state when the app starts and when the user requests a rescan.
- Hot-plug/automatic media-change detection must only be added if the PS4 platform exposes a reliable notification or polling mechanism; otherwise provide a clear manual Refresh Disc action.
- Do not preload the entire disc just to populate the home screen.
- Launch the game only after the user activates PLAY.

## Artwork

- Prefer existing local cover-art assets/cache and the game's known serial/database metadata.
- Disc artwork can be supplied by a local artwork directory with a deterministic naming convention.
- Do not require internet access on the console.
- Missing artwork must never block disc detection or launching.

## Safety and compatibility

- Build #37 remains the known-good reference and must not be modified.
- All UI work happens on feature/ps4-ui-v1.0.1, branched from the exact Build #37 commit.
- Preserve `patches/duckstation-ps4-cd.patch` byte-for-byte; it is a separate patch and contains the proven PS4 CAM/SCSI optical-drive implementation.
- Avoid unrelated core, storage, memory, or optical-drive changes.
- Do not publish a release or replace the backup while the UI is experimental.
- Each future version increments the patch component: v1.0.1, v1.0.2, v1.0.3, etc.
- A build is not considered ready until source review, clean build, package inspection, and PS4 testing have passed.

## Initial implementation targets

- src/duckstation-qt/mainwindow.cpp / .h: startup navigation and launcher integration.
- A dedicated PS4 home-screen widget: disc status, title, cover/disc art, Play, Game Settings, Refresh Disc.
- Existing GameList / GameDatabase facilities: metadata and serial lookup.
- Existing CDImage::GetDeviceList() and getDeviceDiscPath() path: optical device selection and launch.

## Acceptance checklist

- [ ] App opens to the new launcher, not the legacy desktop game-list window.
- [ ] A physical disc is detected without copying or preloading it to an image file.
- [ ] Title/serial are displayed correctly when identifiable.
- [ ] Artwork matches the identified game; otherwise generic artwork is shown.
- [ ] Play boots directly from the physical disc.
- [ ] No-disc and unreadable-disc states are clear and recoverable.
- [ ] Game settings open and return without losing disc state.
- [ ] Existing CD functionality from Build #37 remains unchanged.