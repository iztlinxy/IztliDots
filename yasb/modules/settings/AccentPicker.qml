pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import "../../settings"

Row {
    id: root
    spacing: 8
    Repeater {
        model: [
            { id: "rose", name: "Rosa", ink: Caelestia.rose },
            { id: "peach", name: "Durazno", ink: Caelestia.tertiary },
            { id: "sage", name: "Salvia", ink: Caelestia.success }
        ]
        delegate: T.Button {
            id: option
            required property var modelData
            width: Math.max(1, Math.min(96, (root.width - 2 * root.spacing) / 3))
            height: 46
            hoverEnabled: true
            focusPolicy: Qt.StrongFocus
            Accessible.name: "Acento " + modelData.name
            Accessible.selected: Caelestia.primary === modelData.ink
            onClicked: Desktop.save(Object.assign({}, Desktop.overrides, { accent: modelData.id }))
            HoverHandler { cursorShape: Qt.PointingHandCursor }
            background: Rectangle {
                radius: 22
                color: option.modelData.ink
                border.width: option.Accessible.selected ? 4 : option.hovered || option.visualFocus ? 2 : 0
                border.color: option.Accessible.selected ? Caelestia.text : Caelestia.outline
            }
            contentItem: Text {
                text: option.modelData.name
                color: Caelestia.surface
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
        }
    }
}
