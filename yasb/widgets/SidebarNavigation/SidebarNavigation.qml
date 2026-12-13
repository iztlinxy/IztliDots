import QtQuick
import Yasb
import Yasb.Widgets as Builtin
import "../../components" as Local
import "../GlazeWorkspaces" as Workspaces

Local.BarItem {
    id: root
    implicitHeight: controls.implicitHeight + 12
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
        Builtin.QuickLaunch {
            bar: root.bar
            width: 28
            height: 22
            settings.iconSize: 15
            settings.textColor: root.bar.theme.colors.textOnAccent
            settings.placeholder: "Buscar aplicaciones..."
            settings.apps.enabled: true
            settings.fileSearch.enabled: false
            settings.githubNotifications.enabled: false
            settings.calculator.enabled: true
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
