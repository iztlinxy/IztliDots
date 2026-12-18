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
    readonly property size dialogBounds: Qt.size(Window.width - 20, Window.height - 20)
    property string currentWallpaper: ""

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
            Text {
                text: "Accent colour"
                color: Caelestia.text
                font.family: "Segoe UI"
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

        Text {
            anchors.centerIn: parent
            visible: photo.status !== Image.Ready
            text: photo.status === Image.Loading ? "Loading preview…" : "Wallpaper preview unavailable"
            font.family: "Segoe UI"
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
            glyph: "\ue7aa"
            onClicked: wallpaperPicker.open()
        }
        ActionTile {
            id: colorsButton
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            text: "Colours"
            glyph: "\ue790"
            onClicked: accentPopup.open()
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
