import QtQuick
import Yasb.Common
import "../../components" as Local

Local.DockedSurface {
    id: root
    required property BackdropPopup popup
    required property Rectangle nativeSurface
    readonly property real inset: Math.max(0, Math.min(curve, Math.floor((popup.windowHeight - popup.height) / 2),
        popup.windowWidth - popup.width))

    dockToBottom: true
    anchors.fill: nativeSurface
    anchors.topMargin: -inset
    anchors.bottomMargin: -inset
    anchors.rightMargin: -inset
    // Stay behind the controls while sharing the native surface's enter and exit animation.
    z: -1

    function moveToFrame() {
        const origin = ownerBar.mapToGlobal(0, 0)
        popup.x = Math.round(origin.x + ownerBar.width - 1)
        popup.y = Math.round(Math.max(origin.y + inset, frameBottom - popup.height - inset))
    }

    Binding { target: root.nativeSurface; property: "color"; value: "transparent" }
    Binding { target: root.nativeSurface; property: "border.width"; value: 0 }
    Binding { target: root.nativeSurface; property: "transformOrigin"; value: Item.BottomLeft }

    Component.onCompleted: popup.side = "right"
    Connections {
        target: root.popup
        function onXChanged() { root.moveToFrame() }
        function onYChanged() { root.moveToFrame() }
        function onHeightChanged() { if (root.popup.visible) root.moveToFrame() }
        function onSideChanged() {
            // The curves extend into the popup's spare window space above and below its content.
            if (root.popup.side !== "right") root.popup.side = "right"
        }
    }
    onInsetChanged: if (popup.visible) moveToFrame()
}
