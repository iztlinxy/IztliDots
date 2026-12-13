import QtQuick
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitWidth: controls.implicitWidth
    implicitHeight: controls.implicitHeight
    NowPlaying { id: player }
    Row {
        id: controls
        anchors.centerIn: parent
        spacing: 2
        Local.FlatButton {
            bar: root.bar
            glyph: "\ue892"
            tooltip: "Anterior"
            enabled: player.available && player.canPrevious
            onClicked: player.previous()
        }
        Local.FlatButton {
            bar: root.bar
            glyph: player.playing ? "\ue769" : "\ue768"
            tooltip: player.playing ? "Pausar" : "Reproducir"
            enabled: player.available && player.canPlayPause
            onClicked: player.playPause()
        }
        Local.FlatButton {
            bar: root.bar
            glyph: "\ue893"
            tooltip: "Siguiente"
            enabled: player.available && player.canNext
            onClicked: player.next()
        }
    }
}
