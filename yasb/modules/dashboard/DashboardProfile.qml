pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Yasb

Rectangle {
    id: root
    required property string icons
    User { id: user }
    PowerSession { id: session; Component.onCompleted: refresh() }

    function uptime(seconds) {
        const days = Math.floor(seconds / 86400)
        const hours = Math.floor(seconds % 86400 / 3600)
        const mins = Math.floor(seconds % 3600 / 60)
        return days ? days + " d " + hours + " h" : (hours ? hours + " h " : "") + mins + " min"
    }
    Timer { interval: 60000; repeat: true; running: true; onTriggered: session.refresh() }
    width: 313; height: 121; radius: 30
    color: "#0affffff"
    Rectangle {
        x: 38; y: 15
        width: 91; height: 91; radius: 46
        color: "#12ffffff"
        Text {
            anchors.centerIn: parent
            visible: userPicture.status !== Image.Ready
            text: "\ue8fa"
            font.family: root.icons
            font.pixelSize: 35
            color: "#d0d0d0"
        }
        Item {
            anchors.fill: parent
            visible: userPicture.status === Image.Ready
            layer.enabled: visible
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: avatarMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
            Image {
                id: userPicture
                anchors.fill: parent
                source: user.picture
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Rectangle {
                id: avatarMask
                anchors.fill: parent
                radius: width / 2
                visible: false
                layer.enabled: true
            }
        }
        Rectangle {
            x: -19
            width: 42; height: 42; radius: 17
            color: "#dedede"
            rotation: -12
            Grid {
                anchors.centerIn: parent
                rotation: 12
                columns: 2
                spacing: 2
                Repeater {
                    model: 4
                    Rectangle { width: 9; height: 9; color: "#252525" }
                }
            }
        }
    }
    Rectangle {
        x: 139; y: 19
        width: Math.min(158, username.implicitWidth + 46)
        height: 34; radius: 17
        color: "#15ffffff"
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: "\ue7f4"
            font.family: root.icons
            font.pixelSize: 14
            color: "#dedede"
        }
        Text {
            id: username
            x: 31; width: parent.width - 42
            anchors.verticalCenter: parent.verticalCenter
            text: user.name || Environment.value("USERNAME") || "Windows"
            textFormat: Text.PlainText
            font.pixelSize: 15
            font.italic: true
            color: "#efefef"
            elide: Text.ElideRight
        }
    }
    Rectangle {
        x: 102; y: 77
        width: 42; height: 31; radius: 14
        color: "#aaa"
        Text {
            anchors.centerIn: parent
            text: "\ue823"
            font.family: root.icons
            font.pixelSize: 16
            color: "#242424"
        }
    }
    Text {
        x: 151; y: 81; width: 152
        text: "Activo " + root.uptime(session.uptime)
        elide: Text.ElideRight
        font.pixelSize: 15
        color: "#e0e0e0"
    }
}
