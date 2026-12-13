import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar

Item {
    id: root
    required property BarBase bar
    // Keep up to four Windows desktops in a compact vertical list.
    property int maximumVisible: 4
    readonly property int first: Math.max(0, Math.min(desktops.current - 2,
        desktops.desktops.length - maximumVisible))
    implicitWidth: 24
    implicitHeight: column.implicitHeight

    VirtualDesktops { id: desktops }
    Column {
        id: column
        anchors.centerIn: parent
        spacing: 2
        Repeater {
            model: desktops.desktops.slice(root.first, root.first + root.maximumVisible)
            delegate: Rectangle {
                id: dot
                required property var modelData
                readonly property bool active: modelData.number === desktops.current
                width: 24
                height: 24
                radius: 0
                color: active ? root.bar.theme.colors.selected : hover.containsMouse ? root.bar.theme.colors.hover : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: dot.modelData.number
                    font.pixelSize: 12
                    font.family: root.bar.theme.bar.font.family
                    color: dot.active ? root.bar.theme.colors.text : root.bar.theme.colors.textSecondary
                }
                ToolTip.visible: hover.containsMouse
                ToolTip.text: dot.modelData.name || "Escritorio " + dot.modelData.number
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: desktops.switchTo(dot.modelData.number)
                    onWheel: function(wheel) {
                        if (wheel.angleDelta.y > 0) desktops.step(-1)
                        else if (wheel.angleDelta.y < 0) desktops.step(1)
                    }
                }
            }
        }
    }
}
