import QtQuick
import Yasb.Bar

Canvas {
    id: root
    required property BarBase ownerBar
    property bool dockToBottom: false
    readonly property real curve: 22
    // Overlap the frame's 8 px bottom edge by one pixel.
    readonly property real frameBottom: ownerBar.Screen.virtualY + ownerBar.Screen.height - 8 + 1
    readonly property color ink: ownerBar.color

    onInkChanged: requestPaint()
    onDockToBottomChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onVisibleChanged: if (visible) requestPaint()
    onPaint: {
        const ctx = getContext("2d"), w = width, h = height
        const r = Math.min(curve, w / 3, h / 2)
        ctx.reset()
        if (ownerBar.edge === "right") { ctx.translate(w, 0); ctx.scale(-1, 1) }
        ctx.fillStyle = ink
        ctx.beginPath()
        ctx.moveTo(0, 0)
        ctx.quadraticCurveTo(0, r, r, r)
        if (dockToBottom) {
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
