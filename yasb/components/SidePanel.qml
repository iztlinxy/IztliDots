import QtQuick
import Yasb.Bar
import Yasb.Common

BackdropPopup {
    id: root
    required property BarBase ownerBar
    property bool docked: false
    property bool dockToBottom: false
    readonly property bool attached: docked && (ownerBar.edge === "left" || ownerBar.edge === "right")
    readonly property real dockInset: attached ? 22 : 0
    readonly property bool hovered: surfaceHover.hovered || dockedHover.hovered
    theme: ownerBar.theme
    side: ownerBar.edge === "top" ? "below" : ownerBar.edge === "bottom" ? "above"
        : ownerBar.edge === "right" ? "left" : "right"
    width: 300
    height: 240
    font: theme.bar.font
    backdropItem: attached ? dockedSurface : surface

    function toggle() {
        if (visible) { close(); return }
        showPanel()
    }

    function showPanel() {
        placePanel()
        if (!visible) open()
    }

    function placePanel() {
        const origin = anchor.mapToGlobal(0, 0)
        const screen = anchor.Screen
        const barOrigin = ownerBar.mapToGlobal(0, 0)
        const gap = theme.popup.gap
        const px = attached ? (ownerBar.edge === "left" ? barOrigin.x + ownerBar.width - 1 : barOrigin.x - width + 1)
            : ownerBar.edge === "left" ? origin.x + anchor.width + gap
            : ownerBar.edge === "right" ? origin.x - width - gap
            : origin.x + (anchor.width - width) / 2
        const py = ownerBar.edge === "top" ? origin.y + anchor.height + gap
            : ownerBar.edge === "bottom" ? origin.y - height - gap
            : origin.y + (anchor.height - height) / 2
        x = Math.round(attached ? px : Math.max(screen.virtualX + 8,
            Math.min(px, screen.virtualX + screen.width - width - 8)))
        const top = attached ? barOrigin.y : screen.virtualY + 8
        // minimal.qml paints an 8 px line along the bottom; overlap it by one pixel.
        const bottom = attached && dockToBottom ? screen.virtualY + screen.height - 8 + 1
            : attached ? barOrigin.y + ownerBar.height : screen.virtualY + screen.height - 8
        y = Math.round(Math.max(top, dockToBottom && attached ? bottom - height : Math.min(py, bottom - height)))
    }

    Connections {
        target: root.ownerBar.Window.window
        function onVisibleChanged() { if (!root.ownerBar.Window.window?.visible) root.hide() }
    }
    Component.onDestruction: hide()
    Connections {
        target: root
        function onWidthChanged() { if (root.visible && root.attached && root.dockToBottom) root.placePanel() }
        function onHeightChanged() { if (root.visible && root.attached && root.dockToBottom) root.placePanel() }
    }

    Rectangle {
        id: surface
        visible: !root.attached
        anchors.fill: parent
        color: root.theme.popup.background
        radius: root.theme.popup.radius
        border.width: 1
        border.color: root.theme.popup.border
        HoverHandler {
            id: surfaceHover
            parent: surface.parent
            enabled: root.visible && !root.attached
        }
    }
    Canvas {
        id: dockedSurface
        visible: root.attached
        anchors.fill: parent
        readonly property color ink: root.ownerBar.color
        onInkChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        HoverHandler {
            id: dockedHover
            parent: dockedSurface.parent
            enabled: root.visible && root.attached
        }
        onPaint: {
            const ctx = getContext("2d"), r = root.dockInset, w = width, h = height
            ctx.reset()
            if (root.ownerBar.edge === "right") { ctx.translate(w, 0); ctx.scale(-1, 1) }
            ctx.fillStyle = ink
            ctx.beginPath()
            ctx.moveTo(0, 0)
            ctx.quadraticCurveTo(0, r, r, r)
            if (root.dockToBottom) {
                ctx.lineTo(w - 2 * r, r)
                ctx.quadraticCurveTo(w - r, r, w - r, 2 * r)
                ctx.lineTo(w - r, h - r)
                ctx.quadraticCurveTo(w - r, h, w, h)
                ctx.lineTo(0, h)
            } else {
                ctx.lineTo(w - r, r)
                ctx.quadraticCurveTo(w, r, w, 2 * r)
                ctx.lineTo(w, h - 2 * r)
                ctx.quadraticCurveTo(w, h - r, w - r, h - r)
                ctx.lineTo(r, h - r)
                ctx.quadraticCurveTo(0, h - r, 0, h)
            }
            ctx.closePath()
            ctx.fill()
        }
    }
}
