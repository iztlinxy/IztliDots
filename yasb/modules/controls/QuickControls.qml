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
    signal dismissed()
    signal settingsRequested()
    spacing: 10

    WifiNetworks { id: wifi; watching: root.visible }
    BluetoothMonitor { id: bluetooth; watching: root.visible }
    DoNotDisturb { id: focusMode }

    ControlCard {
        width: root.width
        glyph: Symbols.lightbulb
        title: "Mantener activo"
        subtitle: Utilities.awake.running ? "Suspensión desactivada por 1 h" : "Suspensión normal"
        highlighted: Utilities.awake.running
        action: ActionTile {
            id: stayAwake
            implicitWidth: 50
            implicitHeight: 30
            iconOnly: true
            selected: Utilities.awake.running
            text: selected ? "Permitir reposo" : "Mantener pantalla y equipo activos una hora"
            Accessible.role: Accessible.CheckBox
            Accessible.checked: selected
            onClicked: selected ? Utilities.awake.kill() : Utilities.awake.run()
            background: Rectangle {
                radius: height / 2
                color: stayAwake.selected ? Caelestia.primaryContainer : Caelestia.high
                border.width: stayAwake.visualFocus ? 1 : 0
                border.color: Caelestia.primary
            }
            contentItem: Item {
                Rectangle {
                    x: stayAwake.selected ? parent.width - width - 3 : 3
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: width
                    radius: width / 2
                    color: stayAwake.selected ? Caelestia.primary : Caelestia.outline
                    Behavior on x { NumberAnimation { duration: 145; easing.type: Easing.OutCubic } }
                    MaterialIcon {
                        anchors.centerIn: parent
                        text: stayAwake.selected ? Symbols.check : Symbols.close
                        font.pixelSize: 15
                        color: stayAwake.selected ? Caelestia.primaryInk : Caelestia.surface
                    }
                }
            }
        }
    }
    RecordingCard {
        width: root.width
        onDismissed: root.dismissed()
    }

    component QuickToggle: ActionTile {
        id: toggle
        width: (toggles.width - (toggles.columns - 1) * toggles.spacing) / toggles.columns
        iconOnly: true
        glyphColor: selected ? Caelestia.primaryInk : Caelestia.text
        background: Rectangle {
            radius: 12
            color: toggle.selected ? Caelestia.primary
                : toggle.down || toggle.hovered ? Caelestia.highest : Caelestia.low
            border.width: toggle.visualFocus ? 1 : 0
            border.color: toggle.selected ? Caelestia.primaryInk : Caelestia.primary
        }
    }

    Rectangle {
        width: root.width
        height: shortcuts.implicitHeight + 28
        radius: 20
        color: Caelestia.card

        Column {
            id: shortcuts
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            UiText {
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
                    glyph: Symbols.wifi
                    selected: wifi.enabled
                    enabled: wifi.available && !wifi.connecting
                    onClicked: wifi.setEnabled(!wifi.enabled)
                }
                QuickToggle {
                    text: "Bluetooth"
                    glyph: Symbols.bluetooth
                    selected: bluetooth.radioOn
                    enabled: !bluetooth.busy
                    onClicked: bluetooth.setRadio(!bluetooth.radioOn)
                }
                QuickToggle {
                    text: "Micrófono"
                    glyph: selected ? Symbols.mic : Symbols.mic_off
                    selected: root.input.available && !root.input.muted
                    enabled: root.input.available
                    onClicked: root.input.toggleMute()
                }
                QuickToggle {
                    text: "Ajustes"
                    glyph: Symbols.settings
                    onClicked: root.settingsRequested()
                }
                QuickToggle {
                    text: selected ? "Sonido" : "Silenciado"
                    glyph: selected ? Symbols.volume_up : Symbols.volume_off
                    selected: root.output.available && !root.output.muted
                    enabled: root.output.available
                    onClicked: root.output.toggleMute()
                }
                QuickToggle {
                    text: "No molestar"
                    glyph: Symbols.do_not_disturb_on
                    enabled: focusMode.available
                    selected: focusMode.active
                    onClicked: focusMode.toggle("priority")
                }
            }
        }
    }
    UiText {
        width: parent.width
        visible: !!text
        text: wifi.error || bluetooth.error || (Utilities.awake.error && Utilities.awake.error !== "Stopped"
            ? "No se pudo mantener el equipo activo." : "")
        textFormat: Text.PlainText
        color: Caelestia.error
        wrapMode: Text.WordWrap
    }
}
