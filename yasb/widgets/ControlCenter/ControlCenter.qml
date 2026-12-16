pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import Yasb.Bar
import "../../settings"
import "../../components"
import "../../modules/controls"

Item {
    id: root
    required property BarBase bar
    property bool preferences: false
    property bool autoClose: false
    implicitWidth: bar.width
    implicitHeight: Math.min(300, bar.height * 0.42)
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Centro de control"
    Accessible.expanded: panel.visible
    Accessible.onPressAction: toggle()
    Keys.onReturnPressed: toggle()
    Keys.onSpacePressed: toggle()

    function show(settings: bool, hover: bool) {
        if (!root.Window.window?.visible) return
        reveal.stop()
        dismiss.stop()
        preferences = settings
        autoClose = hover
        panel.showPanel()
    }
    function toggle() {
        if (panel.visible) panel.close()
        else show(false, false)
    }

    Hotkey {
        keys: Desktop.controlsKey
        screen: "active"
        onActivated: root.toggle()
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
            if (!root.Window.window?.visible) {
                reveal.stop()
                dismiss.stop()
                panel.hide()
            }
        }
        function onXChanged() { if (panel.visible) panel.hide() }
        function onYChanged() { if (panel.visible) panel.hide() }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 4; height: 46; radius: 2
        color: pointer.containsMouse || panel.visible ? Caelestia.primary : Caelestia.divider
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onEntered: {
            dismiss.stop()
            if (!panel.visible && Desktop.enabled("controlsHover")) reveal.restart()
        }
        onExited: { reveal.stop(); if (root.autoClose) dismiss.restart() }
        onClicked: root.toggle()
        onWheel: wheel => {
            if (!wheel.angleDelta.y) return
            const direction = Math.sign(wheel.angleDelta.y)
            if (wheel.modifiers & Qt.ShiftModifier) {
                if (brightnessService.available) brightnessService.setBrightness(brightnessService.brightness + direction * Desktop.brightnessStep)
            } else if (outputService.available) outputService.setVolume(outputService.volume + direction * Desktop.volumeStep)
        }
    }
    Timer { id: reveal; interval: Desktop.hoverDelay; onTriggered: root.show(false, true) }
    Timer {
        id: dismiss
        interval: Desktop.closeDelay
        onTriggered: if (root.autoClose && !pointer.containsMouse && !panel.hovered) panel.close()
    }

    SidePanel {
        id: panel
        anchor: root
        ownerBar: root.bar
        docked: true
        title: "Centro de control"
        width: 354
        height: Math.min(root.bar.height, 578)
        pinned: root.autoClose
        onHoveredChanged: {
            if (hovered) dismiss.stop()
            else if (root.autoClose) dismiss.restart()
        }
        Loader {
            x: 24
            y: panel.dockInset + 12
            width: 314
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
