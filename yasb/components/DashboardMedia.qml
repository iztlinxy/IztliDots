import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb

PanelPage {
    id: root
    NowPlaying { id: player; positionInterval: root.active ? 500 : 5000 }
    AudioLevels {
        id: audio
        source: "auto"
        bands: 48
        framerate: 24
        sensitivity: 50
        smoothness: 80
        autoGain: true
        running: root.active
    }
    function time(seconds) {
        const value = Math.max(0, Math.floor(seconds))
        return Math.floor(value / 60) + ":" + String(value % 60).padStart(2, "0")
    }

    RowLayout {
        anchors.fill: parent
        spacing: 24
        Item {
            Layout.preferredWidth: Math.min(250, root.width * 0.30)
            Layout.fillHeight: true
            Canvas {
                id: spectrum
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height)
                height: width
                onWidthChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    const cx = width / 2, cy = height / 2, r = width * 0.34
                    ctx.lineWidth = Math.max(3, width / 60)
                    ctx.lineCap = "round"
                    ctx.strokeStyle = root.theme.colors.accent
                    for (let i = 0; i < 48; i++) {
                        const angle = i / 48 * Math.PI * 2 - Math.PI / 2
                        const length = 5 + Math.max(0, Math.min(1, audio.levels[i] || 0)) * width * 0.13
                        ctx.beginPath()
                        ctx.moveTo(cx + Math.cos(angle) * r, cy + Math.sin(angle) * r)
                        ctx.lineTo(cx + Math.cos(angle) * (r + length), cy + Math.sin(angle) * (r + length))
                        ctx.stroke()
                    }
                }
                Connections {
                    target: audio
                    function onLevelsChanged() { spectrum.requestPaint() }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.59; height: width
                    radius: 18
                    color: root.theme.colors.card
                    Image {
                        id: cover
                        anchors.fill: parent
                        anchors.margins: 4
                        source: player.thumbnail
                        sourceSize: Qt.size(320, 320)
                        fillMode: Image.PreserveAspectFit
                        visible: status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "\ue8d6"
                        font.family: root.bar.theme.bar.iconFont.family
                        font.pixelSize: 48
                        color: root.theme.colors.accent
                        visible: cover.status !== Image.Ready
                    }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 12
            Label {
                Layout.fillWidth: true
                text: player.available ? player.title || player.appName : "Nada en reproduccion"
                font.pixelSize: 21
                color: root.theme.colors.accent
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            Label {
                Layout.fillWidth: true
                text: player.artist || "Abre tu reproductor para empezar"
                horizontalAlignment: Text.AlignHCenter
                color: root.theme.colors.textSecondary
                elide: Text.ElideRight
            }
            Label {
                Layout.fillWidth: true
                text: player.albumTitle
                horizontalAlignment: Text.AlignHCenter
                color: root.theme.colors.textTertiary
                elide: Text.ElideRight
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 12
                FlatButton { bar: root.bar; glyph: "\ue892"; tooltip: "Anterior"; enabled: player.canPrevious; onClicked: player.previous() }
                FlatButton {
                    bar: root.bar
                    implicitWidth: 48; implicitHeight: 48
                    glyph: player.playing ? "\ue769" : "\ue768"
                    tooltip: player.playing ? "Pausar" : "Reproducir"
                    enabled: player.canPlayPause
                    onClicked: player.playPause()
                    background: Rectangle { radius: 24; color: root.theme.colors.selected }
                }
                FlatButton { bar: root.bar; glyph: "\ue893"; tooltip: "Siguiente"; enabled: player.canNext; onClicked: player.next() }
            }
            Slider {
                Layout.fillWidth: true
                from: 0; to: Math.max(1, player.duration)
                value: player.position
                enabled: player.canSeek && player.duration > 0
                onMoved: player.seek(value)
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: root.time(player.position); color: root.theme.colors.textSecondary }
                Item { Layout.fillWidth: true }
                Label { text: root.time(player.duration); color: root.theme.colors.textSecondary }
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                PanelAction { bar: root.bar; text: player.appName || "Reproductor"; enabled: player.available; onClicked: player.openApp() }
                FlatButton {
                    bar: root.bar; glyph: "\ue8ee"; tooltip: "Cambiar reproductor"
                    enabled: player.sessionCount > 1
                    onClicked: player.switchSession(1)
                }
            }
        }
    }
}
