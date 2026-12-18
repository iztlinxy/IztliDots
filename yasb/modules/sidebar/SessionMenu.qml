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
    UiText {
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
                { action: "lock", label: "Bloquear", glyph: Symbols.lock },
                { action: "sleep", label: "Suspender", glyph: Symbols.bedtime },
                { action: "hibernate", label: "Hibernar", glyph: Symbols.mode_standby },
                { action: "signout", label: "Cerrar sesión", glyph: Symbols.logout },
                { action: "restart", label: "Reiniciar", glyph: Symbols.restart_alt },
                { action: "shutdown", label: "Apagar", glyph: Symbols.power_settings_new }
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
        ActionTile { text: "Cancelar"; glyph: Symbols.close; onClicked: root.pending = null }
        ActionTile {
            text: "Confirmar"
            glyph: Symbols.check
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
