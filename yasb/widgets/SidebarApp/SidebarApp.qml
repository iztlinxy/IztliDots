import QtQuick
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: bar.height < 900 ? 112 : 156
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
        y: 8
        width: 20; height: 20
        sourceSize: Qt.size(20, 20)
        source: tracker.icon
        visible: status === Image.Ready
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8
        text: "\ue7f4"
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 20
        color: root.bar.theme.colors.textOnAccent
        visible: icon.status !== Image.Ready
    }
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 40
        width: 20; height: root.height - 48
        Text {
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
            color: root.bar.theme.colors.textOnAccent
        }
    }
}
