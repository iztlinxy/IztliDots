[YACS](../../README.md#overview) · [Installation](installation.md) · [Windows and shortcuts](glazewm.md) · [Development](development.md)

# Using the YASB desktop

## First shortcuts

**Alt + Space** opens the launcher and **Esc** closes it. Press **Alt + B**
for the dashboard or **Alt + C** for the control center. GlazeWM also binds
**Alt + S**. If it changes workspaces, use the gear or type `>settings` instead.
Some controls and action names are in Spanish.

## Panels and widgets

Each monitor has a frame that hides in full screen. The left and right edges
reserve 48 px and 8 px. The top and bottom edges each reserve 16 px for the
8 px line and the rounded inner corners.

- **Left edge.** Click the nine-dot grid to open the launcher. The active and hovered workspaces show their numbers. A monitor marks occupied workspaces and a dot marks empty ones. Click or scroll to switch. Hover over the vertical window title for a preview. The lower arrow opens the system tray with native menus.
- **Status.** The bell opens notifications. The keyboard indicator changes with Caps Lock. Hover or click to access audio, microphone, network, Bluetooth and power controls. Battery status is hidden on desktops without batteries. The microphone indicator starts disabled.
- **Session.** The bottom button offers lock, sleep, hibernation, sign out, restart and shutdown with confirmation. Hibernation requires Windows support.
- **Top edge.** Hover at the center or press **Alt + B**. Use the calendar arrows and click the title to return to the current month. The profile shows the Windows picture and uptime. Media controls follow the active session. Search for a city to see a seven-day forecast.
- **Performance.** Click CPU, RAM or disk rings for GPU, drives, network and battery details. CPU temperature requires a compatible LibreHardwareMonitor or OpenHardwareMonitor sensor. Closing the view stops hardware polling.
- **Right edge.** Hover or press **Alt + C** for notifications grouped by application and quick controls for Wi-Fi, Bluetooth, audio, microphone and Do Not Disturb. A hover-opened panel closes when the pointer leaves both the panel and trigger. Brightness depends on the display. Volume and brightness changes show a temporary overlay. Microphone feedback is optional. **Mantener activo** keeps the system and display awake for up to one hour.
- **Recording.** **Grabar** uses the active OBS scene and can launch OBS to record. Enable its local WebSocket server to pause, resume or stop from the panel. **Área → Recortes** opens Snipping Tool for region capture. **Grabaciones** lists recent OBS and Snipping Tool videos. Click a file to open it.
- **Background.** Enable the clock and visualizer independently in preferences. They run behind apps. Show Desktop or animated wallpapers can obscure them.

## Launcher

Type to filter, use the arrow keys and press Enter to select a result. Applications
are initially listed alphabetically.

| Input | Result |
| --- | --- |
| `>` | List actions. |
| `>wallpapers` or `>fondos` | Filter thumbnails and apply a wallpaper. |
| `>random` | Pick a random wallpaper. |
| `>settings` or `>personalizar` | Open preferences. |
| `>controls` | Open quick controls. |
| `>dashboard`, `>media`, `>performance`, `>weather` | Open the corresponding tab. |
| `@` | Find an open window. |
| `= 12 * 8` | Calculate an expression. |
| `~ 5 km to mi` | Convert units. |

## Personalization

**Wallpaper & Style** shows the current background. Use **Wallpapers** to
browse the library or choose a file. **Colours** selects pink, peach or sage.
Changing the wallpaper preserves your accent.

Create `yasb/.env` only when needed. If it exists, keep its other entries.
For a wallpaper library on drive D, add this line and run `yasbc reload`.

```dotenv
YASB_WALLPAPERS_PATH=D:/Wallpapers
```

YASB includes subfolders. Use forward slashes. The recording panel reads local
OBS settings. `OBS_PASSWORD` overrides the WebSocket password. `OBS_EXECUTABLE`
points to `obs64.exe` for a custom installation. Keep credentials and `.env` files local.

**Network** scans for Wi-Fi networks and displays the Ethernet connection.
**Connected devices** manages saved Bluetooth devices. **Audio** selects devices,
adjusts levels and controls mute. Use **App volumes** to refresh the application
list and mix sessions independently. **Updates** compares the local YACS version
with published YACS releases and links to the installer or ZIP. The sections
from **Plugins** through **About** are under development. User preferences
are stored in `%LOCALAPPDATA%\YASB\data\IztliDots\preferences.json`.

![Audio mixer with example devices](../previews/ajustes.png)

## Typography and icons

The installer and ZIP include [four fonts](../../yasb/fonts/). YASB loads them
from the configuration folder without installing them globally in Windows.
Application images in the launcher, system tray and active window remain intact.

In **Settings → Wallpaper & Style → Fonts**, you can choose the font for each
role. Changes apply immediately and are saved for the next session.
The list includes fonts loaded by YACS and those available in Windows.
The icon selector lists the available Material Symbols families.

| Role | Default font |
| --- | --- |
| Panels, titles, buttons and text fields | Google Sans Flex with `ROND` set to 25 |
| Clocks and workspace numbers | Rubik |
| Performance and network figures | CaskaydiaCove Nerd Font |
| Interface icons | Material Symbols Rounded |

[Typography.qml](../../yasb/settings/Typography.qml) defines families and variable
axes. Use `MaterialIcon { text: Symbols.settings }` to display a symbol.
The [catalog](../../yasb/settings/Symbols.qml) keeps Material codepoints separate
from the views. If you replace the font files, run `yasbc reload`.

## Architecture

| Folder | Responsibility |
| --- | --- |
| [settings](../../yasb/settings) | `Desktop.qml` holds defaults, signals and hotkeys. `Caelestia.qml` defines the palette. |
| [themes](../../yasb/themes) | `yasb.qml` maps colors to native widget roles. |
| [layouts](../../yasb/layouts) | `minimal.qml` places widget slots. The [frame helpers](../../yasb/components/frame) draw curves using per-monitor dimensions. |
| [widgets](../../yasb/widgets) | Entry points registered in [config.yaml](../../yasb/config.yaml). |
| [components](../../yasb/components) | `BarPopup` manages popups. `SidePanel` and `DockedSurface` anchor panels. `PopupHover` controls timing. |
| [sidebar](../../yasb/modules/sidebar) | Clock, tray, status, power profiles and session controls. |
| [dashboard](../../yasb/modules/dashboard) | Tabs, profile, calendar, weather, media and [performance](../../yasb/modules/dashboard/performance). |
| [controls](../../yasb/modules/controls) | Control center, shortcuts and level indicators. |
| [settings pages](../../yasb/modules/settings) | Settings creates pages on demand. Audio shares services with the control center. |
| [launcher](../../yasb/modules/launcher) | Search providers, actions, results and wallpaper choices. |
| [services](../../yasb/services) | Workspace catalog, hardware probes and Windows utilities. |

To add a widget, create `widgets/Name/Name.qml` with `required property BarBase bar`.
Register `Name` on an edge in the YAML. Keep views in `modules`, reusable controls
in `components` and system queries in `services`. Add boolean defaults to
`Desktop.options` and read them with `Desktop.enabled("key")`. Local preferences
override defaults. Reload with `yasbc reload` after module or `qmldir` changes.
Inspect `yasbc log` for errors and run `yasbc write-qml-ini` for local editor paths.

## Windows integration

The design draws on [Caelestia Shell](https://github.com/caelestia-dots/shell) and its
[M3Palette](https://github.com/caelestia-dots/shell/blob/main/services/Colours.qml).
Windows manages authentication, locking and notification banners. The bell
uses [YASB notifications](https://docs.yasb.dev/preview/services/service-notifications).
Game Mode and VPN open Windows Settings. The temporary awake mode uses
[SetThreadExecutionState](https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-setthreadexecutionstate).
YACS runs on Windows without Hyprland, Quickshell or Linux services.


