import QtQuick
import QtQuick.Controls
import Yasb
import "../../components" as Local

Local.IconButton {
    id: root
    icon: "\ue7e8"
    tooltip: "Sesión y energía"
    onClicked: { panel.pendingAction = ""; panel.toggle() }

    PowerSession { id: session }

    Local.SidePanel {
        id: panel
        property string pendingAction: ""
        ownerBar: root.bar
        anchor: root
        height: 314
        Column {
            x: 24; y: 24; width: parent.width - 48
            spacing: 10
            Label { text: "Hasta luego"; font.pixelSize: 24; font.weight: Font.DemiBold; bottomPadding: 8 }
            Repeater {
                model: [ { action: "lock", label: "Bloquear" },
                    { action: "sleep", label: "Suspender" },
                    { action: "restart", label: "Reiniciar" },
                    { action: "shutdown", label: "Apagar" } ]
                delegate: Local.ActionButton {
                    required property var modelData
                    width: parent.width
                    theme: root.bar.theme
                    primary: panel.pendingAction === modelData.action
                    text: primary ? "Confirmar · " + modelData.label : modelData.label
                    onClicked: {
                        if (panel.pendingAction !== modelData.action) {
                            panel.pendingAction = modelData.action
                            return
                        }
                        panel.close()
                        session.run(modelData.action)
                    }
                }
            }
        }
    }
}
