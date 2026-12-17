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

    ControlCard {
        width: root.width
        glyph: "\ue823"
        title: "Mantener activo"
        subtitle: Utilities.awake.running ? "Reposo suspendido durante 1 hora" : "Suspensión normal"
        highlighted: Utilities.awake.running
        action: ActionTile {
            implicitWidth: 44
            iconOnly: true
            selected: Utilities.awake.running
            text: selected ? "Permitir reposo" : "Mantener pantalla y equipo activos una hora"
            glyph: selected ? "\ue711" : "\ue710"
            onClicked: selected ? Utilities.awake.kill() : Utilities.awake.run()
        }
    }
    RecordingCard {
        width: root.width
        onDismissed: root.dismissed()
    }

    component QuickToggle: ActionTile {
        width: Math.floor((toggles.width - (toggles.columns - 1) * toggles.spacing) / toggles.columns)
        iconOnly: true
    }

    Rectangle {
        width: root.width
        height: shortcuts.implicitHeight + 24
        radius: 22
        color: Caelestia.card

        Column {
            id: shortcuts
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            Text {
                text: "Accesos rápidos"
                color: Caelestia.text
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
            Grid {
                id: toggles
                width: parent.width
                columns: width >= 275 ? 6 : 3
                spacing: 6

                QuickToggle {
                    text: "Wi-Fi"
                    glyph: "\ue701"
                    selected: wifi.enabled
                    enabled: wifi.available && !wifi.connecting
                    onClicked: wifi.setEnabled(!wifi.enabled)
                }
                QuickToggle {
                    text: "Bluetooth"
                    glyph: "\ue702"
                    selected: bluetooth.radioOn
                    enabled: !bluetooth.busy
                    onClicked: bluetooth.setRadio(!bluetooth.radioOn)
                }
                QuickToggle {
                    text: "Micrófono"
                    glyph: selected ? "\ue720" : "\uf781"
                    selected: root.input.available && !root.input.muted
                    enabled: root.input.available
                    onClicked: root.input.toggleMute()
                }
                QuickToggle {
                    text: selected ? "Sonido" : "Silenciado"
                    glyph: selected ? "\ue767" : "\ue74f"
                    selected: root.output.available && !root.output.muted
                    enabled: root.output.available
                    onClicked: root.output.toggleMute()
                }
                QuickToggle {
                    text: "Modo de juego"
                    glyph: "\ue7fc"
                    onClicked: root.openSettings("gaming-gamemode")
                }
                QuickToggle {
                    text: "No molestar"
                    glyph: "\ue7ed"
                    enabled: focusMode.available
                    selected: focusMode.active
                    onClicked: focusMode.toggle("priority")
                }
            }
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
        width: parent.width
        spacing: 8
        ActionTile {
            width: (parent.width - 2 * parent.spacing) / 3
            text: "VPN"
            glyph: "\ue705"
            onClicked: root.openSettings("network-vpn")
        }
        ActionTile {
            width: (parent.width - 2 * parent.spacing) / 3
            text: "Windows"
            glyph: "\ue713"
            onClicked: root.openSettings("")
        }
        ActionTile {
            width: (parent.width - 2 * parent.spacing) / 3
            text: "Recortes"
            glyph: "\ue8c8"
            onClicked: { root.dismissed(); Utilities.snippingTool.start() }
        }
    }
}
