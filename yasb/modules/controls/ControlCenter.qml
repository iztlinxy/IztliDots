pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import Yasb.Bar
import "../../settings"
import "../../components"

Item {
    id: root
    required property BarBase bar
    property bool preferences: false

    function show(settings: bool) {
        if (!root.Window.window?.visible) return
        preferences = settings
        panel.showPanel()
    }

    Hotkey {
        keys: Desktop.controlsKey
        screen: "active"
        onActivated: panel.visible ? panel.close() : root.show(false)
    }
    Connections {
        target: Desktop
        function onOpenControls(screenName: string, preferences: bool) {
            if (screenName === root.bar.screenName) root.show(preferences)
        }
    }
    Connections {
        target: root.Window.window
        function onXChanged() { if (panel.visible) panel.hide() }
        function onYChanged() { if (panel.visible) panel.hide() }
    }

    SidePanel {
        id: panel
        anchor: root
        ownerBar: root.bar
        docked: true
        dockToBottom: true
        title: "Centro de control"
        width: Math.min(388, root.Screen.width - root.bar.width)
        height: Math.min(root.bar.height, 588)
        Loader {
            x: panel.dockInset + 14
            y: panel.dockInset + 12
            width: panel.width - x - 14
            height: panel.height - 2 * y
            active: panel.visible
            sourceComponent: ControlsPanel {
                preferences: root.preferences
                output: outputService
                input: inputService
                display: brightnessService
                onDismissed: panel.close()
            }
        }
    }

    // Do not announce the first device enumeration as a user change.
    Timer { id: startup; interval: 1400; running: true }
    LevelOsd {
        id: osd
        trigger: root
        suppressed: startup.running || panel.visible
    }
    AudioOutput {
        id: outputService
        onVolumeChanged: if (available) osd.announce("Volumen", muted ? "\ue74f" : "\ue767", volume, muted)
    }
    AudioInput {
        id: inputService
        onVolumeChanged: if (available && Desktop.enabled("micOsd"))
            osd.announce("Micrófono", muted ? "\uf781" : "\ue720", volume, muted)
    }
    DisplayBrightness {
        id: brightnessService
        window: root.Window.window
        pollInterval: 5
        property int previousLevel: -1
        onChanged: {
            if (available && previousLevel >= 0 && brightness !== previousLevel)
                osd.announce("Brillo", "\ue706", brightness, false)
            previousLevel = available ? brightness : -1
        }
    }
}
