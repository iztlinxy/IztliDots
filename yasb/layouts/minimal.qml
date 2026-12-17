pragma ComponentBehavior: Bound

import QtQuick
import Yasb.Bar
import "../components/frame" as Frame
import "../components/frame/FrameState" as Shared
import "../modules/controls" as Controls
import "../settings"

Bar {
    id: root
    color: vertical ? theme.bar.background : "transparent"
    border.width: 0
    radius: 0
    padding: edge === "left" ? Desktop.frameLine : 0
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
        active: root.edge === "right"
        sourceComponent: Controls.ControlCenter { bar: root }
    }

    Loader {
        parent: root.background
        anchors.fill: parent
        active: !root.vertical
        sourceComponent: Frame.FrameCorners { bar: root }
    }
}
