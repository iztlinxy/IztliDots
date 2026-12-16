import QtQuick
import QtQuick.Templates as T
import "../settings"

T.Button {
    id: root
    property string glyph: ""
    property bool selected: false
    property bool danger: false
    implicitWidth: 148
    implicitHeight: 44
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : 0.45
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.selected: selected
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    background: Rectangle {
        radius: Math.min(20, height / 2)
        color: root.down ? Caelestia.secondaryContainer : root.selected ? Caelestia.primaryContainer
            : root.hovered ? Caelestia.highest : Caelestia.card
        border.width: root.visualFocus || (root.selected && root.hovered) ? 2 : 0
        border.color: Caelestia.primary
        Behavior on color { ColorAnimation { duration: 100 } }
    }
    contentItem: Row {
        leftPadding: 14
        spacing: 9
        Text {
            visible: root.glyph !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            font.family: "Segoe Fluent Icons"
            font.pixelSize: 16
            color: root.danger ? Caelestia.error : Caelestia.primary
        }
        Text {
            width: Math.max(0, parent.width - x - 10)
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            color: root.danger ? Caelestia.error : Caelestia.text
        }
    }
}
