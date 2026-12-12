import QtQuick
import QtQuick.Controls
import Yasb.Bar

// Shared appearance for our local widgets. Services belong in each widget.
Item {
    id: root

    required property BarBase bar
    property alias text: label.text
    property color textColor: bar.theme.colors.text
    property real horizontalPadding: 6
    property real maximumWidth: 320

    implicitWidth: bar.vertical ? 48 : Math.min(label.implicitWidth + horizontalPadding * 2, maximumWidth)
    implicitHeight: bar.vertical ? 44 : label.implicitHeight

    Label {
        id: label
        anchors.fill: parent
        anchors.leftMargin: root.horizontalPadding
        anchors.rightMargin: root.horizontalPadding
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: root.bar.vertical ? Text.AlignHCenter : Text.AlignLeft
        elide: Text.ElideRight
        textFormat: Text.PlainText
        color: root.textColor
        font: root.bar.theme.bar.font
    }
}
