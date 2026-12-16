import QtQuick
import QtQuick.Templates as T
import "../../settings"

T.Slider {
    id: root
    required property string caption
    required property string glyph
    property bool muted: false
    implicitWidth: 312
    implicitHeight: 54
    from: 0
    to: 100
    stepSize: 1
    focusPolicy: Qt.StrongFocus
    leftPadding: 6
    rightPadding: 6
    Accessible.name: caption
    opacity: enabled ? 1 : 0.5

    background: Item {
        Text {
            x: 4
            text: root.glyph
            font.family: "Segoe Fluent Icons"
            font.pixelSize: 16
            color: root.muted ? Caelestia.error : Caelestia.primary
        }
        Text {
            x: 30
            width: parent.width - 98
            text: root.caption
            textFormat: Text.PlainText
            font.pixelSize: 14
            color: Caelestia.text
            elide: Text.ElideRight
        }
        Text {
            anchors.right: parent.right
            text: !root.enabled ? "—" : root.muted ? "Silencio" : Math.round(root.value) + " %"
            color: Caelestia.muted
            font.pixelSize: 13
        }
        Rectangle {
            x: root.leftPadding
            y: 35
            width: root.availableWidth
            height: 8
            radius: 4
            color: Caelestia.highest
            Rectangle {
                width: root.visualPosition * parent.width
                height: parent.height
                radius: parent.radius
                color: root.muted ? Caelestia.outline : Caelestia.primary
            }
        }
    }
    handle: Rectangle {
        width: 12
        height: root.pressed || root.visualFocus ? 26 : 20
        radius: 6
        x: root.leftPadding + root.visualPosition * root.availableWidth - width / 2
        y: 39 - height / 2
        color: Caelestia.primary
        border.width: 2
        border.color: Caelestia.surface
    }
}
