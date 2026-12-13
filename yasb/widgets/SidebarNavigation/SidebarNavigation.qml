import QtQuick
import Yasb
import "../../components" as Local
import "../GlazeWorkspaces" as Workspaces

Local.BarItem {
    id: root
    implicitHeight: controls.implicitHeight + 12
    DoNotDisturb { id: dnd }
    AudioInput { id: microphone }
    Rectangle {
        anchors.centerIn: parent
        width: 32; height: root.height
        radius: 16
        color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.07)
    }
    Column {
        id: controls
        anchors.centerIn: parent
        spacing: 4
        Local.SidebarButton {
            bar: root.bar
            glyph: "\ue708"
            tooltip: dnd.active ? "Desactivar No molestar" : "Activar No molestar"
            enabled: dnd.available
            onClicked: dnd.toggle("priority")
            opacity: dnd.active ? 1 : 0.65
        }
        Local.SidebarButton {
            bar: root.bar
            glyph: microphone.muted ? "\uf781" : "\ue720"
            tooltip: microphone.muted ? "Activar microfono" : "Silenciar microfono"
            enabled: microphone.available
            onClicked: microphone.toggleMute()
            opacity: microphone.muted ? 0.5 : 0.85
        }
        Workspaces.GlazeWorkspaces { bar: root.bar; width: 28 }
    }
}
