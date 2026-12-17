pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import Yasb
import "../../components"
import "../../settings"

Flickable {
    id: root
    required property AudioOutput output
    required property AudioInput input
    required property bool showPreferences
    signal backRequested()
    signal dismissed()

    implicitHeight: pageLoader.height
    contentWidth: width
    contentHeight: implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {
        width: 5
        policy: root.showPreferences ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
        background: Item {}
        contentItem: Rectangle { radius: 2.5; color: Caelestia.outline }
    }

    Loader {
        id: pageLoader
        width: root.width
        sourceComponent: root.showPreferences ? preferences : controls
        onLoaded: root.contentY = 0
    }

    Component {
        id: controls
        QuickControls {
            output: root.output
            input: root.input
            onDismissed: root.dismissed()
        }
    }

    Component {
        id: preferences
        Column {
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
