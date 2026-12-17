pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../../components"
import "../../settings"

Window {
    id: root
    required property Item owner

    readonly property var sections: [
        { id: "appearance", title: "Apariencia", glyph: "\ue790", description: "Acento y formato del reloj del escritorio." },
        { id: "bar", title: "Barra", glyph: "\ue7ef", description: "Elige qué indicadores aparecen en el marco." },
        { id: "panels", title: "Paneles", glyph: "\ue9d9", description: "Apertura del panel superior e indicadores temporales." },
        { id: "desktop", title: "Escritorio", glyph: "\ue7f4", description: "Elementos visibles sobre el fondo." }
    ]
    property int sectionIndex: 0
    readonly property var section: sections[sectionIndex]
    readonly property bool compact: width < 580

    title: "Ajustes de IztliDots"
    transientParent: null
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    screen: Application.screens.find(display => display.name === root.owner.Screen.name) ?? null
    width: Math.max(1, Math.min(920, owner.Screen.width - 48))
    height: Math.max(1, Math.min(590, owner.Screen.height - 72))
    x: owner.Screen.virtualX + Math.round((owner.Screen.width - width) / 2)
    y: owner.Screen.virtualY + Math.round((owner.Screen.height - height) / 2)

    onVisibleChanged: if (visible) navigation.itemAt(sectionIndex)?.forceActiveFocus()
    onSectionIndexChanged: page.contentY = 0

    Shortcut { sequence: "Esc"; onActivated: root.close() }

    Rectangle {
        anchors.fill: parent
        color: Caelestia.lowest
        radius: 28
        border.color: Caelestia.divider
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            ColumnLayout {
                Layout.preferredWidth: root.compact ? 48 : 182
                Layout.fillHeight: true
                Layout.topMargin: 12
                Layout.bottomMargin: 8
                spacing: 6

                Text {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.compact ? 0 : 12
                    Layout.bottomMargin: 12
                    text: root.compact ? "\ue713" : "Ajustes"
                    font.family: root.compact ? "Segoe Fluent Icons" : "Segoe UI"
                    font.pixelSize: root.compact ? 20 : 25
                    font.weight: Font.DemiBold
                    horizontalAlignment: root.compact ? Text.AlignHCenter : Text.AlignLeft
                    color: Caelestia.primary
                }

                Repeater {
                    id: navigation
                    model: root.sections
                    delegate: ActionTile {
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.title
                        glyph: modelData.glyph
                        iconOnly: root.compact
                        selected: root.sectionIndex === index
                        onClicked: root.sectionIndex = index
                    }
                }

                Item { Layout.fillHeight: true }

                ActionTile {
                    Layout.fillWidth: true
                    text: "Restablecer ajustes"
                    glyph: "\ue72c"
                    iconOnly: root.compact
                    danger: true
                    onClicked: Desktop.save({})
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 22
                color: Caelestia.surface

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: root.compact ? 12 : 22
                    spacing: 14

                    RowLayout {
                        Layout.fillWidth: true

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                Layout.fillWidth: true
                                text: root.section.title
                                font.pixelSize: root.compact ? 23 : 30
                                font.weight: Font.DemiBold
                                color: Caelestia.text
                            }
                            Text {
                                Layout.fillWidth: true
                                text: root.section.description
                                font.pixelSize: 13
                                color: Caelestia.muted
                                wrapMode: Text.WordWrap
                            }
                        }
                        ActionTile {
                            Layout.preferredWidth: 38
                            Layout.preferredHeight: 38
                            Layout.alignment: Qt.AlignTop
                            iconOnly: true
                            text: "Cerrar ajustes (Esc)"
                            glyph: "\ue711"
                            onClicked: root.close()
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: Desktop.warning
                        wrapMode: Text.WordWrap
                        color: Caelestia.error
                    }

                    Flickable {
                        id: page
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        contentWidth: width
                        contentHeight: options.implicitHeight
                        boundsBehavior: Flickable.StopAtBounds
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        Column {
                            id: options
                            width: Math.max(1, page.width - 12)
                            spacing: 8

                            Rectangle {
                                visible: root.section.id === "appearance"
                                width: options.width
                                height: accentOptions.implicitHeight + 28
                                radius: 18
                                color: Caelestia.card

                                Column {
                                    id: accentOptions
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 14
                                    spacing: 10

                                    Text {
                                        text: "Color de acento"
                                        color: Caelestia.text
                                        font.pixelSize: 14
                                        font.weight: Font.DemiBold
                                    }
                                    AccentPicker { width: accentOptions.width }
                                }
                            }

                            Repeater {
                                model: Desktop.options.filter(entry => entry.group === root.section.id)
                                delegate: ActionTile {
                                    required property var modelData
                                    width: options.width
                                    text: modelData.label
                                    glyph: selected ? "\ue73e" : "\ue739"
                                    selected: Desktop.enabled(modelData.key)
                                    Accessible.role: Accessible.CheckBox
                                    Accessible.checked: selected
                                    onClicked: Desktop.toggle(modelData.key)
                                    onActiveFocusChanged: {
                                        if (!activeFocus) return
                                        if (y < page.contentY) page.contentY = y
                                        else if (y + height > page.contentY + page.height)
                                            page.contentY = y + height - page.height
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
