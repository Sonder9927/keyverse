# Keyverse

*Rewrite the language of your keyboard.*

A minimal, personal keyboard remapping tool for Windows, powered by AutoHotkey v2 and delivered as a standalone executable.

[![Build](https://github.com/Sonder9927/keyverse/actions/workflows/release.yml/badge.svg?branch=main)](https://github.com/Sonder9927/keyverse/actions/workflows/release.yml)
[Download the latest release](https://github.com/Sonder9927/keyverse/releases/latest)

## Why Keyverse

Keyverse keeps the same keyboard language across macOS and Windows. It is intentionally small: a single AutoHotkey v2 script, a reproducible build, and one executable with no installer, runtime, or background service.

The project is personal by design. Mappings are explicit, reviewable, and versioned in Git. There is no GUI configuration layer, plugin system, telemetry, or network access.

## Status

`v0.1.0` establishes the application framework and the automated build and release pipeline. No key mappings are enabled in this release. The mapping section in `src/keyverse.ahk` is intentionally empty until rules are defined.

## Requirements

- Windows 10 or Windows 11, x64.
- No AutoHotkey installation, compiler, Python, Node.js, or other runtime is required.
- Administrator privileges are not required.

## Download and run

1. Open the [latest release](https://github.com/Sonder9927/keyverse/releases/latest).
2. Download `keyverse.exe`.
3. Double-click `keyverse.exe`.

Keyverse starts in the notification area and applies its mappings automatically. The executable has no installer and does not write to the registry.

Each release also includes `SHA256SUMS.txt` for integrity verification.

## Tray menu

Right-click the Keyverse tray icon to:

- **Pause Hotkeys** — suspend all mappings.
- **Resume Hotkeys** — re-enable mappings.
- **Exit** — stop Keyverse.

The tray tooltip is always `Keyverse`.

## Start with Windows

1. Press `Win+R`, enter `shell:startup`, and press Enter.
2. Create a shortcut to `keyverse.exe` in the Startup folder.

The executable file name remains `keyverse.exe` in every release, so an existing shortcut continues to work after an update.

## Update and uninstall

To update, exit Keyverse, download the new `keyverse.exe`, and replace the old file. The Startup shortcut does not need to change.

To uninstall, exit Keyverse, delete `keyverse.exe`, and remove its Startup shortcut. There are no services, drivers, or registry entries to clean up.

## Key mappings

All mappings live in [`src/keyverse.ahk`](src/keyverse.ahk), under the `Key mappings` section. Group related rules with a short comment so the file remains easy to review.

This release contains no mappings. New rules should be added only when their behavior is explicitly defined; the framework does not invent defaults.

## How it works

The program is a small AutoHotkey v2 script:

- `#Requires AutoHotkey v2.0` fixes the language version.
- `#SingleInstance Force` prevents duplicate instances.
- `Persistent()` keeps the tray application alive without busy loops or timers.
- A custom tray menu provides pause, resume, and exit controls.
- The script does not log input, access the network, or modify the registry.

## Build and release

Every push and pull request runs the Windows build workflow. It:

1. Downloads pinned official AutoHotkey v2 and Ahk2Exe archives.
2. Verifies each archive against a pinned SHA-256 digest.
3. Validates `src/keyverse.ahk` with AutoHotkey's `/Validate` switch.
4. Compiles `dist/keyverse.exe` with the x64 base and compression disabled.
5. Checks the PE architecture, product name, and version metadata.
6. Publishes the executable, its SHA-256 checksum, and a build artifact.

A normal commit never creates a Release. A version tag that matches `vMAJOR.MINOR.PATCH` triggers a second job that publishes:

```text
keyverse.exe
SHA256SUMS.txt
```

The workflow uses the repository-scoped `GITHUB_TOKEN`; no personal access token is required. The release job is the only job with `contents: write` permission.

### Change the mappings

1. Edit `src/keyverse.ahk`.
2. Commit and push to `main`.
3. Download the build artifact from the successful workflow run, or create a new version tag to publish a release.

### Publish a version

```bash
git tag -a v0.1.1 -m "Keyverse v0.1.1"
git push origin v0.1.1
```

Use Semantic Versioning. The workflow rejects tags that do not match `vMAJOR.MINOR.PATCH`. Re-running a tag build updates the existing release assets instead of creating a duplicate release.

## Verify a download

In PowerShell:

```powershell
Get-FileHash .\keyverse.exe -Algorithm SHA256
```

Or with the built-in certificate utility:

```powershell
certutil -hashfile .\keyverse.exe SHA256
```

Compare the result with the first field in `SHA256SUMS.txt`. A matching digest confirms that the file is the one produced by the release workflow.

## SmartScreen and antivirus

`keyverse.exe` is not code-signed. Windows SmartScreen may show an unrecognized-app warning on first launch; use **More info → Run anyway** only after verifying the SHA-256 checksum. Some antivirus products may flag small, unsigned executables that install keyboard hooks. This is a false positive caused by the executable's legitimate hotkey functionality, but you should still verify the download source and checksum before running it.

If that is not acceptable, build the executable yourself from the tagged source using the same workflow.

## Upstream dependencies

- [AutoHotkey v2.0.33](https://github.com/AutoHotkey/AutoHotkey/releases/tag/v2.0.33) — GNU General Public License v2.0.
- [Ahk2Exe 1.1.37.02a2](https://github.com/AutoHotkey/Ahk2Exe/releases/tag/Ahk2Exe1.1.37.02a2) — Do What The F*ck You Want To Public License (WTFPL).

The compiled executable contains the AutoHotkey v2 runtime. The upstream licenses continue to apply to those components; Keyverse's own source is MIT-licensed.

## License

Keyverse is released under the [MIT License](LICENSE).
