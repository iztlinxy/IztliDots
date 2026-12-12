import QtQuick
import QtQuick.Controls
import Yasb.Bar

Item {
    id: root
    required property BarBase bar
    property real value: 0
    property real warnAt: 90
    property string caption: ""
    property string details: ""
    readonly property color tint: value >= warnAt ? bar.theme.colors.critical : bar.theme.colors.accent

    implicitWidth: 48
    implicitHeight: 58

    Canvas {
        id: ring
        anchors.horizontalCenter: parent.horizontalCenter
        width: 40
        height: 40
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.lineWidth = 3
            ctx.lineCap = "round"
            ctx.strokeStyle = root.bar.theme.colors.card
            ctx.beginPath(); ctx.arc(20, 20, 17, 0, Math.PI * 2); ctx.stroke()
            ctx.strokeStyle = root.tint
            ctx.beginPath()
            ctx.arc(20, 20, 17, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * Math.max(0.005, Math.min(1, root.value / 100)))
            ctx.stroke()
        }
        Connections {
            target: root
            function onValueChanged() { ring.requestPaint() }
            function onTintChanged() { ring.requestPaint() }
        }
    }

    Text {
        anchors.centerIn: ring
        text: root.value.toFixed(0)
        font.family: root.bar.theme.bar.font.family
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.bar.theme.colors.text
    }
    Text {
        anchors.top: ring.bottom
        anchors.topMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.caption
        font.family: root.bar.theme.bar.font.family
        font.pixelSize: 9
        font.letterSpacing: 1
        color: root.bar.theme.colors.textTertiary
    }
    ToolTip.visible: mouse.containsMouse
    ToolTip.text: details
    ToolTip.delay: 500
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true }
}
