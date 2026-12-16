import QtQuick
import QtQuick.Templates as T
import "../settings"

T.Slider {
    id: root
    property bool muted: false
    property real trackY: height / 2
    implicitHeight: 36
    focusPolicy: Qt.StrongFocus
    leftPadding: 6
    rightPadding: 6
    opacity: enabled ? 1 : 0.5

    background: Rectangle {
        x: root.leftPadding
        y: root.trackY - height / 2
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
    handle: Rectangle {
        width: 12
        height: root.pressed || root.visualFocus ? 26 : 20
        radius: 6
        x: root.leftPadding + root.visualPosition * root.availableWidth - width / 2
        y: root.trackY - height / 2
        color: Caelestia.primary
        border.width: 2
        border.color: Caelestia.surface
    }
}
