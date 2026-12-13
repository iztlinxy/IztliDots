import QtQuick
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: 36
    tooltip: player.available ? [player.title, player.artist].filter(Boolean).join(" — ") : "Sin reproduccion"
    NowPlaying { id: player }
    Image {
        id: cover
        anchors.centerIn: parent
        width: 32
        height: 32
        source: player.thumbnail
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectCrop
        visible: status === Image.Ready
    }
    Text {
        anchors.centerIn: parent
        text: "\ue8d6"
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 22
        color: root.bar.theme.colors.textDisabled
        visible: cover.status !== Image.Ready
    }
}
