import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root

    AudioOutput { id: audio }
    AudioInput { id: microphone }
    DoNotDisturb { id: dnd }
    DisplayBrightness {
        id: brightness
        window: root.Window.window
        pollInterval: 10000
    }
    Process { id: launch }

    function openSettings(uri) {
        panel.close()
        launch.command = ["explorer.exe", uri]
        launch.run()
    }

    Local.FlatButton {
        bar: root.bar
        anchors.centerIn: parent
        glyph: "\ue713"
        tooltip: "Centro de control"
        onClicked: {
            if (!panel.visible) brightness.refresh()
            panel.toggle()
        }
    }

    Local.SidePanel {
        id: panel
        ownerBar: root.bar
        anchor: root
        width: 300
        height: Math.min(480, root.Screen.desktopAvailableHeight - 24)

        ScrollView {
            x: 16
            y: 16
            width: parent.width - 32
            height: parent.height - 32
            contentWidth: availableWidth
            clip: true

            Column {
                width: parent.width
                spacing: 8
                Label { text: "Centro de control"; font.pixelSize: 18 }
                Row {
                    spacing: 8
                    Button { text: "Red"; onClicked: root.openSettings("ms-settings:network") }
                    Button { text: "Bluetooth"; onClicked: root.openSettings("ms-settings:bluetooth") }
                }
                Switch {
                    text: "No molestar"
                    checked: dnd.active
                    enabled: dnd.available
                    onClicked: dnd.toggle("priority")
                }
                Label { text: audio.available ? "Volumen · " + audio.volume + "%" : "Sin salida de audio" }
                Slider {
                    width: parent.width
                    from: 0; to: 100; stepSize: 1
                    value: audio.volume
                    enabled: audio.available
                    onMoved: audio.setVolume(Math.round(value))
                }
                Button {
                    text: audio.muted ? "Activar sonido" : "Silenciar salida"
                    enabled: audio.available
                    onClicked: audio.toggleMute()
                }
                Label { text: microphone.available ? "Microfono · " + microphone.volume + "%" : "Sin microfono" }
                Slider {
                    width: parent.width
                    from: 0; to: 100; stepSize: 1
                    value: microphone.volume
                    enabled: microphone.available
                    onMoved: microphone.setVolume(Math.round(value))
                }
                Button {
                    text: microphone.muted ? "Activar microfono" : "Silenciar microfono"
                    enabled: microphone.available
                    onClicked: microphone.toggleMute()
                }
                Label { text: brightness.available ? "Brillo · " + brightness.brightness + "%" : "Brillo no disponible" }
                Slider {
                    width: parent.width
                    from: 0; to: 100; stepSize: 1
                    value: Math.max(0, brightness.brightness)
                    enabled: brightness.available
                    onMoved: brightness.setBrightness(Math.round(value))
                }
                Button { text: "Configuracion de Windows"; onClicked: root.openSettings("ms-settings:") }
                Row {
                    spacing: 12
                    Label { text: "Sesion y energia"; anchors.verticalCenter: parent.verticalCenter }
                    Builtin.PowerMenu {
                        bar: root.bar
                        width: 32
                        height: 32
                        settings.showUser: false
                        settings.animationDuration: 0
                    }
                }
            }
        }
    }
}
