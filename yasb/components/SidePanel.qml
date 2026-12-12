import QtQuick
import Yasb.Bar
import Yasb.Common

BackdropPopup {
    id: root
    required property BarBase ownerBar
    theme: ownerBar.theme
    side: "right"
    width: 300
    height: 240
    font: theme.bar.font
    backdropItem: surface

    function toggle() {
        if (visible) { close(); return }
        const origin = anchor.mapToGlobal(0, 0)
        const screen = anchor.Screen
        x = Math.round(Math.min(origin.x + anchor.width + theme.popup.gap,
            screen.virtualX + screen.width - width - 8))
        y = Math.round(Math.max(screen.virtualY + 8,
            Math.min(origin.y + (anchor.height - height) / 2,
                screen.virtualY + screen.height - height - 8)))
        open()
    }

    Component.onDestruction: hide()

    Rectangle {
        id: surface
        anchors.fill: parent
        color: root.theme.popup.background
        radius: root.theme.popup.radius
        border.width: 1
        border.color: root.theme.popup.border
    }
}
