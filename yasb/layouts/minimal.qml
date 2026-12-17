pragma ComponentBehavior: Bound

import QtQuick
import Yasb.Bar
import "FrameState" as Shared
import "../modules/controls" as Controls

Bar {
    id: root
    color: vertical ? theme.bar.background : "transparent"
    border.width: 0
    radius: 0
    padding: edge === "left" ? 8 : 0
    spacing: edge === "left" ? 6 : 0
    centerSlot.stretch: false
    // Keep the active window at the physical centre even when the footer is taller.
    centerSlot.y: root.vertical ? Math.round((root.height - root.topPadding - root.bottomPadding - root.centerSlot.height) / 2) : 0
    bottomSlot.y: root.vertical ? root.height - root.topPadding - root.bottomPadding - root.bottomSlot.height : 0

    function publishWidth() {
        Shared.FrameState.setWidth(screenName, edge, width)
    }
    Component.onCompleted: publishWidth()
    onWidthChanged: publishWidth()

    Loader {
        active: root.edge === "left"
        anchors.centerIn: root.centerSlot
        sourceComponent: Controls.ControlCenter { bar: root }
    }

    // The horizontal windows also paint the rounded inner corners of the frame.
    Canvas {
        id: corners
        parent: root.background
        anchors.fill: parent
        visible: !root.vertical
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            if (root.vertical) return
            const sides = Shared.FrameState.widths[root.screenName] || {}
            const w = width, h = height, edge = 8
            const left = sides.left || 48, right = sides.right || 8
            const r = Math.max(0, Math.min(20, h - edge))
            if (root.edge === "bottom") { ctx.translate(0, h); ctx.scale(1, -1) }
            ctx.fillStyle = root.theme.bar.background
            ctx.fillRect(0, 0, w, edge)
            ctx.fillRect(0, edge, left, h - edge)
            ctx.fillRect(w - right, edge, right, h - edge)
            ctx.beginPath()
            ctx.moveTo(left, edge)
            ctx.lineTo(left + r, edge)
            ctx.quadraticCurveTo(left, edge, left, edge + r)
            ctx.closePath()
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(w - right, edge)
            ctx.lineTo(w - right - r, edge)
            ctx.quadraticCurveTo(w - right, edge, w - right, edge + r)
            ctx.closePath()
            ctx.fill()
        }
        Connections {
            target: root.theme.bar
            function onBackgroundChanged() { corners.requestPaint() }
        }
        Connections {
            target: Shared.FrameState
            function onWidthsChanged() { corners.requestPaint() }
        }
    }
}
