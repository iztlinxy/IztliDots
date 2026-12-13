import QtQuick
import QtQuick.Controls
import Yasb.Bar

Button {
    id: root
    required property BarBase bar
    property bool primary: false
    implicitHeight: 38
    implicitWidth: Math.max(80, label.implicitWidth + 28)
    hoverEnabled: true
    background: Rectangle {
        radius: 10
        color: root.down ? root.bar.theme.colors.pressed
            : root.hovered || root.activeFocus ? root.bar.theme.colors.hover
            : root.primary ? root.bar.theme.colors.accent : root.bar.theme.colors.card
        border.width: root.activeFocus ? 1 : 0
        border.color: root.bar.theme.colors.accent
    }
    contentItem: Text {
        id: label
        text: root.text
        font.family: root.bar.theme.bar.font.family
        font.pixelSize: 13
        color: !root.enabled ? root.bar.theme.colors.textDisabled
            : root.primary ? root.bar.theme.colors.textOnAccent : root.bar.theme.colors.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
