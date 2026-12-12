import QtQuick
import QtQuick.Controls
import Yasb
import "../../components" as Local

Local.IconButton {
    id: root
    icon: "\ue80f"
    highlighted: true
    tooltip: "Aplicaciones y accesos"
    onClicked: panel.toggle()

    Process { id: launch }
    function run(command) {
        launch.command = command
        launch.run()
        panel.close()
    }

    Local.SidePanel {
        id: panel
        ownerBar: root.bar
        anchor: root
        height: 300
        Column {
            x: 24; y: 24; width: parent.width - 48
            spacing: 10
            Label { text: "Tu espacio"; font.pixelSize: 24; font.weight: Font.DemiBold }
            Label { text: "APLICACIONES Y ACCESOS"; font.pixelSize: 10; color: root.bar.theme.colors.textTertiary; bottomPadding: 8 }
            Local.ActionButton {
                width: parent.width; theme: root.bar.theme; primary: true
                text: "Todas las aplicaciones"
                onClicked: root.run(["explorer.exe", "shell:AppsFolder"])
            }
            Local.ActionButton {
                width: parent.width; theme: root.bar.theme
                text: "Explorador de archivos"
                onClicked: root.run(["explorer.exe"])
            }
            Local.ActionButton {
                width: parent.width; theme: root.bar.theme
                text: "Configuración de Windows"
                onClicked: root.run(["explorer.exe", "ms-settings:"])
            }
        }
    }
}
