[YACS](../../README.md#english) · [Español](../es/installation.md) · [Panels](yasb.md) · [Windows and shortcuts](glazewm.md) · [Development](development.md)

# Install YACS on Windows 11 x64

## Check the installer

Save the EXE and the matching `.sha256` file from [GitHub Releases](https://github.com/iztlinxy/IztliDots/releases/latest)
in the same folder. The EXE contains the desktop configuration. Open PowerShell
in that folder and substitute the name of the version you downloaded.

```powershell
$exe = '.\YACS-Setup-v0.1.1-x64.exe'
$expected = ((Get-Content -LiteralPath "$exe.sha256" -Raw).Trim() -split '\s+')[0]
(Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -eq $expected
```

If the result is `False`, stop and check that both files belong to the same
release. A matching hash verifies file integrity. The installer is unsigned.

## First run

1. Run the EXE under your own account. You need Internet access if dependencies are missing.
2. Choose a **new folder**. The default is `%LOCALAPPDATA%\YACS`. **Elegir** adds a `YACS` subfolder to the location you pick. Setup stops if a destination or shortcut already exists.
3. To start YACS on sign-in, select **Abrir YACS al iniciar sesión en Windows**. Leave individual YASB and GlazeWM autostart options off to prevent competing instances.
4. Click **Instalar YACS**. Complete any dependency wizards using their default paths. Windows may ask for administrator permission. Installed dependencies remain if you cancel.
5. Close any YASB or GlazeWM instances started separately. Click **Abrir YACS** or open **Start → YACS**. Test **Alt + B** for the dashboard and **Alt + 2** for the second workspace.

The launcher sets `YASB_CONFIG_HOME`, `GLAZEWM_CONFIG_PATH` and `PATH` only for
its child processes. Your existing user variables stay intact. Preferences are
stored in `%LOCALAPPDATA%\YASB\data\IztliDots`.

## Dependencies

- [YASB 3 Dev with QML](https://github.com/amnweb/yasb/releases/tag/dev). Setup checks for YASB 3 and verifies the x64 MSI against the SHA-256 digest in the GitHub release metadata. Dev builds change over time. Setup stops if it finds YASB 2. Back up your settings before switching versions.
- [Standalone GlazeWM 3.10.1](https://github.com/glzr-io/glazewm/releases/tag/v3.10.1). Setup checks a pinned SHA-256 digest or reuses a compatible version from 3.10.1 through the rest of the 3.x series.
- OBS Studio, hardware sensors and personal wallpapers are optional and installed separately.

## Manual installation from GitHub or ZIP

Clone the repository using the [quick start](../../README.md#english) or extract
`YACS-v…zip` to a permanent location. Install both applications listed above.
Record any custom configuration variables before replacing them. Close both
apps and open PowerShell in the directory containing `yasb`, `glazewm` and `Scripts`.
Skip these commands if you already ran the block in the README.

```powershell
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot . -WhatIf
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot .
yasbc --config
yasbc start
glazewm start
```

`-WhatIf` previews the paths. The next command saves them for your account
and the current PowerShell session. `yasbc --config` should point to this
copy's `yasb` folder. On later sign-ins run the last two commands in a new
terminal. Manual installation does not create shortcuts.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Setup reports an existing folder or shortcut | Choose a new folder. Check the shortcut target before removing it. |
| An installed application is missing | Check its default path or `PATH`. Restart Windows if prompted and reopen Setup. |
| Panels are missing | Close independent instances, launch YACS again and check `yasbc log`. |
| Workspaces do not switch | Run `glazewm query monitors` and reload with **Alt + Shift + R**. |

## Removal

**Manual installation.** Restore the previous values of `YASB_CONFIG_HOME`
and `GLAZEWM_CONFIG_PATH` under Windows user environment variables. If they
were previously unset, remove only those pointing to this copy. Close both
apps before moving the configuration.

**Installer.** Close both apps. Use **Win + R** to open `shell:Programs` and
`shell:startup`. Remove only YACS shortcuts pointing to this installation.
Save any changes before removing the folder you chose. You can keep shared
dependencies or uninstall them under **Settings → Apps** if no longer needed.
