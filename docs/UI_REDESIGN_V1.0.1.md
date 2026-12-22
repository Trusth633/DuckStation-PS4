# PS4 UI redesign — v1.0.1

## Goal

Replace the desktop-oriented first-launch experience with a controller-friendly PS4 launcher focused on physical PlayStation discs. Keep the emulator core and the proven physical-CD reading path unchanged.

## Startup screen and DawnStation-inspired navigation

- Open directly into a full-screen, controller-friendly home screen. The first screen must be the physical-disc page, not the library or the generic DuckStation landing menu.
- Use DawnStation as a UX reference for a polished console frontend: clear top-level tabs, large artwork, readable game details, simple controller navigation, and settings grouped into understandable sections. Do not copy its branding or assets.
- Top-level navigation should be simple: DISC (default/startup tab), LIBRARY, SAVES, and SYSTEM. Keep the existing emulator functionality reachable from these sections.
- The DISC page is dedicated to the optical drive currently containing a disc. Show the game's cover prominently, the actual disc image when a reliable local match exists, title, serial, region, and drive/media status.
- Place one visually dominant PLAY action and a secondary GAME SETTINGS action directly beside/below the current game's artwork. PLAY must boot the exact detected `/dev/cdN` path; it must not start a library copy or create an image file.
- If no disc is present, show a clear NO DISC INSERTED state, a short hint, and a disabled PLAY action. If a disc is present but its identity is unknown, show a generic PS1 cover/disc graphic and any reliable metadata; never guess artwork from a partial title or serial.
- On initial startup, scan the optical drive before the first home-screen frame is presented where practical; show a short detecting state if identification is still in progress.
- When the user changes the physical disc while the launcher is idle, automatically detect the change and refresh title, serial, region, cover, disc art, and PLAY availability without requiring an app restart or manual library refresh. Provide a manual Refresh action as a fallback.
- Do not poll or reopen the optical drive while a game is running. On returning to the launcher after game shutdown, immediately rescan the drive. This avoids interfering with active CD reads.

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

## Artwork and game identity

- Reuse the existing `GameList::Entry` metadata path for a device: `GameList::PopulateEntryFromPath(device_path, &entry)` calls the existing disc parser, reads game details, and resolves the game database entry without adding the device to the scanned library.
- Reuse `GameList::GetCoverImagePathForEntry()` for box art. Existing cover lookup checks serial-based assets first (in the configured covers directory), then title-based assets. Do not invent a separate cover database.
- Add a separate optional local disc-art lookup by exact game serial, with a generic disc image fallback. Keep the naming deterministic and document the folder/accepted formats when implementation is added.
- Use the exact resolved serial/hash as the artwork key; never match artwork by fuzzy/partial title.
- Do not require internet access on the console. Missing artwork must never block disc detection or launching.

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

- [ ] App opens directly to the DISC tab, with the current optical-disc game as the first thing shown.
- [ ] A physical disc is detected without copying or preloading it to an image file.
- [ ] Changing the disc while idle automatically updates the displayed game and artwork without restarting the app.
- [ ] Returning from a game to the launcher triggers a fresh disc scan.
- [ ] Title/serial are displayed correctly when identifiable.
- [ ] Artwork matches the identified game; otherwise generic artwork is shown.
- [ ] Play boots directly from the physical disc.
- [ ] No-disc and unreadable-disc states are clear and recoverable.
- [ ] Game settings open and return without losing disc state.
- [ ] Existing CD functionality from Build #37 remains unchanged.