pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Yasb.Bar
import "../../components"
import "../../settings"

T.Button {
    id: root
    required property BarBase bar
    implicitHeight: 28
    implicitWidth: 28
    hoverEnabled: true
    Accessible.name: "Sesión y energía"
    Accessible.expanded: panel.visible
    onClicked: panel.toggle()
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    background: Rectangle {
        radius: 14
        color: root.hovered || root.visualFocus || panel.visible ? Caelestia.primaryContainer : "transparent"
    }
    contentItem: Text {
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "\ue7e8"
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 18
        color: Caelestia.primary
    }
    SidePanel {
        id: panel
        ownerBar: root.bar
        anchor: root
        title: "Sesión"
        docked: true
        dockToBottom: true
        width: 344 + dockInset
        height: actions.implicitHeight + 40 + dockInset
        onVisibleChanged: if (!visible) actions.pending = null
        SessionMenu {
            id: actions
            x: 20
            y: panel.dockInset + 18
            onDismissed: panel.close()
        }
    }
}
