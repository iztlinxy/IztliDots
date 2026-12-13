import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    tooltip: "Notificaciones"
    Builtin.Notifications {
        bar: root.bar
        anchors.centerIn: parent
        settings.iconSize: 18
        settings.hideEmpty: false
    }
}
