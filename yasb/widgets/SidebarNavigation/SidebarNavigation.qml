import QtQuick
import Yasb
import "../../components" as Local
import "../GlazeWorkspaces" as Workspaces

Local.BarItem {
    id: root
    implicitHeight: controls.implicitHeight
    AudioInput { id: microphone }
    Column {
        id: controls
        anchors.centerIn: parent
        spacing: 8
        Local.SidebarButton {
            anchors.horizontalCenter: parent.horizontalCenter
            bar: root.bar
            glyph: microphone.muted ? "\uf781" : "\ue720"
            tooltip: microphone.muted ? "Activar microfono" : "Silenciar microfono"
            enabled: microphone.available
            onClicked: microphone.toggleMute()
            opacity: microphone.muted ? 0.5 : 0.85
        }
        Workspaces.GlazeWorkspaces { bar: root.bar; width: 32 }
    }
}
