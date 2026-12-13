import QtQuick
import Yasb.Bar
import Yasb.Common

BackdropPopup {
    id: root
    required property BarBase ownerBar
    theme: ownerBar.theme
    side: ownerBar.edge === "top" ? "below" : ownerBar.edge === "bottom" ? "above"
        : ownerBar.edge === "right" ? "left" : "right"
    width: 300
    height: 240
    font: theme.bar.font
    backdropItem: surface

    function toggle() {
        if (visible) { close(); return }
        const origin = anchor.mapToGlobal(0, 0)
        const screen = anchor.Screen
        const gap = theme.popup.gap
        const px = ownerBar.edge === "left" ? origin.x + anchor.width + gap
            : ownerBar.edge === "right" ? origin.x - width - gap
            : origin.x + (anchor.width - width) / 2
        const py = ownerBar.edge === "top" ? origin.y + anchor.height + gap
            : ownerBar.edge === "bottom" ? origin.y - height - gap
            : origin.y + (anchor.height - height) / 2
        x = Math.round(Math.max(screen.virtualX + 8,
            Math.min(px, screen.virtualX + screen.width - width - 8)))
        y = Math.round(Math.max(screen.virtualY + 8,
            Math.min(py, screen.virtualY + screen.height - height - 8)))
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
