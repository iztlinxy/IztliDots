import QtQuick
import QtQuick.Controls
import Yasb.Themes

Button {
    id: root
    required property Theme theme
    property bool primary: false
    implicitHeight: 42
    hoverEnabled: true
    background: Rectangle {
        radius: 15
        color: root.down ? root.theme.colors.pressed
            : root.hovered ? root.theme.colors.hover
            : root.primary ? root.theme.colors.selected : root.theme.colors.card
        Behavior on color { ColorAnimation { duration: 140 } }
    }
    contentItem: Text {
        text: root.text
        font: root.font
        color: root.enabled ? root.theme.colors.text : root.theme.colors.textDisabled
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
    }
}
