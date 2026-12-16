pragma ComponentBehavior: Bound

import QtQuick
import "../../settings"

Rectangle {
    id: root
    required property date now
    width: 101; height: 278; radius: 16
    color: Caelestia.card
    Column {
        anchors.centerIn: parent
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: String(root.now.getHours() % 12 || 12).padStart(2, "0")
            font.pixelSize: 34; font.weight: Font.Bold
            color: Caelestia.primary
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 5
            Repeater {
                model: 3
                Rectangle { width: 6; height: 6; radius: 3; color: Caelestia.text }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "mm")
            font.pixelSize: 34; font.weight: Font.Bold
            color: Caelestia.primary
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.now.getHours() < 12 ? "AM" : "PM"
            font.pixelSize: 21; font.weight: Font.Bold
            color: Caelestia.text
        }
    }
}
