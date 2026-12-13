import QtQuick
import QtQuick.Controls
import Yasb.Bar

Rectangle {
    id: root
    required property BarBase bar
    property string caption: ""
    property real value: 0
    property string unit: "%"
    property real maximum: 100
    color: bar.theme.colors.card
    radius: 16
    Label {
        x: 20; y: 16
        text: root.caption
        color: root.bar.theme.colors.textSecondary
    }
    Label {
        x: 20; y: 44
        text: root.value.toFixed(1) + root.unit
        font.pixelSize: 32
        color: root.bar.theme.colors.accent
    }
    Rectangle {
        x: 20; y: parent.height - 24
        width: parent.width - 40; height: 5; radius: 2
        color: root.bar.theme.colors.divider
        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.value / Math.max(1, root.maximum)))
            height: parent.height; radius: 2
            color: root.bar.theme.colors.accent
        }
    }
}
