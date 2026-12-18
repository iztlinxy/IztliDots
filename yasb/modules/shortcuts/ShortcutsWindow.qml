pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Yasb
import "../../settings"
import "ShortcutCatalog.js" as Catalog

Window {
    id: root
    required property Item owner
    property string sourceFilter: "All"

    title: "YACS Keyboard Shortcuts"
    transientParent: null
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    screen: Application.screens.find(display => display.name === owner.Screen.name) ?? null
    width: Math.max(1, Math.min(840, owner.Screen.width - 48))
    height: Math.max(1, Math.min(610, owner.Screen.height - 72))
    x: owner.Screen.virtualX + Math.round((owner.Screen.width - width) / 2)
    y: owner.Screen.virtualY + Math.round((owner.Screen.height - height) / 2)

    WindowList { id: windows }
    function takeFocus() {
        windows.takeFocus(root)
        search.forceActiveFocus()
    }
    function formatKey(key: string): string {
        return key.split("+").map(part => part.charAt(0).toUpperCase() + part.slice(1)).join(" + ")
    }
    function matches(entry: var): bool {
        const query = search.text.trim().toLowerCase()
        return (sourceFilter === "All" || entry.source === sourceFilter)
            && (!query || [entry.source, entry.group, entry.description, ...entry.keys].join(" ").toLowerCase().includes(query))
    }
    Shortcut { sequence: "Escape"; onActivated: root.close() }
    Shortcut { sequence: "Ctrl+F"; onActivated: search.forceActiveFocus() }

    Rectangle {
        anchors.fill: parent
        radius: 28
        color: Caelestia.lowest
        border.color: Caelestia.divider

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                UiText {
                    Layout.fillWidth: true
                    text: "Keyboard shortcuts"
                    font.pixelSize: 27
                    font.weight: Font.DemiBold
                    color: Caelestia.text
                    Accessible.role: Accessible.Heading
                }
                Button {
                    text: "Close"
                    onClicked: root.close()
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Repeater {
                    model: ["All", "YASB", "GlazeWM"]
                    delegate: Button {
                        id: filterButton
                        required property string modelData
                        text: modelData
                        checkable: true
                        checked: root.sourceFilter === modelData
                        onClicked: root.sourceFilter = modelData
                    }
                }
                Item { Layout.fillWidth: true }
            }
            TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: "Search keys or actions"
                onTextChanged: list.positionViewAtBeginning()
            }
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 6
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                model: Catalog.entries.filter(entry => root.matches(entry))
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: list.width - 12
                    height: Math.max(62, details.implicitHeight + 20)
                    radius: 14
                    color: Caelestia.card
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 12
                        UiText {
                            Layout.preferredWidth: Math.min(210, row.width * 0.38)
                            text: row.modelData.keys.map(key => root.formatKey(key)).join(" / ")
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: Caelestia.primary
                            wrapMode: Text.WordWrap
                        }
                        ColumnLayout {
                            id: details
                            Layout.fillWidth: true
                            spacing: 2
                            UiText {
                                Layout.fillWidth: true
                                text: row.modelData.description
                                font.pixelSize: 15
                                color: Caelestia.text
                                wrapMode: Text.WordWrap
                            }
                            UiText {
                                text: row.modelData.source + " · " + row.modelData.group
                                    + (row.modelData.mode === "resize" ? " (resize mode)" : "")
                                font.pixelSize: 12
                                color: Caelestia.muted
                            }
                        }
                    }
                }
            }
            UiText {
                Layout.fillWidth: true
                visible: list.count === 0
                text: "No matching shortcuts."
                color: Caelestia.muted
            }
        }
    }
}
