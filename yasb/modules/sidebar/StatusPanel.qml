import QtQuick
import "../../components" as Local

Local.SidePanel {
    id: root
    default property alias panelContent: contentLayer.data
    property real reveal: 0

    docked: true
    dockToBottom: true
    enter: NumberAnimation {
        target: root
        property: "reveal"
        to: 1
        duration: root.theme.popup.openDuration
        easing.type: Easing.OutCubic
    }
    exit: NumberAnimation {
        target: root
        property: "reveal"
        to: 0
        duration: root.theme.popup.closeDuration
        easing.type: Easing.InCubic
    }
    onVisibleChanged: if (!visible) reveal = 0

    readonly property Item contentLayer: Item {
        id: contentLayer
        parent: root.backdropItem
        anchors.fill: parent

        Binding { target: root.backdropItem; property: "opacity"; value: root.reveal }
        Binding { target: root.backdropItem; property: "scale"; value: 0.85 + 0.15 * root.reveal }
        Binding {
            target: root.backdropItem
            property: "transformOrigin"
            value: root.dockToBottom ? Item.BottomLeft : Item.Left
        }
    }
    property Connections ownerWindow: Connections {
        target: root.ownerBar.Window.window
        function onXChanged() { root.hide() }
        function onYChanged() { root.hide() }
    }
}
