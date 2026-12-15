import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import Yasb.Bar

Rectangle {
    id: root
    required property BarBase bar
    property bool active: false
    readonly property bool visualizerActive: active && player.playing
    onVisualizerActiveChanged: spectrum.requestPaint()
    color: bar.theme.colors.card
    radius: 22
    NowPlaying { id: player; positionInterval: root.active ? 1000 : 5000 }
    AudioOutput { id: output }
    AudioLevels {
        id: audio
        source: "auto"
        bands: 48
        framerate: 20
        sensitivity: 50
        smoothness: 80
        autoGain: true
        running: root.visualizerActive
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(root.width - 32, root.height * 0.43)
            Canvas {
                id: spectrum
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height)
                height: width
                readonly property color ink: root.bar.theme.colors.accent
                onInkChanged: requestPaint()
                onWidthChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d"), c = width / 2, r = width * 0.40
                    ctx.reset()
                    ctx.lineWidth = 3
                    ctx.lineJoin = "round"
                    ctx.strokeStyle = ink
                    ctx.beginPath()
                    for (let i = 0; i <= 48; i++) {
                        const angle = i / 48 * Math.PI * 2 - Math.PI / 2
                        const level = root.visualizerActive ? Math.max(0, Math.min(1, audio.levels[i % 48] || 0)) : 0
                        const radius = r + level * width * 0.08
                        const x = c + Math.cos(angle) * radius, y = c + Math.sin(angle) * radius
                        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                    }
                    ctx.closePath(); ctx.stroke()
                }
                Connections {
                    target: audio
                    function onLevelsChanged() { spectrum.requestPaint() }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.58; height: width
                    radius: 18
                    color: root.bar.theme.colors.backgroundSecondary
                    Image {
                        id: cover
                        anchors.fill: parent
                        anchors.margins: 4
                        source: player.thumbnail
                        sourceSize: Qt.size(240, 240)
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: cover.status !== Image.Ready
                        text: "\ue8d6"
                        font.family: root.bar.theme.bar.iconFont.family
                        font.pixelSize: 38
                        color: root.bar.theme.colors.accent
                    }
                }
            }
        }
        Label {
            Layout.fillWidth: true
            text: player.available ? player.title || player.appName : "Nada en reproducción"
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: root.bar.theme.colors.text
            horizontalAlignment: Text.AlignHCenter
            maximumLineCount: 2
            wrapMode: Text.Wrap
            elide: Text.ElideRight
        }
        Label {
            Layout.fillWidth: true
            text: player.artist || "Abre tu reproductor"
            font.pixelSize: 12
            color: root.bar.theme.colors.textSecondary
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 6
            FlatButton {
                bar: root.bar; glyph: "\ue892"; tooltip: "Anterior"
                implicitWidth: 34; implicitHeight: 38
                enabled: player.canPrevious
                onClicked: player.previous()
                background: Rectangle { radius: 17; color: root.bar.theme.colors.backgroundSecondary }
            }
            FlatButton {
                bar: root.bar; glyph: player.playing ? "\ue769" : "\ue768"
                tooltip: player.playing ? "Pausar" : "Reproducir"
                implicitWidth: 50; implicitHeight: 44
                enabled: player.canPlayPause
                onClicked: player.playPause()
                background: Rectangle { radius: 14; color: root.bar.theme.colors.selected }
            }
            FlatButton {
                bar: root.bar; glyph: "\ue893"; tooltip: "Siguiente"
                implicitWidth: 34; implicitHeight: 38
                enabled: player.canNext
                onClicked: player.next()
                background: Rectangle { radius: 17; color: root.bar.theme.colors.backgroundSecondary }
            }
        }
        Item { Layout.fillHeight: true }
        FlatButton {
            Layout.alignment: Qt.AlignHCenter
            bar: root.bar
            implicitWidth: 46; implicitHeight: 46
            glyph: output.muted ? "\ue74f" : "\ue767"
            tooltip: output.muted ? "Activar sonido" : "Silenciar sonido"
            enabled: output.available
            onClicked: output.toggleMute()
            background: Rectangle {
                radius: 23
                color: root.bar.theme.colors.selected
                border.width: 1
                border.color: root.bar.theme.colors.accent
            }
        }
    }
}
