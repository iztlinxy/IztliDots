pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Yasb
import "../../components"
import "../../settings"

Loader {
    id: root
    required property AudioOutput output
    required property AudioInput input
    required property bool showPreferences
    signal backRequested()
    signal dismissed()

    sourceComponent: root.showPreferences ? preferences : controls

    Component {
        id: controls
        ColumnLayout {
            spacing: 10

            NotificationPane {
                Layout.fillWidth: true
                Layout.fillHeight: true
                onDismissed: root.dismissed()
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Caelestia.divider
            }
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(quick.implicitHeight, root.height * 0.67)
                contentWidth: width
                contentHeight: quick.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                QuickControls {
                    id: quick
                    width: parent.width
                    output: root.output
                    input: root.input
                    onDismissed: root.dismissed()
                }
            }
        }
    }

    Component {
        id: preferences
        Flickable {
            implicitHeight: options.implicitHeight
            contentWidth: width
            contentHeight: options.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            Column {
                id: options
                width: parent.width
                spacing: 10
                ActionTile {
                    implicitWidth: 90
                    text: "Volver"
                    glyph: "\ue72b"
                    onClicked: root.backRequested()
                }
                Preferences { width: parent.width }
            }
        }
    }
}
