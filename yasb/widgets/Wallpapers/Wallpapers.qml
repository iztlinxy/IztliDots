import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    tooltip: "Fondos de pantalla"
    Builtin.Wallpapers {
        bar: root.bar
        anchors.centerIn: parent
        settings.folders: ["C:/Users/iztli/Pictures/wallpapers"]
        settings.iconSize: 18
        settings.animation: ""
        settings.animationDuration: 0
        settings.openDuration: 0
        settings.selectedScale: 1
        settings.orientation: "landscape"
    }
}
