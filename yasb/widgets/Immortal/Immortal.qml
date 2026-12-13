import QtQuick
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: 36
    tooltip: "仙 · Immortal"
    Accessible.role: Accessible.StaticText
    Accessible.name: "Immortal"
    Text {
        anchors.centerIn: parent
        text: "仙"
        font.family: "Microsoft YaHei"
        font.pixelSize: 26
        font.weight: Font.DemiBold
        color: root.bar.theme.colors.textOnAccent
    }
}
