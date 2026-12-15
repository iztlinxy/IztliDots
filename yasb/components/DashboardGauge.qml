import QtQuick
import QtQuick.Controls
import Yasb.Bar

Item {
    id: root
    required property BarBase bar
    property string caption: ""
    property string glyph: ""
    property real value: 0
    property bool available: true
    readonly property real diameter: Math.max(32, Math.min(width, height - 18))
    implicitWidth: 82
    implicitHeight: 100
    Accessible.role: Accessible.StaticText
    Accessible.name: caption + ": " + (available ? Math.round(value) + "%" : "Sin datos")
    onValueChanged: ring.requestPaint()
    onAvailableChanged: ring.requestPaint()
    Canvas {
        id: ring
        width: root.diameter; height: width
        anchors.horizontalCenter: parent.horizontalCenter
        readonly property color ink: root.bar.theme.colors.accent
        readonly property color track: root.bar.theme.colors.divider
        onInkChanged: requestPaint()
        onTrackChanged: requestPaint()
        onWidthChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d"), c = width / 2, r = c - 5
            ctx.reset()
            ctx.lineWidth = 4
            ctx.lineCap = "round"
            ctx.strokeStyle = track
            ctx.beginPath(); ctx.arc(c, c, r, 0, Math.PI * 2); ctx.stroke()
            if (root.available && root.value > 0) {
                ctx.strokeStyle = ink
                ctx.beginPath()
                ctx.arc(c, c, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * Math.min(100, root.value) / 100)
                ctx.stroke()
            }
        }
        Column {
            anchors.centerIn: parent
            spacing: 2
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.glyph
                font.family: root.bar.theme.bar.iconFont.family
                font.pixelSize: 19
                color: root.bar.theme.colors.text
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.available ? Math.round(root.value) + "%" : "—"
                font.pixelSize: 10
                color: root.bar.theme.colors.textSecondary
            }
        }
    }
    Label {
        anchors.top: ring.bottom
        anchors.topMargin: 3
        width: parent.width
        text: root.caption
        font.pixelSize: 10
        color: root.bar.theme.colors.textSecondary
        horizontalAlignment: Text.AlignHCenter
    }
}
