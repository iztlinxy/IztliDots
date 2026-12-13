import QtQuick
import QtQuick.Controls
import Yasb.Bar

Button {
    id: root
    required property BarBase bar
    property string glyph: ""
    property string tooltip: ""
    implicitWidth: 32
    implicitHeight: 28
    hoverEnabled: true
    Accessible.name: tooltip
    ToolTip.visible: hovered && tooltip !== ""
    ToolTip.text: tooltip
    ToolTip.delay: 500
    background: Rectangle {
        color: root.down ? root.bar.theme.colors.pressed
            : root.hovered || root.activeFocus ? root.bar.theme.colors.hover : "transparent"
    }
    contentItem: Text {
        text: root.glyph
        color: root.enabled ? root.bar.theme.colors.text : root.bar.theme.colors.textDisabled
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
