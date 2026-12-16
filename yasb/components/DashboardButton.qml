import QtQuick
import QtQuick.Templates as T

T.Button {
    id: button
    property bool filled: false
    property string glyph: ""
    property int size: 15
    implicitWidth: 32
    implicitHeight: 32
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    opacity: enabled ? 1 : 0.55
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    background: Rectangle {
        radius: height / 2
        color: button.down ? "#40ffffff" : button.hovered || button.visualFocus ? "#28ffffff"
            : button.filled ? "#17ffffff" : "transparent"
    }
    contentItem: Text {
        text: button.glyph || button.text
        font.family: button.glyph ? "Segoe Fluent Icons" : "Segoe UI"
        font.pixelSize: button.size
        font.weight: button.glyph ? Font.Normal : Font.DemiBold
        color: "#f5f5f5"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
