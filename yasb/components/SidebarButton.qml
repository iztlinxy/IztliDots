import QtQuick
import QtQuick.Controls
import Yasb.Bar

Button {
    id: root
    required property BarBase bar
    property string glyph: ""
    property string tooltip: ""
    implicitWidth: 28
    implicitHeight: 22
    hoverEnabled: true
    Accessible.name: tooltip
    ToolTip.visible: hovered && tooltip !== ""
    ToolTip.text: tooltip
    ToolTip.delay: 500
    background: Rectangle {
        radius: 10
        color: Qt.alpha(root.bar.theme.colors.textOnAccent, root.down ? 0.24 : root.hovered ? 0.12 : 0)
    }
    contentItem: Text {
        text: root.glyph
        color: root.bar.theme.colors.textOnAccent
        opacity: root.enabled ? 1 : 0.35
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 15
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
