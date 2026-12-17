pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import "../../components" as Local

Button {
    id: root
    required property BarBase bar
    readonly property Bar frame: bar as Bar
    readonly property real titleBudget: frame ? Math.max(0, bar.height - bar.topPadding - bar.bottomPadding
        - 2 * Math.max(frame.topSlot.contentLength, frame.bottomSlot.contentLength) - 24) : bar.height * 0.22
    readonly property bool shown: tracker.hasWindow && titleBudget >= 56
    readonly property bool pointerWithin: hovered || panel.hovered || bridgeHover.hovered
    implicitWidth: 32
    implicitHeight: shown ? Math.min(240, titleBudget) : 0
    visible: shown
    enabled: shown
    padding: 0
    hoverEnabled: true
    Accessible.name: "Ventana activa: " + tracker.text
    Accessible.expanded: panel.visible
    onClicked: panel.visible ? panel.close() : showPreview()
    onHoveredChanged: {
        if (hovered && !panel.visible) openTimer.restart()
        else openTimer.stop()
    }
    onPointerWithinChanged: {
        if (pointerWithin) closeTimer.stop()
        else if (panel.visible) closeTimer.restart()
    }
    onShownChanged: if (!shown) panel.hide()

    ActiveWindowTracker {
        id: tracker
        screenName: root.bar.screenName
        monitorExclusive: false
        maxLength: 0
    }
    component WindowActions: Item { readonly property WindowList windows: WindowList {} }
    Loader {
        id: windowActions
        active: panel.visible
        sourceComponent: WindowActions {}
    }
    function showPreview() {
        if (!shown || panel.visible || !root.Window.window?.visible) return
        openTimer.stop()
        closeTimer.stop()
        const origin = root.mapToItem(root.bar, 0, 0)
        pointerBridge.width = Math.max(root.width, root.bar.width - origin.x + 1)
        panel.showWithoutFocus()
    }
    function activateWindow() {
        const hwnd = tracker.window.hwnd
        const actions = windowActions.item as WindowActions
        if (hwnd && actions) actions.windows.switchTo(hwnd)
        panel.close()
    }
    Timer { id: openTimer; interval: 180; onTriggered: root.showPreview() }
    Timer { id: closeTimer; interval: 250; onTriggered: if (!root.pointerWithin) panel.close() }
    Item {
        id: pointerBridge
        visible: panel.visible
        width: root.width; height: root.height
        HoverHandler { id: bridgeHover }
    }
    background: Rectangle {
        radius: 12
        color: root.hovered || root.visualFocus ? Qt.alpha(root.bar.theme.colors.text, 0.09) : "transparent"
    }
    contentItem: Item {
        Image {
            id: appIcon
            anchors.horizontalCenter: parent.horizontalCenter
            y: 4; width: 16; height: 16
            source: tracker.icon
            sourceSize: Qt.size(32, 32)
            asynchronous: true
        }
        Text {
            anchors.centerIn: appIcon
            visible: appIcon.status !== Image.Ready
            text: "\ue737"
            font.family: root.bar.theme.bar.iconFont.family
            font.pixelSize: 16
            color: root.bar.theme.colors.text
        }
        Item {
            y: 28; width: parent.width; height: Math.max(0, parent.height - y)
            Text {
                anchors.centerIn: parent
                width: parent.height; height: parent.width
                rotation: 90
                text: tracker.text
                textFormat: Text.PlainText
                font: root.bar.theme.bar.font
                color: root.bar.theme.colors.text
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }
    Connections {
        target: root.Window.window
        function onVisibleChanged() {
            if (!root.Window.window?.visible) { openTimer.stop(); closeTimer.stop(); panel.hide() }
        }
        function onXChanged() { panel.hide() }
        function onYChanged() { panel.hide() }
    }
    Local.SidePanel {
        id: panel
        ownerBar: root.bar
        anchor: root
        docked: true
        pinned: true
        title: "Vista previa de la ventana activa"
        width: Math.min(380, root.Screen.width - root.bar.width - 16)
        height: panelBody.implicitHeight + 24 + 2 * dockInset
        onHeightChanged: if (visible) placePanel()
        onVisibleChanged: if (!visible) { openTimer.stop(); closeTimer.stop() }
        Component.onCompleted: window.flags |= Qt.WindowDoesNotAcceptFocus

        function showWithoutFocus() {
            // Activating this window would make the tracker lose the app being previewed.
            placePanel()
            // Preserve SidePanel's docking side so the window's spare space stays off the bar.
            makeRoom()
            window.show()
        }

        Column {
            id: panelBody
            x: 12; y: panel.dockInset + 12
            width: panel.width - 24
            spacing: 12
            Button {
                width: parent.width; height: 44; padding: 0
                Accessible.name: "Activar " + tracker.text
                onClicked: root.activateWindow()
                background: Item {}
                contentItem: Item {
                    Image {
                        y: 6; width: 32; height: 32
                        source: tracker.icon
                        sourceSize: Qt.size(64, 64)
                        asynchronous: true
                    }
                    Column {
                        x: 44; width: parent.width - 68
                        Text {
                            width: parent.width
                            text: tracker.text
                            textFormat: Text.PlainText
                            font.pixelSize: 14
                            color: root.bar.theme.colors.text
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: tracker.window.app_name || tracker.window.process?.name || ""
                            textFormat: Text.PlainText
                            font.pixelSize: 12
                            color: Qt.alpha(root.bar.theme.colors.text, 0.7)
                            elide: Text.ElideRight
                        }
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\u203a"
                        font.pixelSize: 24
                        color: root.bar.theme.colors.text
                    }
                }
            }
            Rectangle {
                width: parent.width; height: Math.round(width * 9 / 16)
                radius: 6; color: root.bar.theme.colors.card
                Loader {
                    anchors.fill: parent
                    anchors.margins: 3
                    active: panel.visible && tracker.hasWindow
                    sourceComponent: WindowThumbnail { hwnd: tracker.window.hwnd || 0 }
                }
                TapHandler { onTapped: root.activateWindow() }
            }
        }
    }
}
