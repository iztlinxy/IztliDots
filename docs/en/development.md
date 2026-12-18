[YACS](../../README.md#english) · [Español](../es/development.md) · [Installation](installation.md) · [Panels](yasb.md) · [Windows and shortcuts](glazewm.md)

# Development and releases

## Project layout

| Path | Responsibility |
| --- | --- |
| [yasb](../../yasb/) | Frame, widgets, services and preferences. See [QML architecture](yasb.md#architecture). |
| [glazewm](../../glazewm/) | Tiling, rules, shortcuts, margins and workspaces. See [GlazeWM](glazewm.md). |
| [Scripts](../../Scripts/) | Manual configuration, version lookup and packaging. |
| [installer/src](../../installer/src/) | `Window.cs` implements the wizard. `Dependencies.cs` checks and installs prerequisites. `Setup.cs` extracts files, creates shortcuts and launches the desktop. `app.manifest` sets execution and DPI behavior. |
| [installer/tests](../../installer/tests/) | Extraction, integrity, shortcuts, path isolation and rollback tests. |
| [tests](../../tests/) | Desktop and version tests. |
| [docs](../) | Guides in [English](installation.md) and [Spanish](../es/installation.md), previews, release notes and [licenses](../licenses/notices.md). |
| [.github/workflows](../../.github/workflows/) | GitHub Releases automation. |

## Check a working copy

Run these commands from the repository root. Desktop tests need Python,
PySide6, PyYAML and the QML modules from YASB 3. If YASB is installed
outside `C:\Program Files\YASB`, set `YASB_INSTALL_DIR` to the folder containing `core`.

```powershell
python -m pip install -r tests/requirements.txt
python -B tests/test_desktop.py -v
.\tests\test_version.ps1
.\Scripts\Get-DotfilesVersion.ps1
```

The suite checks frame configuration, hotkeys, the palette, launcher actions,
in-memory preferences and QML linting. For visual testing, run `yasbc reload`
after YASB changes and press **Alt + Shift + R** to reload GlazeWM.

[version.json](../../version.json) identifies a local copy offline. Versions use
three numbers without leading zeros, such as `0.1.0`, with an optional suffix
like `-beta.1`. Reserve the `v` prefix for tags and distribution names.
Use `.\Scripts\Get-DotfilesVersion.ps1 -ConfigRoot 'D:\My dots'` to inspect another copy.

## Build and verify

On Windows with Git and PowerShell, run the following command from the repository root.

```powershell
.\Scripts\Build-Installer.ps1 -Test
```

The script uses the Windows .NET Framework compiler. It packages the working
copies of tracked runtime and license files. Add new modules to Git before building.
Environment files, logs and development tools are excluded. The EXE, ZIP and
SHA-256 files go into `dist\`. The test runner, `preview.png` and `BuildInfo.cs`
are local build tools.

To simulate detection without installing or downloading, run

```powershell
$version = (.\Scripts\Get-DotfilesVersion.ps1).Version
$exe = ".\dist\YACS-Setup-v$version-x64.exe"
Get-FileHash -Algorithm SHA256 -LiteralPath $exe
Get-Content -LiteralPath "$exe.sha256"
& $exe -WhatIf 2>&1 | Out-Host
$LASTEXITCODE
```

Exit code 0 means the default destination passed local checks. Run
`.\dist\TestSetup.exe --downloads` to download and verify both MSI packages.
The test deletes its temporary downloads without executing them. On a clean PC,
check the permission prompts, both wizards, first launch and sign-in behavior.

## Publish a version

Update `version` in `version.json` and optionally include `docs/releases/v<version>.md`
in the same change. On `main`, the [release workflow](../../.github/workflows/release.yml)
checks the version, runs version and installer tests, builds the installer and
creates the tag and GitHub release with the EXE, ZIP and two checksums.
GitHub generates notes if no matching notes file is present.

Versions ending in `-beta.N` are prereleases. The workflow skips existing
releases and drafts and stops if a tag already exists without a release.
To retry after a fix, use **Actions → Publicar YACS → Run workflow** on `main`.
