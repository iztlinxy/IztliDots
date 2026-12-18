[YACS](../../README.md#overview) · [Installation](installation.md) · [Panels](yasb.md) · [Development](development.md)

# Window management with GlazeWM

[glazewm/config.yaml](../../glazewm/config.yaml) defines the layout.
YASB starts separately. Its `ignore` rule keeps the frame and panels out of the tiling layout.

| Shortcut | Action |
| --- | --- |
| Alt + arrows or H/J/K/L | Focus left, down, up or right. |
| Alt + Shift + arrows or H/J/K/L | Move the focused window. |
| Alt + 1…9 | Switch workspaces. Add Shift to send the window and follow it. |
| Alt + A / S / D | Previous, next or most recent workspace. |
| Alt + R | Resize with arrows or H/J/K/L. Enter or Esc exits resize mode. |
| Alt + F / M | Toggle full screen or minimize. |
| Alt + Shift + Space | Toggle floating mode. |
| Alt + T | Return a managed window to tiling. |
| Alt + Shift + R | Reload the configuration. |
| Alt + Shift + P | Pause or resume GlazeWM. |

**Alt + S** is also bound to Settings in YASB. If the shortcut changes
workspaces, use the control center gear or type `>settings` in the launcher.

## Workspaces and borders

Use quoted names such as `- name: '1'` in `workspaces`. Keep `keybindings`
in sync when adding or removing workspaces. The [workspace catalog](../../yasb/services/WorkspaceCatalog.qml)
checks the configured list every five seconds and merges it with open workspaces.

The `window_effects` section uses fixed colors matching the initial pink accent
and outline from [Caelestia.qml](../../yasb/settings/Caelestia.qml).
Changing the YASB accent affects the panels. To match window borders, edit
the YAML colors too and reload GlazeWM.

## Usable space inside the frame

1. Keep `reserve_space: true` on all four edges in [YASB](../../yasb/config.yaml). Each bar reserves its `thickness`. Top and bottom reserve 16 px each for the 8 px line and the rounded inner corners. Left and right reserve 48 and 8 px. Windows uses its [desktop toolbar area](https://learn.microsoft.com/en-us/windows/win32/shell/application-desktop-toolbars) for normal maximization.
2. The default `gaps.outer_gap` is −8 px above and below and 0 px on the sides. This brings tiled windows up to the visible lines. Set all four sides to `'0px'` to keep tiles inside the reserved area, or use positive values for more space. The 20 px `inner_gap` separates adjacent windows. See [GlazeWM's workspace calculation](https://github.com/glzr-io/glazewm/blob/v3.10.1/packages/wm/src/models/workspace.rs).
3. Run `yasbc reload` after bar changes. Press **Alt + Shift + R** for GlazeWM. Test a tiled window and a normally maximized window on each display.

**Alt + F** uses GlazeWM full screen. Set `window_behavior.state_defaults.fullscreen.maximized`
to `true` to request normal maximization where available. Apps with their own
full-screen mode and manually positioned floating windows can cross the frame.


