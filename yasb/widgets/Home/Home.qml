import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    tooltip: "Inicio: aplicaciones"
    Builtin.Launchpad {
        bar: root.bar
        anchors.centerIn: parent
        settings.icon: "\ue80f"
        settings.iconSize: 18
        settings.hotkey: ""
        settings.moveDuration: 0
        settings.groupDuration: 0
    }
}
