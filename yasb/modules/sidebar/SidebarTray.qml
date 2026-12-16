pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import "../../components" as Local

Button {
    id: root
    required property BarBase bar
    implicitWidth: 28
    implicitHeight: 28
    padding: 0
    hoverEnabled: true
    Accessible.name: "Bandeja del sistema"
    Accessible.expanded: panel.visible
    onClicked: panel.toggle()

    SystrayModel {
        id: tray
        screenName: root.bar.screenName
        showBattery: false
        showVolume: false
        showNetwork: false
        onMenuOpenChanged: {
            if (!menuOpen && panel.visible && !panel.window.active) panel.close()
        }
    }

    background: Rectangle {
        radius: 14
        color: root.down ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.18)
            : root.hovered || root.activeFocus ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12) : "transparent"
    }
    contentItem: Text {
        text: "\u203a"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 22
        color: root.bar.theme.colors.textOnAccent
        rotation: panel.visible ? 180 : 0
        Behavior on rotation { NumberAnimation { duration: 120 } }
    }

    Connections {
        target: root.Window.window
        function onVisibleChanged() { if (!root.Window.window?.visible) panel.hide() }
        function onXChanged() { panel.hide() }
        function onYChanged() { panel.hide() }
    }

    component TrayIcon: Item {
        id: icon
        required property int iconId
        required property string tip
        required property string source
        width: 34
        height: 34
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: tip
        Accessible.onPressAction: tray.click(iconId, Qt.LeftButton)
        Keys.onReturnPressed: tray.click(iconId, Qt.LeftButton)
        Keys.onSpacePressed: tray.click(iconId, Qt.LeftButton)

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: hover.hovered || icon.activeFocus
                ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12) : "transparent"
        }
        Image {
            anchors.centerIn: parent
            width: 18
            height: 18
            sourceSize: Qt.size(36, 36)
            source: icon.source
            smooth: true
        }
        HoverHandler { id: hover }
        TapHandler {
            id: tap
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onTapped: (point, mouseButton) => {
                if (mouseButton === Qt.LeftButton && tap.tapCount === 2) tray.doubleClick(icon.iconId)
                else tray.click(icon.iconId, mouseButton)
            }
        }
        ToolTip {
            popupType: Popup.Window
            visible: hover.hovered && icon.tip !== ""
            delay: 400
            text: icon.tip
        }
    }

    Local.SidePanel {
        id: panel
        ownerBar: root.bar
        docked: true
        anchor: root
        title: "Bandeja del sistema"
        pinned: tray.menuOpen
        readonly property int iconCount: pinnedIcons.count + otherIcons.count
        readonly property int columns: Math.max(1, Math.min(5, iconCount))
        readonly property int rows: Math.max(1, Math.ceil(iconCount / columns))
        width: Math.max(120, columns * 34) + 32
        height: rows * 34 + 16 + 2 * dockInset
        onWidthChanged: if (visible) placePanel()
        onHeightChanged: if (visible) placePanel()

        Grid {
            x: 16
            y: panel.dockInset + 8
            columns: panel.columns
            Repeater {
                id: pinnedIcons
                model: tray.pinnedIcons
                delegate: TrayIcon {}
            }
            Repeater {
                id: otherIcons
                model: tray.unpinnedIcons
                delegate: TrayIcon {}
            }
        }
        Label {
            anchors.centerIn: parent
            visible: panel.iconCount === 0
            text: "Sin iconos"
            color: root.bar.theme.colors.textOnAccent
        }
    }
}
