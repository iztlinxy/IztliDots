pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import "../../services"
import "../../settings"
import "../../components"

Column {
    id: root
    required property AudioOutput output
    required property AudioInput input
    required property DisplayBrightness display
    signal dismissed()
    spacing: 9

    WifiNetworks { id: wifi; watching: root.visible }
    BluetoothMonitor { id: bluetooth; watching: root.visible }
    DoNotDisturb { id: focusMode }

    Grid {
        columns: 2
        spacing: 8
        ActionTile {
            text: "Wi-Fi"
            glyph: "\ue701"
            selected: wifi.enabled
            enabled: wifi.available && !wifi.connecting
            onClicked: wifi.setEnabled(!wifi.enabled)
        }
        ActionTile {
            text: "Bluetooth"
            glyph: "\ue702"
            selected: bluetooth.radioOn
            enabled: !bluetooth.busy
            onClicked: bluetooth.setRadio(!bluetooth.radioOn)
        }
        ActionTile {
            text: "No molestar"
            glyph: "\ue7ed"
            enabled: focusMode.available
            selected: focusMode.active
            onClicked: focusMode.toggle("priority")
        }
        ActionTile {
            text: "Micrófono"
            glyph: selected ? "\ue720" : "\uf781"
            selected: root.input.available && !root.input.muted
            enabled: root.input.available
            onClicked: root.input.toggleMute()
        }
        ActionTile {
            text: selected ? "Sonido" : "Silenciado"
            glyph: selected ? "\ue767" : "\ue74f"
            selected: root.output.available && !root.output.muted
            enabled: root.output.available
            onClicked: root.output.toggleMute()
        }
        ActionTile {
            text: "Modo de juego"
            glyph: "\ue7fc"
            onClicked: root.openSettings("gaming-gamemode")
        }
    }
    Row {
        spacing: 8
        ActionTile {
            text: selected ? "Permitir reposo" : "Sin reposo 1 h"
            glyph: "\ue823"
            selected: Utilities.awake.running
            Accessible.name: selected ? "Permitir suspensión" : "Mantener pantalla y equipo activos una hora"
            onClicked: selected ? Utilities.awake.kill() : Utilities.awake.run()
        }
        ActionTile {
            text: "Recortes"
            glyph: "\ue8c8"
            Accessible.name: "Capturar o grabar con Recortes"
            onClicked: { root.dismissed(); Utilities.snippingTool.start() }
        }
    }
    Text {
        width: parent.width
        visible: !!text
        text: wifi.error || bluetooth.error || (Utilities.awake.error && Utilities.awake.error !== "Stopped"
            ? "No se pudo mantener el equipo activo." : "")
        textFormat: Text.PlainText
        color: Caelestia.error
        wrapMode: Text.WordWrap
    }
    LevelSlider {
        width: parent.width
        caption: root.output.deviceName || "Salida de audio"
        glyph: "\ue767"
        enabled: root.output.available
        muted: root.output.muted
        value: root.output.volume
        onMoved: root.output.setVolume(Math.round(value))
    }
    LevelSlider {
        width: parent.width
        caption: root.input.deviceName || "Micrófono"
        glyph: "\ue720"
        enabled: root.input.available
        muted: root.input.muted
        value: root.input.volume
        onMoved: root.input.setVolume(Math.round(value))
    }
    LevelSlider {
        width: parent.width
        caption: "Brillo"
        glyph: "\ue706"
        visible: root.display.available
        value: Math.max(0, root.display.brightness)
        onMoved: root.display.setBrightness(Math.round(value))
    }

    function openSettings(page: string) {
        root.dismissed()
        Qt.openUrlExternally("ms-settings:" + page)
    }

    Row {
        spacing: 8
        ActionTile { text: "VPN"; glyph: "\ue705"; onClicked: root.openSettings("network-vpn") }
        ActionTile { text: "Windows"; glyph: "\ue713"; onClicked: root.openSettings("") }
    }
}
