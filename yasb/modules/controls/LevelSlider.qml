import QtQuick
import "../../components"
import "../../settings"

TrackSlider {
    id: root
    required property string caption
    required property string glyph
    trackY: 39
    implicitWidth: 312
    implicitHeight: 54
    from: 0
    to: 100
    stepSize: 1
    Accessible.name: caption

    Item {
        anchors.fill: parent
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
    }
}
