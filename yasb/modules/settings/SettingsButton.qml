import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import "../../settings"

T.Button {
    id: button
    required property string glyph
    property string trailingGlyph: ""
    property bool accentDescription: false
    property string description: ""
    property bool circularIcon: false

    height: 58
    leftPadding: 14
    rightPadding: 18
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.description: description
    background: Rectangle {
        radius: 16
        color: button.hovered ? Caelestia.high : "transparent"
        border.width: button.visualFocus ? 2 : 0
        border.color: Caelestia.primary
    }
    contentItem: RowLayout {
        spacing: 10
        Rectangle {
            Layout.preferredWidth: button.circularIcon ? 36 : 22
            Layout.preferredHeight: 36
            radius: 18
            color: !button.circularIcon ? "transparent" : button.checked ? Caelestia.primary : Caelestia.highest
            Text {
                anchors.centerIn: parent
                text: button.glyph
                font.family: "Segoe Fluent Icons"
                font.pixelSize: 16
                color: button.circularIcon && button.checked ? Caelestia.primaryInk : Caelestia.muted
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
                Layout.fillWidth: true
                text: button.text
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: "Segoe UI"
                font.pixelSize: 14
                color: Caelestia.text
            }
            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: button.description
                elide: Text.ElideRight
                font.family: "Segoe UI"
                font.pixelSize: 12
                color: button.accentDescription ? Caelestia.primary : Caelestia.muted
            }
        }
        Text {
            visible: text !== ""
            text: button.trailingGlyph
            font.family: "Segoe Fluent Icons"
            font.pixelSize: 14
            color: button.checked ? Caelestia.primary : Caelestia.muted
        }
    }
}
