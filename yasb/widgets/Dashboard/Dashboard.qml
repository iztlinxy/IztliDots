import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb.Bar
import Yasb.Common
import "../../components" as Local

Item {
    id: root
    required property BarBase bar
    property int hoverDelay: 180
    property int closeDelay: 450
    implicitWidth: Math.min(300, bar.width * 0.35)
    implicitHeight: 28
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Abrir Dashboard"
    Accessible.onPressAction: showPanel()
    Keys.onReturnPressed: showPanel()
    Keys.onSpacePressed: showPanel()

    function showPanel() {
        if (!root.Window.window?.visible) return
        closeTimer.stop()
        const screen = root.Screen
        const origin = root.bar.mapToGlobal(0, 0)
        panel.width = Math.min(1000, screen.width - 112)
        panel.height = Math.min(610, screen.height - 72)
        panel.x = Math.round(screen.virtualX + (screen.width - panel.width) / 2)
        // Join the 8 px visible line of the top frame, with a one-pixel overlap.
        panel.y = Math.round(origin.y + 7)
        if (!panel.visible) panel.open()
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 3
        width: 64; height: 3; radius: 2
        color: root.bar.theme.colors.selected
        opacity: trigger.containsMouse || panel.visible ? 1 : 0.45
    }
    MouseArea {
        id: trigger
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: { closeTimer.stop(); openTimer.restart() }
        onExited: { openTimer.stop(); closeTimer.restart() }
        onClicked: root.showPanel()
    }
    Timer { id: openTimer; interval: root.hoverDelay; onTriggered: root.showPanel() }
    Timer {
        id: closeTimer
        interval: root.closeDelay
        onTriggered: if (!trigger.containsMouse && !panelHover.hovered) panel.close()
    }
    Connections {
        target: root.Window.window
        function onVisibleChanged() {
            if (!root.Window.window?.visible) { openTimer.stop(); closeTimer.stop(); panel.hide() }
        }
        function onXChanged() { if (panel.visible) panel.hide() }
        function onYChanged() { if (panel.visible) panel.hide() }
    }
    Connections {
        target: Qt.application
        function onStateChanged() {
            if (Qt.application.state !== Qt.ApplicationActive) panel.close()
        }
    }

    BackdropPopup {
        id: panel
        title: "Dashboard"
        anchor: root
        theme: root.bar.theme
        font: root.bar.theme.bar.font
        backdropItem: surface
        pinned: true
        width: 1000
        height: 610
        Component.onDestruction: hide()

        Canvas {
            id: surface
            anchors.fill: parent
            readonly property color ink: root.bar.theme.bar.background
            onInkChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"), r = 24, w = width, h = height
                ctx.reset()
                ctx.fillStyle = ink
                ctx.beginPath()
                ctx.moveTo(0, 0)
                ctx.quadraticCurveTo(r, 0, r, r)
                ctx.lineTo(r, h - r)
                ctx.quadraticCurveTo(r, h, 2 * r, h)
                ctx.lineTo(w - 2 * r, h)
                ctx.quadraticCurveTo(w - r, h, w - r, h - r)
                ctx.lineTo(w - r, r)
                ctx.quadraticCurveTo(w - r, 0, w, 0)
                ctx.closePath()
                ctx.fill()
            }
            HoverHandler {
                id: panelHover
                onHoveredChanged: if (hovered) closeTimer.stop(); else closeTimer.restart()
            }
            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 40; anchors.rightMargin: 40
                anchors.topMargin: 12; anchors.bottomMargin: 18
                spacing: 12
                RowLayout {
                    Layout.fillWidth: true
                    Column {
                        Layout.preferredWidth: 150
                        spacing: 3
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "\ue80f"
                            font.family: root.bar.theme.bar.iconFont.family
                            font.pixelSize: 18
                            color: root.bar.theme.colors.textOnAccent
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Dashboard"
                            font.family: root.bar.theme.bar.font.family
                            font.pixelSize: 13
                            color: root.bar.theme.colors.textOnAccent
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 72; height: 2; radius: 1
                            color: root.bar.theme.colors.textOnAccent
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        id: closeButton
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 28
                        Accessible.name: "Cerrar Dashboard"
                        hoverEnabled: true
                        onClicked: panel.close()
                        contentItem: Text {
                            text: "\ue711"
                            font.family: root.bar.theme.bar.iconFont.family
                            font.pixelSize: 14
                            color: root.bar.theme.colors.textOnAccent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 12
                            color: closeButton.hovered ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12) : "transparent"
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.18) }
                Local.DashboardOverview {
                    bar: root.bar
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
        }
    }
}
