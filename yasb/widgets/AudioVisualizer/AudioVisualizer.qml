import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: 24
    tooltip: "Audio del sistema"
    Builtin.AudioVisualizer {
        bar: root.bar
        anchors.centerIn: parent
        settings.barCount: 8
        settings.barWidth: 2
        settings.barGap: 2
        settings.graphHeight: 20
        settings.framerate: 24
        settings.hideIdle: false
        settings.color: root.bar.theme.colors.textSecondary
    }
}
