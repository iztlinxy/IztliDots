pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../components"
import "../../services"
import "../../settings"

ControlCard {
    id: root
    signal dismissed()
    readonly property bool connected: Utilities.recorder.connected
    readonly property bool recording: connected && Boolean(Utilities.recorder.recording.active)
    readonly property bool paused: recording && Boolean(Utilities.recorder.recording.paused)

    glyph: "\ue7c8"
    title: "Grabación de pantalla"
    subtitle: connected ? (Utilities.recorder.scene || "Escena activa de OBS") : "Selecciona un área con Recortes"
    highlighted: recording
    action: recording ? null : startButton
    details: recording ? transport : connected ? regionButton : null

    function openRegion() {
        dismissed()
        Utilities.openScreenRecorder()
    }

    function clock(milliseconds: real): string {
        const seconds = Math.floor(Math.max(0, milliseconds) / 1000)
        const hours = Math.floor(seconds / 3600)
        const minutes = Math.floor(seconds / 60) % 60
        const remainder = String(seconds % 60).padStart(2, "0")
        return hours > 0 ? `${hours}:${String(minutes).padStart(2, "0")}:${remainder}` : `${minutes}:${remainder}`
    }

    Component {
        id: startButton
        ActionTile {
            implicitWidth: 90
            text: root.connected ? "Grabar" : "Área"
            glyph: "\ue7c8"
            Accessible.name: root.connected ? "Iniciar grabación en OBS" : "Grabar un área con Recortes"
            onClicked: root.connected ? Utilities.recorder.toggleRecord() : root.openRegion()
        }
    }
    Component {
        id: regionButton
        ActionTile {
            text: "Área con Recortes"
            glyph: "\ue8c8"
            height: 36
            onClicked: root.openRegion()
        }
    }
    Component {
        id: transport
        RowLayout {
            spacing: 6
            Text {
                Layout.fillWidth: true
                text: `${root.paused ? "En pausa" : "Grabando"} · ${root.clock(Utilities.recorder.recording.duration ?? 0)}`
                color: root.paused ? Caelestia.muted : Caelestia.error
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
            ActionTile {
                implicitWidth: 44
                iconOnly: true
                text: root.paused ? "Reanudar grabación" : "Pausar grabación"
                glyph: root.paused ? "\ue768" : "\ue769"
                selected: root.paused
                onClicked: Utilities.recorder.toggleRecordPause()
            }
            ActionTile {
                implicitWidth: 44
                iconOnly: true
                danger: true
                text: "Detener grabación"
                glyph: "\ue71a"
                onClicked: Utilities.recorder.toggleRecord()
            }
        }
    }
}
