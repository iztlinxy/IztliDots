pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Templates as T
import Yasb
import "../../components"
import "../../settings"

Window {
    id: root
    required property Item owner
    required property AudioOutput output
    required property AudioInput input

    readonly property var sections: [
        { id: "appearance", page: appearancePage, title: "Wallpaper & Style", glyph: "\ue790", description: "Wallpapers, fonts, colours" },
        { id: "network", page: networkPage, title: "Network", glyph: "\ue701", description: "Wi-Fi and Ethernet" },
        { id: "devices", page: devicesPage, title: "Connected devices", glyph: "\ue772", description: "Bluetooth, pairing" },
        { id: "audio", page: audioPage, title: "Audio", glyph: "\ue767", description: "App volumes, sound devices" },
        { id: "", title: "Updates", glyph: "\ue895", description: "System updates" },
        { id: "", title: "Plugins", glyph: "\ue74c", description: "Manage plugins" },
        { id: "panels", title: "Panels", glyph: "\ue9d9", description: "Top panel and on-screen indicators" },
        { id: "", title: "Apps", glyph: "\ue71d", description: "App preferences" },
        { id: "bar", title: "Bar", glyph: "\ue7ef", description: "Clock and status indicators" },
        { id: "desktop", title: "Desktop", glyph: "\ue7f4", description: "Items displayed over the wallpaper" }
    ]
    property int sectionIndex: 0
    readonly property var section: sections[sectionIndex]
    readonly property bool compact: width < 650
    readonly property bool translucent: Desktop.enabled("settingsTransparency")

    title: "IztliDots Settings"
    transientParent: null
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    screen: Application.screens.find(display => display.name === root.owner.Screen.name) ?? null
    width: Math.max(1, Math.min(1080, owner.Screen.width - 48))
    height: Math.max(1, Math.min(660, owner.Screen.height - 72))
    x: owner.Screen.virtualX + Math.round((owner.Screen.width - width) / 2)
    y: owner.Screen.virtualY + Math.round((owner.Screen.height - height) / 2)

    WindowList { id: windows }
    function takeFocus() {
        windows.takeFocus(root)
        navigation.itemAt(sectionIndex)?.forceActiveFocus()
    }

    onSectionIndexChanged: if (page) page.contentY = 0
    Shortcut {
        sequence: "Esc"
        enabled: !(sectionLoader.item as WallpaperPage)?.dialogVisible
            && !(sectionLoader.item as NetworkPage)?.dialogVisible
        onActivated: root.close()
    }

    Component {
        id: appearancePage
        WallpaperPage {
            screenName: root.owner.Screen.name
            onRevealRequested: item => page.reveal(item)
        }
    }
    Component {
        id: networkPage
        NetworkPage {
            active: root.visible
            onRevealRequested: item => page.reveal(item)
        }
    }
    Component {
        id: devicesPage
        ConnectedDevicesPage {
            active: root.visible
            onRevealRequested: item => page.reveal(item)
        }
    }
    Component {
        id: audioPage
        AudioPage {
            output: root.output
            input: root.input
            onRevealRequested: item => page.reveal(item)
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Caelestia.lowest, root.translucent ? 0.85 : 1)
        radius: 28
        border.color: Caelestia.divider
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: root.compact ? 10 : 16
            spacing: root.compact ? 10 : 24

            ColumnLayout {
                Layout.minimumWidth: Layout.preferredWidth
                Layout.preferredWidth: root.compact ? 52 : Math.round(root.width * 0.33)
                Layout.maximumWidth: Layout.preferredWidth
                Layout.fillHeight: true
                spacing: 12

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    color: Caelestia.card
                    radius: height / 2

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 10

                        Text {
                            text: "\ue721"
                            font.family: "Segoe Fluent Icons"
                            font.pixelSize: 16
                            color: Caelestia.muted
                        }
                        Text {
                            Layout.fillWidth: true
                            visible: !root.compact
                            text: "Search settings"
                            font.family: "Segoe UI"
                            font.pixelSize: 15
                            color: Caelestia.muted
                        }
                    }
                }

                SettingsScroll {
                    id: sidebar
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentHeight: categories.implicitHeight

                    Column {
                        id: categories
                        width: Math.max(1, sidebar.width - 8)
                        spacing: 5

                        Repeater {
                            id: navigation
                            model: root.sections
                            delegate: T.Button {
                                id: category
                                required property int index
                                required property var modelData
                                readonly property bool selected: root.sectionIndex === index

                                width: categories.width
                                height: 62
                                enabled: modelData.id !== ""
                                hoverEnabled: true
                                focusPolicy: Qt.StrongFocus
                                text: modelData.title
                                Accessible.description: modelData.description
                                Accessible.selected: selected
                                ToolTip.visible: root.compact && hovered
                                ToolTip.text: text
                                ToolTip.delay: 500
                                onClicked: root.sectionIndex = index
                                onActiveFocusChanged: if (activeFocus) sidebar.reveal(category)

                                background: Rectangle {
                                    radius: 20
                                    color: category.selected ? Caelestia.primaryContainer
                                        : category.hovered ? Caelestia.card : "transparent"
                                    border.width: category.visualFocus ? 2 : 0
                                    border.color: Caelestia.primary
                                }

                                contentItem: RowLayout {
                                    spacing: 12

                                    Rectangle {
                                        Layout.preferredWidth: 36
                                        Layout.preferredHeight: 36
                                        radius: width / 2
                                        color: category.selected ? Caelestia.primary : "transparent"

                                        Text {
                                            anchors.centerIn: parent
                                            text: category.modelData.glyph
                                            font.family: "Segoe Fluent Icons"
                                            font.pixelSize: 18
                                            color: category.selected ? Caelestia.primaryInk : Caelestia.muted
                                        }
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.rightMargin: 10
                                        visible: !root.compact
                                        spacing: 1

                                        Text {
                                            Layout.fillWidth: true
                                            text: category.text
                                            font.family: "Segoe UI"
                                            font.pixelSize: 16
                                            font.weight: Font.DemiBold
                                            color: Caelestia.text
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: category.modelData.description
                                            font.family: "Segoe UI"
                                            font.pixelSize: 12
                                            color: Caelestia.muted
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                                padding: 0
                                leftPadding: root.compact ? 4 : 10
                            }
                        }
                    }
                }

                ActionTile {
                    Layout.fillWidth: true
                    text: "Reset settings"
                    glyph: "\ue72c"
                    iconOnly: root.compact
                    danger: true
                    onClicked: Desktop.save({})
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46

                    Text {
                        Layout.fillWidth: true
                        text: root.section.title
                        font.family: "Segoe UI"
                        font.pixelSize: root.compact ? 23 : 28
                        font.weight: Font.DemiBold
                        color: Caelestia.text
                        elide: Text.ElideRight
                        Accessible.role: Accessible.Heading
                        Accessible.name: text
                    }
                    ActionTile {
                        Layout.preferredWidth: 38
                        Layout.preferredHeight: 38
                        iconOnly: true
                        text: "Close settings (Esc)"
                        glyph: "\ue711"
                        onClicked: root.close()
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: Desktop.warning
                    font.family: "Segoe UI"
                    wrapMode: Text.WordWrap
                    color: Caelestia.error
                }

                SettingsScroll {
                    id: page
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentHeight: options.implicitHeight

                    Column {
                        id: options
                        width: Math.max(1, page.width - 8)
                        spacing: 5

                        Loader {
                            id: sectionLoader
                            width: options.width
                            active: root.visible && !!root.section.page
                            visible: active
                            sourceComponent: root.section.page ?? null
                        }
                        Repeater {
                            model: Desktop.options.filter(entry => entry.group === root.section.id)
                            delegate: SettingRow {
                                id: option
                                required property var modelData
                                width: options.width
                                text: modelData.label
                                selected: Desktop.enabled(modelData.key)
                                onClicked: Desktop.toggle(modelData.key)
                                onActiveFocusChanged: if (activeFocus) page.reveal(option)
                            }
                        }

                    }
                }
            }
        }
    }

    component SettingsScroll: Flickable {
        clip: true
        contentWidth: width
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        function reveal(item: Item) {
            const top = item.mapToItem(contentItem, 0, 0).y
            if (top < contentY) contentY = top
            else if (top + item.height > contentY + height)
                contentY = Math.min(top, top + item.height - height)
        }
    }
}
