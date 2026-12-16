pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import "../../components"
import "../../settings"

Column {
    id: root
    signal dismissed()
    property var pending: null
    spacing: 10
    PowerSession { id: session }
    Text {
        text: root.pending ? "¿" + root.pending.label + "?" : "Sesión"
        color: Caelestia.primary
        font.pixelSize: 20
        font.weight: Font.DemiBold
    }
    Grid {
        columns: 2
        spacing: 8
        visible: !root.pending
        Repeater {
            model: [
                { action: "lock", label: "Bloquear", glyph: "\ue72e" },
                { action: "sleep", label: "Suspender", glyph: "\ue708" },
                { action: "hibernate", label: "Hibernar", glyph: "\ue823" },
                { action: "signout", label: "Cerrar sesión", glyph: "\uf3b1" },
                { action: "restart", label: "Reiniciar", glyph: "\ue777" },
                { action: "shutdown", label: "Apagar", glyph: "\ue7e8" }
            ]
            delegate: ActionTile {
                required property var modelData
                glyph: modelData.glyph
                text: modelData.label
                danger: modelData.action === "shutdown"
                onClicked: root.pending = modelData
            }
        }
    }
    Row {
        spacing: 8
        visible: !!root.pending
        ActionTile { text: "Cancelar"; glyph: "\ue711"; onClicked: root.pending = null }
        ActionTile {
            text: "Confirmar"
            glyph: "\ue73e"
            selected: true
            onClicked: {
                if (!root.pending) return
                const action = root.pending.action
                root.dismissed()
                session.run(action)
            }
        }
    }
}
