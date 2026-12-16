pragma ComponentBehavior: Bound

import QtQuick
import "../../components"
import "../../settings"

Column {
    id: root
    spacing: 6
    Text {
        width: parent.width
        visible: text !== ""
        text: Desktop.warning
        wrapMode: Text.WordWrap
        color: Caelestia.error
    }
    AccentPicker {}
    Repeater {
        model: Desktop.options
        delegate: ActionTile {
            required property var modelData
            width: root.width
            height: 38
            text: modelData.label
            glyph: selected ? "\ue73e" : "\ue739"
            selected: Desktop.enabled(modelData.key)
            Accessible.role: Accessible.CheckBox
            Accessible.checked: selected
            onClicked: Desktop.toggle(modelData.key)
        }
    }
    ActionTile {
        width: parent.width
        glyph: "\ue72c"
        text: "Restablecer preferencias"
        onClicked: Desktop.save({})
    }
}
