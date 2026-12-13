import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    tooltip: "Fondos de pantalla"
    Builtin.Wallpapers {
        bar: root.bar
        anchors.centerIn: parent
        // Empty uses the Windows Pictures folder, including its subfolders.
        settings.folders: []
        settings.iconSize: 18
        settings.animation: ""
        settings.animationDuration: 0
        settings.openDuration: 0
        settings.selectedScale: 1
        settings.orientation: "landscape"
    }
}
