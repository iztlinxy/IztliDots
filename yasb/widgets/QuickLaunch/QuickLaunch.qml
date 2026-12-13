import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    tooltip: "Buscar aplicaciones"
    Builtin.QuickLaunch {
        bar: root.bar
        anchors.centerIn: parent
        settings.iconSize: 18
        settings.githubNotifications.enabled: false
        settings.fileSearch.enabled: false
        settings.calculator.enabled: true
    }
}
