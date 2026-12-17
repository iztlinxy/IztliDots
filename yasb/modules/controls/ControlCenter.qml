pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import Yasb.Bar
import "../../settings"
import "../../components"

Item {
    id: root
    required property BarBase bar
    property bool showPreferences: false
    property bool hoverOpened: false
    width: bar.width
    height: bar.height

    function show(settings: bool, fromHover: bool) {
        if (!root.Window.window?.visible) return
        panelHover.cancel()
        showPreferences = settings
        hoverOpened = fromHover
        panel.showPanel()
    }

    Item {
        id: panelAnchor
        y: Math.round(root.height / 2)
        onYChanged: if (panel?.visible) panel.placePanel()
    }

    MouseArea {
        id: trigger
        x: 1
        width: Math.max(0, root.width - x)
        height: root.height
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }
    PopupHover {
        id: panelHover
        popup: panel
        enabled: root.Window.window?.visible ?? false
        triggerHovered: trigger.containsMouse
        panelHovered: panel.hovered
        closeOnLeave: root.hoverOpened
        onOpenRequested: root.show(false, true)
    }
    Hotkey {
        keys: Desktop.controlsKey
        screen: "active"
        onActivated: panel.visible ? panel.close() : root.show(false, false)
    }
    Connections {
        target: Desktop
        function onOpenControls(screenName: string, preferences: bool) {
            if (screenName === root.bar.screenName) root.show(preferences, false)
        }
    }
    SidePanel {
        id: panel
        anchor: panelAnchor
        ownerBar: root.bar
        dockToBottom: true
        pinned: root.hoverOpened
        onVisibleChanged: if (!visible) root.hoverOpened = false
        title: "Centro de control"
        width: Math.min(388, root.Screen.width - root.bar.width)
        height: root.showPreferences ? Math.min(fullHeight, panelContent.implicitHeight + 64) : fullHeight
        readonly property real fullHeight: Math.max(0, root.height - 2 * Desktop.frameLine + 1)
        Loader {
            id: panelContent
            x: panel.dockInset + 12
            y: 12
            width: Math.max(0, panel.width - x - 12)
            height: Math.max(0, panel.height - 24)
            active: panel.visible
            sourceComponent: ControlsPanel {
                showPreferences: root.showPreferences
                output: outputService
                input: inputService
                onBackRequested: root.showPreferences = false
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
