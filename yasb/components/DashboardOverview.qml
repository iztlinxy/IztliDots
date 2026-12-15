import QtQuick
import QtQuick.Controls
import Yasb.Bar

Item {
    id: root
    required property BarBase bar
    readonly property var panelRects: {
        const w = Math.max(0, width), h = Math.max(0, height)
        const gap = Math.min(12, w / 12, h / 12)
        const rightWidth = Math.round((w - gap) * 0.245)
        const leftWidth = w - gap - rightWidth
        const topHeight = Math.round((h - gap) * 0.30)
        const bottomY = topHeight + gap
        const bottomHeight = h - bottomY
        const firstWidth = Math.round((leftWidth - gap) * 0.44)
        const narrowWidth = Math.round((leftWidth - 2 * gap) * 0.18)
        const middleWidth = leftWidth - 2 * narrowWidth - 2 * gap
        return [
            Qt.rect(0, 0, firstWidth, topHeight),
            Qt.rect(firstWidth + gap, 0, leftWidth - firstWidth - gap, topHeight),
            Qt.rect(0, bottomY, narrowWidth, bottomHeight),
            Qt.rect(narrowWidth + gap, bottomY, middleWidth, bottomHeight),
            Qt.rect(leftWidth - narrowWidth, bottomY, narrowWidth, bottomHeight),
            Qt.rect(leftWidth + gap, 0, rightWidth, h)
        ]
    }

    Repeater {
        model: root.panelRects
        delegate: Rectangle {
            required property var modelData
            required property int index
            x: modelData.x
            y: modelData.y
            width: modelData.width
            height: modelData.height
            color: root.bar.theme.colors.card
            radius: 22
            Accessible.role: Accessible.StaticText
            Accessible.name: "Panel " + (index + 1)
            Label {
                anchors.centerIn: parent
                text: parent.index + 1
                font.pixelSize: 28
                font.weight: Font.DemiBold
                color: root.bar.theme.colors.text
            }
        }
    }
}
