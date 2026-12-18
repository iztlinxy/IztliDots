<h1 align="center">YACS</h1>
<p align="center"><strong>Yet Another Caelestia Style</strong> · Windows 11 x64</p>
<p align="center">
  
  <a href="https://github.com/iztlinxy/IztliDots/releases/latest">Download</a> ·
  <a href="docs/licenses/notices.md">License</a>
</p>
<p align="center">
  <img src="docs/previews/dashboard.png" width="800" alt="YACS dashboard">
  <br><sub>Alt + B · Sample data</sub>
</p>

## Overview

YACS brings a [Caelestia](https://github.com/caelestia-dots/shell)-inspired desktop to Windows.
YASB provides the panels and app launcher. GlazeWM tiles windows across nine workspaces.
Each monitor has its own frame that hides in full screen.

### Install with the Windows installer

1. [Open the latest release](https://github.com/iztlinxy/IztliDots/releases/latest) and download **YACS-Setup-v…-x64.exe** and its `.sha256` file. The installer is unsigned. [Check the download](docs/en/installation.md) before running it.
2. Install YASB and GlazeWM separately if needed. Choose a new folder and click **Instalar YACS**. The wizard reports detected dependencies.
3. Close any separate YASB and GlazeWM instances. Click **Abrir YACS** or open **Start → YACS**. Press **Alt + B** to check the dashboard.

### Install directly from GitHub

For an editable copy, install Git, [YASB 3 Dev with QML](https://github.com/amnweb/yasb/releases/tag/dev) and [GlazeWM 3.10.1](https://github.com/glzr-io/glazewm/releases/tag/v3.10.1) first. Close both apps. Paste this block into PowerShell from the folder that will contain `IztliDots`. It saves `YASB_CONFIG_HOME` and `GLAZEWM_CONFIG_PATH` for your Windows account.

```powershell
git clone https://github.com/iztlinxy/IztliDots.git
if ($LASTEXITCODE -eq 0) {
    .\IztliDots\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot .\IztliDots -ErrorAction Stop
    yasbc start
    glazewm start
}
```

**Alt + Space** opens the launcher. Try `>settings` for preferences, **Alt + C** for controls and **Alt + 1…9** to switch workspaces.

[Installation and removal](docs/en/installation.md) · [Panels and settings](docs/en/yasb.md) · [Window shortcuts](docs/en/glazewm.md) · [Development and releases](docs/en/development.md)

Anyone may use, change and distribute original YACS work under the [MIT License](LICENSE).
Keep the notices when sharing copies. [Third-party credits and GPLv3 files](docs/licenses/notices.md#english).


