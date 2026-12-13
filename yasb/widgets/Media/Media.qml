import Yasb
import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    tooltip: player.available ? [player.title, player.artist].filter(Boolean).join(" — ") : "Sin reproduccion"
    NowPlaying { id: player }
    Builtin.Media {
        bar: root.bar
        anchors.centerIn: parent
        settings.hideEmpty: false
        settings.showThumbnail: false
        settings.maxLabelWidth: 0
        settings.iconSize: 18
        settings.artworkBackground: false
        settings.imageRadius: 0
    }
}
