import QtQuick
import QtQuick.Controls
import Yasb.Bar

Item {
    id: root
    required property BarBase bar
    property string icon: ""
    property string tooltip: ""
    property bool highlighted: false
    property color tint: highlighted ? bar.theme.colors.textOnAccent : bar.theme.colors.textSecondary
    signal clicked()
    signal wheelMoved(real steps)

    implicitWidth: 44
    implicitHeight: 44
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: tooltip
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()

    Rectangle {
        anchors.centerIn: parent
        width: 42
        height: 42
        radius: root.highlighted ? 15 : 21
        color: root.highlighted ? root.bar.theme.colors.accent
            : mouse.containsMouse || root.activeFocus ? root.bar.theme.colors.hover : "transparent"
        scale: mouse.pressed ? 0.92 : 1
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 160 } }

        Text {
            anchors.centerIn: parent
            text: root.icon
            font.family: root.bar.theme.bar.iconFont.family
            font.pixelSize: 21
            color: root.tint
        }
    }

    ToolTip.visible: mouse.containsMouse && tooltip !== ""
    ToolTip.text: tooltip
    ToolTip.delay: 600

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onWheel: function(wheel) {
            if (wheel.angleDelta.y !== 0) {
                root.wheelMoved(wheel.angleDelta.y / 120)
                wheel.accepted = true
            } else wheel.accepted = false
        }
    }
}
