import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    implicitWidth: Math.max(32, tray.implicitWidth)
    implicitHeight: Math.max(32, tray.implicitHeight)
    Builtin.Systray {
        id: tray
        bar: root.bar
        anchors.centerIn: parent
        settings.iconSize: 16
        settings.iconsPerRow: 5
    }
}
