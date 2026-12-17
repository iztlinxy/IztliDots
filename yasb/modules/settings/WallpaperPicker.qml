pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Templates as T
import Yasb
import "../../components"
import "../../services"
import "../../settings"

Popup {
    id: root

    required property string currentPath
    property string errorMessage: ""

    modal: true
    focus: true
    padding: 16
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    onAboutToShow: {
        errorMessage = ""
        WallpaperCatalog.refresh()
    }
    onOpened: if (grid.count) grid.forceActiveFocus()
    onClosed: if (files.visible) files.close()

    function applyWallpaper(path: string) {
        if (path && WallpaperCatalog.setWallpaper(path)) root.close()
        else errorMessage = "Could not apply the wallpaper."
    }

    background: Rectangle {
        radius: 22
        color: Caelestia.surface
        border.color: Caelestia.divider
        border.width: 1
    }

    contentItem: ColumnLayout {
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: "Wallpapers"
                font.family: "Segoe UI"
                font.pixelSize: 19
                font.weight: Font.DemiBold
                color: Caelestia.text
            }
            ActionTile {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                iconOnly: true
                text: "Close wallpaper picker"
                glyph: "\ue711"
                onClicked: root.close()
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            GridView {
                id: grid
                anchors.fill: parent
                clip: true
                cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 150)))
                cellHeight: 116
                model: root.visible ? WallpaperCatalog.images : []
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                Keys.onReturnPressed: if (currentItem) root.applyWallpaper((currentItem as WallpaperTile).modelData.path)
                Keys.onEnterPressed: if (currentItem) root.applyWallpaper((currentItem as WallpaperTile).modelData.path)

                delegate: WallpaperTile {
                    width: grid.cellWidth - 6
                    height: grid.cellHeight - 6
                    selected: (GridView.isCurrentItem && grid.activeFocus) || modelData.path === root.currentPath
                    onClicked: root.applyWallpaper(modelData.path)
                }
            }

            Text {
                anchors.centerIn: parent
                width: parent.width
                visible: grid.count === 0
                text: WallpaperCatalog.scanning ? "Looking for wallpapers…" : "No images in the library."
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.family: "Segoe UI"
                font.pixelSize: 14
                color: Caelestia.muted
            }
        }

        Text {
            Layout.fillWidth: true
            visible: text !== ""
            text: root.errorMessage
            wrapMode: Text.WordWrap
            font.family: "Segoe UI"
            font.pixelSize: 13
            color: Caelestia.error
        }
        ActionTile {
            Layout.alignment: Qt.AlignRight
            Layout.preferredWidth: 155
            Layout.preferredHeight: 40
            text: "Choose file…"
            glyph: "\ue8e5"
            onClicked: files.open()
        }
    }

    FileDialog {
        id: files
        title: "Choose a wallpaper"
        nameFilters: ["Images (*.bmp *.jpeg *.jpg *.png *.webp)"]
        onAccepted: root.applyWallpaper(FileStore.resolve(selectedFile.toString()))
    }

    component WallpaperTile: T.Button {
        id: tile
        required property var modelData
        property bool selected: false

        padding: 5
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        text: modelData.name
        Accessible.selected: selected

        background: Rectangle {
            radius: 12
            color: tile.hovered ? Caelestia.high : Caelestia.card
            border.color: Caelestia.primary
            border.width: tile.selected ? 2 : 0
        }
        contentItem: ColumnLayout {
            spacing: 4
            Image {
                Layout.fillWidth: true
                Layout.fillHeight: true
                source: WallpaperCatalog.imageUrl(tile.modelData.path)
                sourceSize: Qt.size(320, 180)
                fillMode: Image.PreserveAspectCrop
                clip: true
                asynchronous: true
            }
            Text {
                Layout.fillWidth: true
                text: tile.text
                elide: Text.ElideRight
                font.family: "Segoe UI"
                color: Caelestia.text
            }
        }
    }
}
