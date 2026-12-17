pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import Yasb
import "../../components"
import "../../settings"

Column {
    id: root
    required property AudioOutput output
    required property AudioInput input
    required property DisplayBrightness display
    property bool preferences: false
    signal dismissed()
    spacing: 14

    Row {
        width: root.width - 10
        spacing: 8
        ActionTile {
            width: (parent.width - parent.spacing) / 2
            text: "Controles"
            glyph: "\ue9e9"
            selected: !root.preferences
            onClicked: root.preferences = false
        }
        ActionTile {
            width: (parent.width - parent.spacing) / 2
            text: "Personalizar"
            glyph: "\ue771"
            selected: root.preferences
            onClicked: root.preferences = true
        }
    }
    Flickable {
        id: view
        width: root.width
        height: root.height - y
        clip: true
        contentWidth: width
        contentHeight: page.height
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {
            visible: size < 1
            width: 6
            policy: ScrollBar.AsNeeded
            background: Item {}
            contentItem: Rectangle {
                radius: 3
                color: Caelestia.outline
            }
        }
        Loader {
            id: page
            width: view.width - 10
            sourceComponent: root.preferences ? options : controls
            onLoaded: view.contentY = 0
        }
    }
    Component {
        id: controls
        QuickControls {
            output: root.output
            input: root.input
            display: root.display
            onDismissed: root.dismissed()
        }
    }
    Component { id: options; Preferences {} }
}
