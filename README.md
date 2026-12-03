# Keyverse

*Rewrite the language of your keyboard.*

A minimal, personal keyboard remapping tool for Windows, powered by AutoHotkey v2 and delivered as a standalone executable.

Keyverse keeps a small, explicit set of mappings in one AutoHotkey script. It runs in the system tray, does not require AutoHotkey or any other runtime on the target machine, and does not collect, log, or transmit keyboard input.

## Build Status & Downloads

[![Build and Release](https://github.com/Sonder9927/keyverse/actions/workflows/release.yml/badge.svg?branch=main)](https://github.com/Sonder9927/keyverse/actions/workflows/release.yml)

Two channels are available:

| Channel | Updated | Download |
|---|---|---|
| **Latest Development Build** | Every successful push to `main` | [`keyverse.exe`](https://github.com/Sonder9927/keyverse/releases/download/nightly/keyverse.exe) · [release notes](https://github.com/Sonder9927/keyverse/releases/tag/nightly) |
| **Latest Stable Release** | Version tags only | [`keyverse.exe`](https://github.com/Sonder9927/keyverse/releases/latest/download/keyverse.exe) · [release notes](https://github.com/Sonder9927/keyverse/releases/latest) |

The development build is a pre-release published under the fixed `nightly` tag. It tracks `main`, is replaced after each successful build, and never becomes the repository's Latest release. The stable release is created only from a version tag and is never overwritten by a branch push.

> The stable `v0.1.0` release predates the core mappings below. The `nightly` development build contains them and is updated automatically.

## Keyboard Layout

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/keymap-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/keymap-light.svg">
    <img alt="Keyverse navigation and modifier mappings" src="assets/keymap-light.svg" width="720">
  </picture>
</p>

Hold **Left Alt** to turn the right-hand home area into navigation and editing keys. Ctrl and Shift are preserved during navigation.

## Installation & Usage

1. Download `keyverse.exe` from either channel above.
2. Double-click the file.
3. Keyverse starts in the system tray and the mappings take effect immediately.

No AutoHotkey installation, compiler, Python, Node.js, or other runtime is required.

To start Keyverse at sign-in, place a shortcut to `keyverse.exe` in the startup folder. Open `shell:startup` with **Win + R** and put the shortcut there.

To update, exit the running copy, download the new `keyverse.exe`, and replace the old file. The executable name never changes, so an existing startup shortcut keeps working. Development builds change after every successful `main` build; stable releases change only when a new version tag is pushed.

To uninstall, exit Keyverse and delete the executable and its startup shortcut. Keyverse does not install services, drivers, or registry entries.

## Mappings

### Modifier remapping

| Input | Output |
|---|---|
| Caps Lock | Left Ctrl |
| Shift + Caps Lock | Toggle Caps Lock |

Caps Lock acts as Left Ctrl for press, hold, release, and combinations. Pressing it alone does not change the Caps Lock state. Shift + Caps Lock toggles the native Caps Lock state once per press; holding the combination does not repeat the toggle. The order matters: hold Shift first, then press Caps Lock. If Caps Lock is already held, pressing Shift keeps the Ctrl + Shift combination and does not toggle Caps Lock.

The physical Left Ctrl and Right Ctrl keys keep their native behavior. When Caps Lock and a physical Ctrl are held together, releasing one does not release the other.

### Navigation layer

| Input | Output |
|---|---|
| Left Alt + H | Left |
| Left Alt + J | Down |
| Left Alt + K | Up |
| Left Alt + L | Right |
| Left Alt + U | Home |
| Left Alt + I | Page Up |
| Left Alt + O | Page Down |
| Left Alt + P | End |

### Editing layer

| Input | Output |
|---|---|
| Left Alt + N | Backspace |
| Left Alt + M | Delete |

Navigation and editing keys repeat naturally when held. Left Alt is removed from the output, while Ctrl and Shift are preserved.

## Modifier Combinations

The layer follows one rule:

```text
Left Alt + Key              -> Mapped Key
Left Alt + Shift + Key      -> Shift + Mapped Key
Left Alt + Ctrl + Key       -> Ctrl + Mapped Key
Left Alt + Ctrl + Shift + Key -> Ctrl + Shift + Mapped Key
```

Examples:

| Input | Output |
|---|---|
| Left Alt + Shift + H | Shift + Left |
| Left Alt + Ctrl + L | Ctrl + Right |
| Left Alt + Ctrl + Shift + U | Ctrl + Shift + Home |
| Caps Lock + Left Alt + H | Ctrl + Left |

Caps Lock produces Left Ctrl, so it combines with the navigation layer in the same way as a physical Ctrl key.

## Compatibility

- Only **Left Alt** activates the navigation and editing layers.
- Right Alt and AltGr keep their native behavior and do not activate the layer.
- Combinations containing the Windows key are not intercepted.
- Undefined Left Alt combinations keep their native behavior.
- `Alt + Tab`, `Alt + Shift + Tab`, `Alt + F4`, `Alt + Space`, and `Alt + Enter` are not remapped.
- The defined `Left Alt + H/J/K/L/U/I/O/P/N/M` combinations take priority over application shortcuts that use the same chords.
- Keyverse runs without administrator privileges. Windows may block synthetic input to applications running elevated; this is a Windows security boundary, not a Keyverse feature.
- Keyverse does not modify the registry, install a service or driver, record keystrokes, or make network requests.

## Tray Controls

Right-click the Keyverse tray icon to:

- **Pause Hotkeys** — suspend the mappings while leaving the program running.
- **Resume Hotkeys** — re-enable the mappings.
- **Exit** — release any synthetic modifier state and quit.

## Build & Development

The application source is [`src/keyverse.ahk`](src/keyverse.ahk). GitHub Actions builds it on a Windows runner with pinned upstream tools:

- AutoHotkey v2.0.33, x64 base executable.
- Official Ahk2Exe 1.1.37.02a2.
- No UPX, MPRESS, or other executable packers.
- `dist/keyverse.exe` and `dist/SHA256SUMS.txt` are build artifacts and are not committed.

The workflow at [`.github/workflows/release.yml`](.github/workflows/release.yml) validates the script, compiles the standalone executable, verifies its PE architecture and version metadata, computes SHA-256, and uploads the artifact.

Every push to `main` validates, builds, and refreshes the `nightly` Development Build. Pull requests run build validation only. A version tag matching `vMAJOR.MINOR.PATCH` builds and publishes a stable GitHub Release. Stable releases are never modified by branch pushes.

Both channels contain exactly:

```text
keyverse.exe
SHA256SUMS.txt
```

The executable filename stays `keyverse.exe`; version and architecture are recorded in the file metadata, not the filename.

To change a mapping, edit the relevant section of `src/keyverse.ahk`, commit the change, and push it to `main` for a validation build. The script is intentionally organized as:

1. Runtime configuration
2. Modifier remapping
3. Navigation layer
4. Editing layer
5. Tray controls

## Verify a Download

Each release includes `SHA256SUMS.txt`. On Windows PowerShell:

```powershell
Get-FileHash .\keyverse.exe -Algorithm SHA256
```

Compare the result with the hash for `keyverse.exe` in `SHA256SUMS.txt`.

## SmartScreen

`keyverse.exe` is unsigned. Windows SmartScreen may show a warning, and some antivirus products may flag a small AutoHotkey-compiled executable heuristically. If you trust the source and have verified the checksum, choose **More info** and **Run anyway**. Do not disable security software globally.

## License

Keyverse is released under the [MIT License](LICENSE).

Upstream components retain their own licenses:

- [AutoHotkey](https://github.com/AutoHotkey/AutoHotkey) — GPL-2.0.
- [Ahk2Exe](https://github.com/AutoHotkey/Ahk2Exe) — WTFPL.
