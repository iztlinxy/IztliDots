<h1 align="center">YACS</h1>
<p align="center"><strong>Yet Another Caelestia Style</strong> · Windows 11 x64</p>
<p align="center">
  <a href="#english">English</a> · <a href="#español">Español</a> ·
  <a href="https://github.com/iztlinxy/IztliDots/releases/latest">Download / Descargar</a> ·
  <a href="docs/licenses/notices.md">License / Licencia</a>
</p>
<p align="center">
  <img src="docs/previews/dashboard.png" width="800" alt="YACS dashboard / Panel superior de YACS">
  <br><sub>Alt + B · Sample data / Datos de ejemplo</sub>
</p>

## English

YACS brings a [Caelestia](https://github.com/caelestia-dots/shell)-inspired desktop to Windows.
YASB provides the panels and app launcher. GlazeWM tiles windows across nine workspaces.
Each monitor has its own frame that hides in full screen.

### Install with the Windows installer

1. [Open the latest release](https://github.com/iztlinxy/IztliDots/releases/latest) and download **YACS-Setup-v…-x64.exe** and its `.sha256` file. The installer is unsigned. [Check the download](docs/en/installation.md) before running it.
2. Choose a new folder and click **Instalar YACS**. The Spanish-language wizard downloads missing dependencies. Keep their default locations.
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

## Español

YACS es un escritorio para Windows inspirado en [Caelestia](https://github.com/caelestia-dots/shell).
YASB proporciona los paneles y el lanzador. GlazeWM organiza las ventanas en mosaico en nueve escritorios.
Cada monitor tiene un marco que se oculta en pantalla completa.

### Instalar con el asistente de Windows

1. [Abre la última publicación](https://github.com/iztlinxy/IztliDots/releases/latest) y descarga **YACS-Setup-v…-x64.exe** y su archivo `.sha256`. El instalador carece de firma digital. [Verifica la descarga](docs/es/installation.md) antes de ejecutarlo.
2. Elige una carpeta nueva y pulsa **Instalar YACS**. El asistente descarga las dependencias que falten. Conserva las ubicaciones predeterminadas de esas aplicaciones.
3. Cierra las instancias de YASB y GlazeWM que se hayan abierto por separado. Pulsa **Abrir YACS** o usa **Inicio → YACS**. Comprueba el panel superior con **Alt + B**.

### Instalar directamente desde GitHub

Para tener una copia editable, instala primero Git, [YASB 3 Dev con QML](https://github.com/amnweb/yasb/releases/tag/dev) y [GlazeWM 3.10.1](https://github.com/glzr-io/glazewm/releases/tag/v3.10.1). Cierra ambas aplicaciones. Pega este bloque en PowerShell desde la carpeta donde quieras guardar `IztliDots`. El script guarda `YASB_CONFIG_HOME` y `GLAZEWM_CONFIG_PATH` para tu cuenta de Windows.

```powershell
git clone https://github.com/iztlinxy/IztliDots.git
if ($LASTEXITCODE -eq 0) {
    .\IztliDots\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot .\IztliDots -ErrorAction Stop
    yasbc start
    glazewm start
}
```

**Alt + Espacio** abre el lanzador. Prueba `>settings` para abrir Ajustes, **Alt + C** para los controles y **Alt + 1…9** para cambiar de escritorio.

[Instalación y retirada](docs/es/installation.md) · [Paneles y ajustes](docs/es/yasb.md) · [Atajos de ventanas](docs/es/glazewm.md) · [Desarrollo y publicaciones](docs/es/development.md)

Cualquier persona puede usar, modificar y distribuir el trabajo original de YACS bajo la [licencia MIT](LICENSE).
Conserva los avisos al compartir copias. [Traducción al español](docs/licenses/MIT.es.txt) · [Créditos y archivos GPLv3](docs/licenses/notices.md#español).
