import QtQuick
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: Math.min(bar.height < 900 ? 112 : 140, appName.implicitWidth + 32)
    tooltip: tracker.window.title || tracker.text
    Accessible.role: Accessible.StaticText
    Accessible.name: tracker.text
    ActiveWindowTracker {
        id: tracker
        screenName: root.bar.screenName
        monitorExclusive: true
        label: "{win[app_name]}"
        noWindowLabel: "Escritorio"
    }
    Image {
        id: icon
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        width: 16; height: 16
        sourceSize: Qt.size(32, 32)
        source: tracker.icon
        visible: status === Image.Ready
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        text: "\ue7f4"
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 16
        color: root.bar.theme.colors.textOnAccent
        visible: icon.status !== Image.Ready
    }
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 26
        width: 18; height: root.height - 26
        Text {
            id: appName
            anchors.centerIn: parent
            width: parent.height; height: parent.width
            rotation: 90
            text: tracker.text
            textFormat: Text.PlainText
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: root.bar.theme.bar.font.family
            font.pixelSize: 12
            font.letterSpacing: 1
            color: root.bar.theme.colors.textOnAccent
        }
    }
}
