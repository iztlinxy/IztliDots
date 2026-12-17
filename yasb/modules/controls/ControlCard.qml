pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../settings"

Rectangle {
    id: root
    required property string glyph
    required property string title
    required property string subtitle
    property bool highlighted: false
    property Component action: null
    property Component details: null
    implicitHeight: content.implicitHeight + 24
    radius: 22
    color: Caelestia.card

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                radius: 21
                color: root.highlighted ? Caelestia.primaryContainer : Caelestia.highest
                Text {
                    anchors.centerIn: parent
                    text: root.glyph
                    font.family: "Segoe Fluent Icons"
                    font.pixelSize: 18
                    color: Caelestia.primary
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    text: root.title
                    color: Caelestia.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }
                Text {
                    Layout.fillWidth: true
                    text: root.subtitle
                    textFormat: Text.PlainText
                    color: Caelestia.muted
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }
            Loader {
                active: root.action !== null
                visible: active
                sourceComponent: root.action
            }
        }
        Loader {
            Layout.fillWidth: true
            active: root.details !== null
            visible: active
            sourceComponent: root.details
        }
    }
}
