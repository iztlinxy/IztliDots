pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import Yasb.Bar
import "../../settings"
import "../../components"

Item {
    id: root
    required property BarBase bar
    property string page: "quick"
    property bool hoverOpened: false
    width: bar.width
    height: bar.height

    function show(settings: bool, fromHover: bool) {
        if (!root.Window.window?.visible) return
        openTimer.stop()
        closeTimer.stop()
        page = settings ? "preferences" : "quick"
        hoverOpened = fromHover
        panel.showPanel()
    }

    function updateCloseTimer() {
        if (hoverOpened && panel.visible && !trigger.containsMouse && !panel.hovered) closeTimer.restart()
        else closeTimer.stop()
    }

    Item {
        id: panelAnchor
        y: Math.max(0, root.height - 16)
        onYChanged: if (panel?.visible) panel.placePanel()
    }

    MouseArea {
        id: trigger
        x: 1
        y: Math.floor(root.height * 2 / 3)
        width: Math.max(0, root.width - x)
        height: root.height - y
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        onEntered: {
            closeTimer.stop()
            if (!panel.visible) openTimer.restart()
        }
        onExited: {
            openTimer.stop()
            root.updateCloseTimer()
        }
    }
    Timer {
        id: openTimer
        interval: Desktop.hoverDelay
        onTriggered: if (trigger.containsMouse && !panel.visible) root.show(false, true)
    }
    Timer {
        id: closeTimer
        interval: Desktop.closeDelay
        onTriggered: if (root.hoverOpened && !trigger.containsMouse && !panel.hovered) panel.close()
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
    Connections {
        target: root.Window.window
        function onVisibleChanged() {
            if (root.Window.window?.visible) return
            openTimer.stop()
            closeTimer.stop()
        }
        function onXChanged() { if (panel.visible) panel.hide() }
        function onYChanged() { if (panel.visible) panel.hide() }
    }

    SidePanel {
        id: panel
        anchor: panelAnchor
        ownerBar: root.bar
        docked: true
        dockToBottom: true
        pinned: root.hoverOpened
        onHoveredChanged: root.updateCloseTimer()
        onVisibleChanged: {
            if (visible) return
            root.hoverOpened = false
            closeTimer.stop()
        }
        title: "Centro de control"
        width: Math.min(388, root.Screen.width - root.bar.width)
        height: Math.max(0, Math.min(root.height - 16, panelContent.implicitHeight + 2 * panelContent.y))
        Loader {
            id: panelContent
            x: panel.dockInset + 12
            y: panel.dockInset + 10
            width: Math.max(0, panel.width - x - 12)
            height: panel.height - 2 * y
            active: panel.visible
            sourceComponent: ControlsPanel {
                page: root.page
                output: outputService
                input: inputService
                display: brightnessService
                onPageRequested: page => root.page = page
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
