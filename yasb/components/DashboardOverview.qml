import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import "../widgets/Home" as HomeWidget
import "../widgets/QuickLaunch" as SearchWidget
import "../widgets/Notifications" as NotificationsWidget
import "../widgets/Systray" as TrayWidget
import "../widgets/Wallpapers" as WallpapersWidget
import "../widgets/ControlCenter" as ControlWidget

PanelPage {
    id: root
    property date now: new Date()
    AudioOutput { id: audio }
    AudioInput { id: microphone }
    DoNotDisturb { id: dnd }
    ActiveWindowTracker {
        id: windowTracker
        screenName: root.bar.screenName
        monitorExclusive: true
        noWindowLabel: "Escritorio"
        label: "{win[title]}"
    }
    Timer { interval: 1000; running: root.active; repeat: true; onTriggered: root.now = new Date() }
    onActiveChanged: if (active) now = new Date()

    RowLayout {
        anchors.fill: parent
        spacing: 18
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: root.theme.colors.card
            radius: 18
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 10
                Label {
                    Layout.fillWidth: true
                    text: Qt.formatDateTime(root.now, "HH:mm")
                    font.pixelSize: 52
                    color: root.theme.colors.accent
                }
                Label {
                    Layout.fillWidth: true
                    text: root.now.toLocaleDateString(Qt.locale("es_MX"), "dddd d 'de' MMMM")
                    color: root.theme.colors.textSecondary
                    wrapMode: Text.Wrap
                }
                Item { Layout.fillHeight: true }
                Label { text: "Tu espacio"; font.pixelSize: 18; color: root.theme.colors.text }
                Label {
                    Layout.fillWidth: true
                    text: windowTracker.text
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: root.theme.colors.textSecondary
                }
                RowLayout {
                    spacing: 12
                    HomeWidget.Home { bar: root.bar; Layout.preferredWidth: 32; Layout.preferredHeight: 32 }
                    SearchWidget.QuickLaunch { bar: root.bar; Layout.preferredWidth: 32; Layout.preferredHeight: 32 }
                    NotificationsWidget.Notifications { bar: root.bar; Layout.preferredWidth: 32; Layout.preferredHeight: 32 }
                    WallpapersWidget.Wallpapers { bar: root.bar; Layout.preferredWidth: 32; Layout.preferredHeight: 32 }
                    ControlWidget.ControlCenter { bar: root.bar; Layout.preferredWidth: 32; Layout.preferredHeight: 32 }
                }
                Label { text: "Aplicaciones · Buscar · Avisos · Fondos · Ajustes"; font.pixelSize: 10; color: root.theme.colors.textTertiary }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10
            Label { text: "Sonido"; font.pixelSize: 20; color: root.theme.colors.text }
            Label {
                Layout.fillWidth: true
                text: audio.deviceName || "Sin dispositivo de salida"
                color: root.theme.colors.textSecondary
                elide: Text.ElideRight
            }
            Slider {
                Layout.fillWidth: true
                from: 0; to: 100; value: audio.volume
                enabled: audio.available
                onMoved: audio.setVolume(Math.round(value))
            }
            RowLayout {
                PanelAction {
                    bar: root.bar
                    text: audio.muted ? "Activar sonido" : "Silenciar · " + audio.volume + "%"
                    enabled: audio.available
                    onClicked: audio.toggleMute()
                }
                PanelAction {
                    bar: root.bar
                    text: microphone.muted ? "Activar microfono" : "Silenciar microfono"
                    enabled: microphone.available
                    onClicked: microphone.toggleMute()
                }
            }
            PanelAction {
                bar: root.bar
                text: dnd.active ? "No molestar: activado" : "No molestar: desactivado"
                enabled: dnd.available
                onClicked: dnd.toggle("priority")
            }
            Item { Layout.fillHeight: true }
            Label { text: "Aplicaciones en segundo plano"; color: root.theme.colors.textSecondary }
            TrayWidget.Systray {
                bar: root.bar
                Layout.preferredWidth: implicitWidth
                Layout.preferredHeight: implicitHeight
                Layout.maximumWidth: root.width / 2 - 30
            }
        }
    }
}
