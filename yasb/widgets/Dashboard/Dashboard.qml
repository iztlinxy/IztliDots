import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import Yasb.Bar
import Yasb.Common
import "../../components" as Local

Item {
    id: root
    required property BarBase bar
    property int hoverDelay: 180
    property int closeDelay: 450
    property int selectedTab: 0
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
        const origin = root.bar.mapToGlobal(0, 0)
        panel.width = Math.min(1000, screen.width - 112)
        panel.height = Math.min(610, screen.height - 72)
        panel.x = Math.round(screen.virtualX + (screen.width - panel.width) / 2)
        // Join the 8 px visible line of the top frame, with a one-pixel overlap.
        panel.y = Math.round(origin.y + 7)
        if (!panel.visible) panel.open()
    }

    WeatherForecast {
        id: weatherService
        locationId: "weather"
        units: "metric"
        forecastDays: 7
        updateInterval: 3600000
        hideDecimal: true
        timeFormat: "24h"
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
                    spacing: 8
                    Repeater {
                        model: [
                            { title: "Dashboard", glyph: "\ue80f" },
                            { title: "Media", glyph: "\ue8d6" },
                            { title: "Rendimiento", glyph: "\ue9d9" },
                            { title: "Clima", glyph: "\ue753" }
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
                                color: tab.hovered ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.08) : "transparent"
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 72; height: 2; radius: 1
                                    color: root.bar.theme.colors.textOnAccent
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
                                    color: root.bar.theme.colors.textOnAccent
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: tab.modelData.title
                                    font.family: root.bar.theme.bar.font.family
                                    font.pixelSize: 13
                                    color: root.bar.theme.colors.textOnAccent
                                }
                            }
                        }
                    }
                    Local.FlatButton {
                        bar: root.bar
                        glyph: "\ue711"
                        tooltip: "Cerrar"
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
                            color: parent.hovered ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12) : "transparent"
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.18) }
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Rectangle {
                        anchors.fill: parent
                        visible: root.selectedTab !== 0
                        radius: 22
                        color: root.bar.theme.popup.background
                    }
                    Loader {
                        anchors.fill: parent
                        anchors.margins: root.selectedTab === 0 ? 0 : 18
                        active: root.initialized
                        sourceComponent: [overview, media, performance, weatherPage, workspaces][root.selectedTab]
                    }
                }
            }
        }
    }
    Component {
        id: overview
        Local.DashboardOverview {
            bar: root.bar
            active: panel.visible
            weather: weatherService
            onWeatherRequested: root.selectedTab = 3
            onWorkspacesRequested: root.selectedTab = 4
        }
    }
    Component { id: media; Local.DashboardMedia { bar: root.bar; active: panel.visible } }
    Component { id: performance; Local.DashboardPerformance { bar: root.bar; active: panel.visible } }
    Component { id: weatherPage; Local.DashboardWeather { bar: root.bar; active: panel.visible; weather: weatherService } }
    Component { id: workspaces; Local.DashboardWorkspaces { bar: root.bar; active: panel.visible } }

}
