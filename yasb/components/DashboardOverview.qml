pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T
import Yasb
import Yasb.Bar

Item {
    id: root
    required property BarBase bar
    required property WeatherForecast weather
    signal dismissed()
    property int page: 0
    property date now: new Date()
    readonly property string icons: bar.theme.bar.iconFont.family

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.now = new Date()
            if (root.now.getSeconds() === 0) session.refresh()
        }
    }
    User { id: user }
    PowerSession { id: session; Component.onCompleted: refresh() }

    function uptime(seconds) {
        const days = Math.floor(seconds / 86400)
        const hours = Math.floor(seconds % 86400 / 3600)
        const mins = Math.floor(seconds % 3600 / 60)
        return days ? days + " d " + hours + " h" : (hours ? hours + " h " : "") + mins + " min"
    }

    Row {
        Repeater {
            model: [
                { name: "Dashboard", glyph: "\ueca5" },
                { name: "Media", glyph: "\ue8d6" },
                { name: "Rendimiento", glyph: "\uec4a" },
                { name: "Clima", glyph: "\ue753" }
            ]
            delegate: T.Button {
                id: tab
                required property var modelData
                required property int index
                width: 192
                height: 60
                hoverEnabled: true
                focusPolicy: Qt.StrongFocus
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.name
                Accessible.selected: root.page === index
                onClicked: root.page = index
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                background: Rectangle {
                    height: 55
                    radius: 12
                    color: tab.hovered || tab.visualFocus ? "#14ffffff" : "transparent"
                }
                contentItem: Column {
                    topPadding: 8
                    spacing: 3
                    opacity: root.page === tab.index ? 1 : 0.72
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tab.modelData.glyph
                        font.family: root.icons
                        font.pixelSize: 17
                        color: "white"
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tab.modelData.name
                        font.pixelSize: 15
                        color: "white"
                    }
                }
            }
        }
    }
    DashboardButton {
        anchors.right: parent.right
        width: 26; height: 26
        text: "Cerrar Dashboard"
        glyph: "\ue711"
        size: 11
        onClicked: root.dismissed()
    }
    Rectangle { y: 59; width: parent.width; height: 1; color: "#1affffff" }
    Rectangle {
        x: root.page * 192 + 57
        y: 57
        width: 78; height: 3; radius: 2
        color: "white"
        Behavior on x { NumberAnimation { duration: 145; easing.type: Easing.OutCubic } }
    }

    Item {
        y: 74
        width: 768; height: 410
        visible: root.page === 0
        Rectangle {
            x: 262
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

        Rectangle {
            y: 132
            width: 101; height: 278; radius: 16
            color: "#0affffff"
            Column {
                anchors.centerIn: parent
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: String(root.now.getHours() % 12 || 12).padStart(2, "0")
                    font.pixelSize: 34; font.weight: Font.Bold
                    color: "#cecece"
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 5
                    Repeater {
                        model: 3
                        Rectangle { width: 6; height: 6; radius: 3; color: "white" }
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(root.now, "mm")
                    font.pixelSize: 34; font.weight: Font.Bold
                    color: "#cecece"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.now.getHours() < 12 ? "AM" : "PM"
                    font.pixelSize: 21; font.weight: Font.Bold
                    color: "white"
                }
            }
        }
        DashboardCalendar { x: 112; y: 132; today: root.now }
    }

    DashboardWeather {
        y: 74
        weather: root.weather
        visible: root.page === 0 || expanded
        expanded: root.page === 3
        onRequested: root.page = 3
    }
    DashboardPerformance {
        x: expanded ? 0 : 470
        y: expanded ? 74 : 206
        visible: root.page === 0 || expanded
        expanded: root.page === 2
        onRequested: root.page = 2
    }
    DashboardMedia {
        x: expanded ? 0 : 586
        y: 74
        visible: root.page === 0 || expanded
        expanded: root.page === 1
    }
}
