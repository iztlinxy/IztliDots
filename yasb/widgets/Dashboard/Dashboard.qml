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
    property int selectedTab: 1
    property bool initialized: false
    implicitWidth: Math.min(300, bar.width * 0.35)
    implicitHeight: 28
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Abrir panel del escritorio"
    Accessible.onPressAction: showPanel()
    Keys.onReturnPressed: showPanel()
    Keys.onSpacePressed: showPanel()

    function showPanel() {
        if (!root.Window.window?.visible) return
        closeTimer.stop()
        initialized = true
        const screen = root.Screen
        const origin = root.mapToGlobal(0, root.height)
        panel.width = Math.min(960, screen.width - 96)
        panel.height = Math.min(460, screen.height - 100)
        panel.x = Math.round(screen.virtualX + (screen.width - panel.width) / 2)
        panel.y = Math.round(origin.y)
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
        onTriggered: {
            if (trigger.containsMouse || panelHover.hovered) return
            // A child popup, such as Quick Launch, keeps the main panel alive.
            if (!panel.window.active && Qt.application.state === Qt.ApplicationActive) restart()
            else panel.close()
        }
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
        title: "Panel del escritorio"
        anchor: root
        theme: root.bar.theme
        font: root.bar.theme.bar.font
        backdropItem: surface
        pinned: true
        width: 960
        height: 460
        Component.onDestruction: hide()

        Rectangle {
            id: surface
            anchors.fill: parent
            color: root.bar.theme.popup.background
            radius: 24
            border.width: 1
            border.color: root.bar.theme.colors.border
            HoverHandler {
                id: panelHover
                onHoveredChanged: if (hovered) closeTimer.stop(); else closeTimer.restart()
            }
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 16
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [
                            { title: "Resumen", glyph: "\ue80f" },
                            { title: "Media", glyph: "\ue8d6" },
                            { title: "Rendimiento", glyph: "\ue9d9" },
                            { title: "Escritorios", glyph: "\ue8a9" }
                        ]
                        delegate: Button {
                            id: tab
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            hoverEnabled: true
                            Accessible.name: modelData.title
                            onClicked: root.selectedTab = index
                            background: Rectangle {
                                radius: 10
                                color: tab.hovered ? root.bar.theme.colors.hover : "transparent"
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 44; height: 3; radius: 2
                                    color: root.bar.theme.colors.accent
                                    visible: root.selectedTab === tab.index
                                }
                            }
                            contentItem: Column {
                                spacing: 3
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: tab.modelData.glyph
                                    font.family: root.bar.theme.bar.iconFont.family
                                    font.pixelSize: 18
                                    color: root.bar.theme.colors.accent
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: tab.modelData.title
                                    font.family: root.bar.theme.bar.font.family
                                    font.pixelSize: 13
                                    color: root.bar.theme.colors.text
                                }
                            }
                        }
                    }
                    Local.FlatButton {
                        bar: root.bar
                        glyph: "\ue711"
                        tooltip: "Cerrar"
                        onClicked: panel.close()
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: root.bar.theme.colors.divider }
                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    active: root.initialized
                    sourceComponent: [overview, media, performance, workspaces][root.selectedTab]
                }
            }
        }
    }
    Component { id: overview; Local.DashboardOverview { bar: root.bar; active: panel.visible } }
    Component { id: media; Local.DashboardMedia { bar: root.bar; active: panel.visible } }
    Component { id: performance; Local.DashboardPerformance { bar: root.bar; active: panel.visible } }
    Component { id: workspaces; Local.DashboardWorkspaces { bar: root.bar; active: panel.visible } }
}
