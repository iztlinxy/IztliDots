# YACS tasks

Work on one task at a time and wait for instructions before starting the next.

## Updates and installation

- [x] **01. Identify the local version.** Read and validate a YACS version without Git, Internet access or a desktop session.
- [x] **02. Prepare the installation package.** The installer includes a versioned ZIP, `version.json` and SHA-256 verification. Tests cover extraction and exclude personal files and maintenance scripts.
- [x] **03. Automate releases.** GitHub Actions validates the version on `main`, runs tests and publishes the tag, notes and files. Beta releases are marked as prereleases.
- [x] **04. Install on Windows.** The x64 wizard detects and downloads dependencies, supports a new folder and `-WhatIf`, and launches with isolated paths. Clean Windows validation remains in task 09.
- [ ] **05. Detect updates.** Compare version components, query the selected channel and handle network errors. Test that `0.10.0` follows `0.9.0`.
- [ ] **06. Prepare recovery.** Back up files and paths before changes. Test restoration without losing preferences, wallpapers or local changes.
- [ ] **07. Apply an update.** Validate the download, distinguish ZIP installations from Git clones, reload the desktop and restore the backup on failure.
- [ ] **08. Integrate Settings → Updates.** Show version, changes and progress. Allow update checks, notifications and installation confirmation.
- [ ] **09. Validate the full cycle.** Test clean installation, updates between versions and recovery from failures. Document the process.

## Desktop frame

- [ ] **10. Verify reserved space.** Test tiling, maximization and full screen across monitors and scales without duplicate margins.
- [ ] **11. Integrate Settings → Panels.** Allow border and margin adjustments, save preferences and restore defaults.

## 01 · Read the local version

Each copy contains [version.json](../version.json) at the root. The `version` field uses three numbers without leading zeros, such as `0.1.0`. Beta versions add a suffix such as `-beta.1`, which determines the channel. Git tags use the `v` prefix. The local version can exist before publication.

From the copy's root, run these PowerShell commands

```powershell
.\Scripts\Get-DotfilesVersion.ps1
.\Scripts\Get-DotfilesVersion.ps1 -ConfigRoot 'D:\OtherDots'
```

The first reads the copy containing the script. The second reads another folder. Missing files or invalid versions cause the query to fail without changing the dots.

Run `.\tests\test_version.ps1` to verify stable and beta versions and rejection of invalid manifests.
