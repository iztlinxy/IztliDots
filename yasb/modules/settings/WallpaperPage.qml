pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Yasb
import "../../components"
import "../../services"
import "../../settings"

Column {
    id: root
    required property string screenName
    signal revealRequested(Item item)
    readonly property bool dialogVisible: wallpaperPicker.visible || accentPopup.visible
        || !!openFontPicker?.popup.visible
    readonly property size dialogBounds: Qt.size(Window.width - 20, Window.height - 20)
    property string currentWallpaper: ""
    property ComboBox openFontPicker: null

    Component.onCompleted: {
        updateWallpaper()
        WallpaperCatalog.refresh()
    }

    function updateWallpaper() {
        const index = WallpaperCatalog.currentIndex(root.screenName)
        const cached = "%APPDATA%/Microsoft/Windows/Themes/TranscodedWallpaper"
        currentWallpaper = WallpaperCatalog.images[index]?.path
            ?? (FileStore.exists(cached) ? FileStore.resolve(cached) : "")
    }

    Connections {
        target: WallpaperCatalog
        function onImagesChanged() { root.updateWallpaper() }
        function onCurrentChanged() { root.updateWallpaper() }
        function onWallpaperSet(path: string) { root.currentWallpaper = path }
    }

    WallpaperPicker {
        id: wallpaperPicker
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(540, root.dialogBounds.width)
        height: Math.min(348, root.dialogBounds.height)
        currentPath: root.currentWallpaper
        onClosed: if (root.visible) wallpaperButton.forceActiveFocus()
    }

    Popup {
        id: accentPopup
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(320, root.dialogBounds.width)
        implicitHeight: accentOptions.implicitHeight + 2 * padding
        padding: 16
        modal: true
        focus: true
        onClosed: if (root.visible) colorsButton.forceActiveFocus()

        background: Rectangle {
            radius: 20
            color: Caelestia.surface
            border.color: Caelestia.divider
        }
        contentItem: Column {
            id: accentOptions
            spacing: 12
            UiText {
                text: "Accent colour"
                color: Caelestia.text
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
            AccentPicker { width: accentOptions.width }
        }
    }

    spacing: 12

    Rectangle {
        id: preview
        width: Math.min(parent.width, Math.max(260, parent.width * 0.79), 540)
        height: Math.round(width * 9 / 16)
        anchors.horizontalCenter: parent.horizontalCenter
        radius: 14
        color: Caelestia.surface
        visible: Desktop.enabled("wallpaperPreview")

        Image {
            id: photo
            anchors.fill: parent
            source: root.visible && preview.visible ? WallpaperCatalog.imageUrl(root.currentWallpaper) : ""
            sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
            fillMode: Image.PreserveAspectCrop
            clip: true
            cache: false
            asynchronous: true
        }

        UiText {
            anchors.centerIn: parent
            visible: photo.status !== Image.Ready
            text: photo.status === Image.Loading ? "Loading preview…" : "Wallpaper preview unavailable"
            font.pixelSize: 14
            color: Caelestia.muted
        }
    }

    RowLayout {
        width: Math.min(parent.width, 236)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        ActionTile {
            id: wallpaperButton
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            text: "Wallpapers"
            glyph: Symbols.wallpaper
            onClicked: wallpaperPicker.open()
        }
        ActionTile {
            id: colorsButton
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            text: "Colours"
            glyph: Symbols.palette
            onClicked: accentPopup.open()
        }
    }

    Rectangle {
        width: parent.width
        implicitHeight: fontCard.implicitHeight
        radius: 16
        color: Qt.alpha(Caelestia.card, Desktop.enabled("settingsTransparency") ? 0.4 : 1)

        Column {
            id: fontCard
            width: parent.width
            bottomPadding: fontHeader.checked ? 12 : 0

            SettingsButton {
                id: fontHeader
                width: fontCard.width
                height: 46
                text: "Fonts"
                glyph: Symbols.font_download
                trailingGlyph: checked ? Symbols.expand_less : Symbols.expand_more
                checkable: true
                Accessible.expanded: checked
                onActiveFocusChanged: if (activeFocus) root.revealRequested(fontHeader)
                onClicked: if (checked) Qt.callLater(root.revealRequested, fontRepeater.itemAt(0))
            }

            ColumnLayout {
                width: fontCard.width - 24
                anchors.horizontalCenter: parent.horizontalCenter
                visible: fontHeader.checked
                spacing: 10

                Repeater {
                    id: fontRepeater
                    model: [
                        { usage: "Interface", role: "sans", key: "fontInterface", loader: Typography.google },
                        { usage: "Clocks and workspace numbers", role: "clock", key: "fontClock", loader: Typography.rubik },
                        { usage: "Performance and network metrics", role: "mono", key: "fontMetrics", loader: Typography.caskaydia },
                        { usage: "Icons", role: "icon", key: "fontIcons", loader: Typography.material }
                    ]

                    delegate: ColumnLayout {
                        id: fontRow
                        required property var modelData
                        readonly property string family: Typography[modelData.role]
                        readonly property var families: modelData.role === "icon" ? Typography.iconFamilies : Typography.textFamilies
                        readonly property string preference: Typography.selectedFamily(modelData.key, families)
                        readonly property int loadStatus: modelData.loader.status
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            UiText {
                                Layout.fillWidth: true
                                text: fontRow.modelData.usage
                                color: Caelestia.text
                                font.pixelSize: 13
                                wrapMode: Text.Wrap
                            }
                            UiText {
                                text: {
                                    if (fontRow.preference) return "Active"
                                    if (fontRow.loadStatus === FontLoader.Loading) return "Loading…"
                                    if (!fontRow.family) return "Unavailable"
                                    return fontRow.loadStatus === FontLoader.Ready && !Desktop.overrides[fontRow.modelData.key]
                                        ? "Loaded" : "Fallback"
                                }
                                color: Caelestia.muted
                                font.pixelSize: 12
                            }
                        }

                        ComboBox {
                            id: picker
                            Layout.fillWidth: true
                            implicitHeight: 36
                            font.family: Typography.google.name || "Segoe UI"
                            font.pixelSize: 13
                            focusPolicy: Qt.StrongFocus
                            Accessible.name: fontRow.modelData.usage
                            model: fontRow.families
                            currentIndex: fontRow.families.indexOf(fontRow.family)
                            displayText: fontRow.family || "No active font"
                            onActivated: index => Typography.setFamily(fontRow.modelData.key, fontRow.families[index])
                            onActiveFocusChanged: if (activeFocus) root.revealRequested(fontRow)

                            contentItem: UiText {
                                text: picker.displayText
                                font.pixelSize: 14
                                color: Caelestia.text
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }
                            indicator: MaterialIcon {
                                x: picker.width - width - 10
                                anchors.verticalCenter: parent.verticalCenter
                                text: picker.popup.visible ? Symbols.expand_less : Symbols.expand_more
                                font.pixelSize: 18
                                color: Caelestia.muted
                            }
                            rightPadding: 36
                            delegate: ItemDelegate {
                                id: option
                                required property int index
                                required property string modelData
                                width: picker.width - 12
                                height: 42
                                highlighted: picker.highlightedIndex === index
                                contentItem: RowLayout {
                                    spacing: 8
                                    UiText {
                                        Layout.fillWidth: true
                                        text: option.modelData
                                        font.family: fontRow.modelData.role === "icon" ? Typography.sans : option.modelData
                                        font.pixelSize: 15
                                        color: Caelestia.text
                                        elide: Text.ElideRight
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    MaterialIcon {
                                        visible: picker.currentIndex === option.index
                                        text: Symbols.check
                                        font.pixelSize: 18
                                        color: Caelestia.primary
                                    }
                                }
                                background: Rectangle {
                                    radius: 9
                                    color: picker.currentIndex === option.index ? Caelestia.primaryContainer
                                        : option.highlighted || option.hovered ? Caelestia.highest : "transparent"
                                }
                            }
                            popup: Popup {
                                y: picker.height + 4
                                width: picker.width
                                height: Math.min(252, choices.contentHeight + 12, Math.max(80, root.dialogBounds.height - 20))
                                padding: 6
                                topMargin: 6
                                bottomMargin: 6
                                background: Rectangle {
                                    radius: 15
                                    color: Caelestia.high
                                    border.color: Caelestia.divider
                                }
                                contentItem: ListView {
                                    id: choices
                                    clip: true
                                    model: picker.delegateModel
                                    currentIndex: picker.highlightedIndex
                                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                }
                            }

                            palette.buttonText: Caelestia.text
                            palette.text: Caelestia.text
                            palette.dark: Caelestia.muted
                            palette.window: Caelestia.high
                            palette.mid: Caelestia.divider
                            palette.highlight: Caelestia.primaryContainer
                            palette.highlightedText: Caelestia.text

                            background: Rectangle {
                                radius: 10
                                color: picker.down || picker.hovered ? Caelestia.highest : Caelestia.high
                                border.width: picker.visualFocus ? 2 : 1
                                border.color: picker.visualFocus ? Caelestia.primary : Caelestia.divider
                            }

                            Connections {
                                target: picker.popup
                                function onVisibleChanged() {
                                    if (picker.popup.visible) root.openFontPicker = picker
                                    else if (root.openFontPicker === picker) root.openFontPicker = null
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        width: parent.width
        height: wallpaperRows.implicitHeight
        radius: 16
        color: Qt.alpha(Caelestia.card, Desktop.enabled("settingsTransparency") ? 0.4 : 1)

        Column {
            id: wallpaperRows
            width: parent.width

            SettingRow {
                id: wallpaperRow
                width: parent.width
                text: "Display wallpaper"
                selected: Desktop.enabled("wallpaperPreview")
                grouped: true
                onClicked: Desktop.toggle("wallpaperPreview")
                onActiveFocusChanged: if (activeFocus) root.revealRequested(wallpaperRow)
            }
            Rectangle {
                x: 10
                width: parent.width - 20
                height: 1
                color: Caelestia.divider
            }
            SettingRow {
                width: parent.width
                text: "Dark Theme"
                selected: true
                grouped: true
                enabled: false
            }
        }
    }
}
