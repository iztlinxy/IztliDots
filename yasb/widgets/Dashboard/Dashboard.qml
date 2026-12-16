pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import "../../settings"
import Yasb.Bar
import Yasb.Common
import "../../modules/dashboard" as Local

Item {
    id: root
    required property BarBase bar
    property int hoverDelay: Desktop.hoverDelay
    property int closeDelay: Desktop.closeDelay
    implicitWidth: Math.min(300, bar.width * 0.35)
    implicitHeight: 28
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Abrir Dashboard"
    Accessible.onPressAction: showPanel()
    Keys.onReturnPressed: showPanel()
    Keys.onSpacePressed: showPanel()

    WeatherForecast {
        id: forecast
        locationId: "weather"
        units: "metric"
        hideDecimal: true
        forecastDays: 7
    }

    Hotkey {
        keys: Desktop.dashboardKey
        screen: "active"
        onActivated: panel.visible ? panel.close() : root.showPanel()
    }
    Connections {
        target: Desktop
        function onOpenDashboard(screenName: string, page: int) {
            if (screenName === root.bar.screenName) root.showPanel(page)
        }
    }

    function showPanel(page = 0) {
        if (!root.Window.window?.visible) return
        closeTimer.stop()
        const screen = root.Screen
        const origin = trigger.mapToGlobal(0, trigger.height)
        // The 800 px body has a 24 px curve connecting each side to the frame.
        const factor = Math.min(1, (screen.width - 64) / 848, (screen.height - 56) / 514)
        panel.width = Math.floor(848 * factor)
        panel.height = Math.floor(514 * factor)
        panel.x = Math.round(screen.virtualX + (screen.width - panel.width) / 2)
        // The popup starts below the detection area, so it cannot steal its hover.
        panel.y = Math.ceil(origin.y)
        if (!panel.visible) panel.open()
        const overview = cards.item as Local.DashboardOverview
        if (overview) overview.page = page
    }

    MouseArea {
        id: trigger
        anchors.top: parent.top
        width: parent.width
        // Stay within the visible 8 px frame and leave the popup its own boundary.
        height: 7
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: { closeTimer.stop(); if (!panel.visible && Desktop.enabled("dashboardHover")) openTimer.restart() }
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
    BackdropPopup {
        id: panel
        title: "Dashboard"
        anchor: trigger
        theme: root.bar.theme
        font: root.bar.theme.bar.font
        backdropItem: surface
        pinned: true
        width: 848
        height: 514
        Component.onDestruction: hide()

        Canvas {
            id: surface
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"), r = 24 * width / 848, w = width, h = height
                ctx.reset()
                ctx.fillStyle = root.bar.theme.bar.background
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
            // Keep all six cards in proportion, including on small displays.
            Loader {
                id: cards
                anchors.centerIn: parent
                width: 768
                height: 484
                scale: Math.min(panel.width / 848, panel.height / 514)
                active: panel.visible
                sourceComponent: Local.DashboardOverview {
                    bar: root.bar
                    weather: forecast
                }
            }
        }
    }
}
