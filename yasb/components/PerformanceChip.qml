import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    required property string title
    required property string modelName
    required property real usage
    required property real temperature
    required property string fallback
    required property real fallbackPercent
    readonly property bool gpu: title === "GPU"
    readonly property bool thermal: temperature > 0
    readonly property real level: thermal ? temperature : fallbackPercent
    radius: 25
    color: "#0bffffff"

    PerformanceRing {
        id: ring
        x: 15; y: 18
        width: 44
        percent: root.usage
        Text {
            anchors.centerIn: parent
            font.family: "Segoe Fluent Icons"
            font.pixelSize: 17
            text: root.gpu ? "\ue7f4" : "\ue950"
            color: "#eee"
        }
    }
    Text {
        x: 70; y: 16
        text: root.title
        font.pixelSize: 18
        font.weight: Font.DemiBold
        color: "#f5f5f5"
    }
    Text {
        x: 70; y: 42
        width: badge.x - x - 6
        text: root.modelName || "Sin datos"
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.pixelSize: 14
        color: "#ccc"
        HoverHandler { id: hover }
        ToolTip.visible: truncated && hover.hovered
        ToolTip.text: text
        ToolTip.delay: 250
    }
    Text {
        x: 18
        anchors.bottom: track.top
        anchors.bottomMargin: 8
        color: "#eee"
        font.pixelSize: 15
        text: root.thermal ? Math.round(root.temperature) + " °C" : root.fallback
        leftPadding: root.thermal ? 21 : 0
        Text {
            visible: root.thermal
            anchors.verticalCenter: parent.verticalCenter
            text: "\ue9ca"
            font.family: "Segoe Fluent Icons"
            font.pixelSize: 16
            color: "white"
        }
    }
    Rectangle {
        id: track
        x: 18
        y: parent.height - 25
        width: Math.min(185, badge.x - x - 24)
        height: 7; radius: 4
        color: "#494949"
        Rectangle {
            width: parent.width * Math.max(0, Math.min(100, root.level)) / 100
            height: parent.height; radius: 4
            color: "#eee"
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            width: 3; height: 3; radius: 2
            color: "#ddd"
        }
    }
    Text {
        anchors.horizontalCenter: badge.horizontalCenter
        y: 18
        text: "Uso"
        font.pixelSize: 14
        color: "#ccc"
    }
    Canvas {
        id: badge
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 43
        width: 90; height: 90
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = "#424242"
            ctx.beginPath()
            for (let i = 0; i <= 200; i++) {
                const angle = Math.PI * i / 100
                const r = root.gpu ? 39 + 4.6 * Math.cos(10 * angle) : 39 - 4 * Math.cos(4 * angle)
                ctx.lineTo(45 + r * Math.cos(angle), 45 + r * Math.sin(angle))
            }
            ctx.closePath()
            ctx.fill()
        }
        Text {
            anchors.centerIn: parent
            text: root.usage >= 0 ? Math.round(root.usage) + "%" : "—"
            font.pixelSize: 23
            font.weight: Font.DemiBold
            color: "#fafafa"
        }
    }
}
