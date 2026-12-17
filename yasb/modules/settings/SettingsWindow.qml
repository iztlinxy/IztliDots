pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Templates as T
import Yasb
import "../../components"
import "../../services"
import "../../settings"

Window {
    id: root
    required property Item owner

    readonly property var sections: [
        { id: "appearance", title: "Fondo y estilo", glyph: "\ue790", description: "Fondo, colores y formato del reloj" },
        { id: "", title: "Red", glyph: "\ue701", description: "Wi-Fi y Ethernet" },
        { id: "", title: "Dispositivos conectados", glyph: "\ue772", description: "Bluetooth y vinculación" },
        { id: "", title: "Audio", glyph: "\ue767", description: "Volumen y dispositivos de sonido" },
        { id: "", title: "Actualizaciones", glyph: "\ue895", description: "Actualizaciones del sistema" },
        { id: "", title: "Complementos", glyph: "\ue74c", description: "Administrar complementos" },
        { id: "panels", title: "Paneles", glyph: "\ue9d9", description: "Panel superior e indicadores temporales" },
        { id: "", title: "Aplicaciones", glyph: "\ue71d", description: "Preferencias de aplicaciones" },
        { id: "bar", title: "Barra", glyph: "\ue7ef", description: "Indicadores visibles en el marco" },
        { id: "desktop", title: "Escritorio", glyph: "\ue7f4", description: "Elementos visibles sobre el fondo" }
    ]
    property int sectionIndex: 0
    readonly property var section: sections[sectionIndex]
    readonly property bool compact: width < 650
    readonly property bool showWallpaperPreview: Desktop.enabled("wallpaperPreview")
    readonly property bool translucent: Desktop.enabled("settingsTransparency")
    property string currentWallpaper: ""

    title: "Ajustes de IztliDots"
    transientParent: null
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    screen: Application.screens.find(display => display.name === root.owner.Screen.name) ?? null
    width: Math.max(1, Math.min(1080, owner.Screen.width - 48))
    height: Math.max(1, Math.min(660, owner.Screen.height - 72))
    x: owner.Screen.virtualX + Math.round((owner.Screen.width - width) / 2)
    y: owner.Screen.virtualY + Math.round((owner.Screen.height - height) / 2)

    onVisibleChanged: {
        if (visible) {
            updateWallpaper()
            WallpaperCatalog.refresh()
            navigation.itemAt(sectionIndex)?.forceActiveFocus()
        } else {
            wallpaperPicker.close()
            accentPopup.close()
        }
    }
    onSectionIndexChanged: page.contentY = 0

    function updateWallpaper() {
        const index = WallpaperCatalog.currentIndex(root.owner.Screen.name)
        const cached = "%APPDATA%/Microsoft/Windows/Themes/TranscodedWallpaper"
        currentWallpaper = WallpaperCatalog.images[index]?.path
            ?? (FileStore.exists(cached) ? FileStore.resolve(cached) : "")
    }

    Connections {
        target: WallpaperCatalog
        function onImagesChanged() { if (root.visible) root.updateWallpaper() }
        function onCurrentChanged() { if (root.visible) root.updateWallpaper() }
        function onWallpaperSet(path: string) { if (root.visible) root.currentWallpaper = path }
    }

    Shortcut {
        sequence: "Esc"
        enabled: !wallpaperPicker.visible && !accentPopup.visible
        onActivated: root.close()
    }

    WallpaperPicker {
        id: wallpaperPicker
        anchors.centerIn: Overlay.overlay
        width: Math.min(540, root.width - 20)
        height: Math.min(348, root.height - 20)
        currentPath: root.currentWallpaper
        onClosed: if (root.visible) wallpaperButton.forceActiveFocus()
    }

    Popup {
        id: accentPopup
        anchors.centerIn: Overlay.overlay
        width: Math.min(320, root.width - 20)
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
                text: "Color de acento"
                color: Caelestia.text
                font.family: "Segoe UI"
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
            AccentPicker { width: accentOptions.width }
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
                            text: "Buscar ajustes"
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
                    text: "Restablecer ajustes"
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
                        text: "Cerrar ajustes (Esc)"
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

                        Column {
                            width: options.width
                            visible: root.section.id === "appearance"
                            spacing: 12

                            Rectangle {
                                id: preview
                                width: Math.min(parent.width, Math.max(260, parent.width * 0.79), 540)
                                height: Math.round(width * 9 / 16)
                                anchors.horizontalCenter: parent.horizontalCenter
                                radius: 14
                                color: Caelestia.surface
                                visible: root.showWallpaperPreview

                                Image {
                                    id: photo
                                    anchors.fill: parent
                                    source: root.visible && preview.visible ? WallpaperCatalog.imageUrl(root.currentWallpaper) : ""
                                    sourceSize: Qt.size(1280, 720)
                                    fillMode: Image.PreserveAspectCrop
                                    clip: true
                                    cache: false
                                    asynchronous: true
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: photo.status !== Image.Ready
                                    text: photo.status === Image.Loading ? "Cargando vista previa…" : "Sin vista previa del fondo"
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
                                    text: "Fondos"
                                    glyph: "\ue7aa"
                                    onClicked: wallpaperPicker.open()
                                }
                                ActionTile {
                                    id: colorsButton
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 40
                                    text: "Colores"
                                    glyph: "\ue790"
                                    onClicked: accentPopup.open()
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: wallpaperRows.implicitHeight
                                radius: 16
                                color: Qt.alpha(Caelestia.card, root.translucent ? 0.4 : 1)

                                Column {
                                    id: wallpaperRows
                                    width: parent.width

                                    Repeater {
                                        model: Desktop.options.filter(entry => entry.group === "wallpaper")
                                        delegate: Column {
                                            id: wallpaperOption
                                            required property var modelData
                                            width: wallpaperRows.width

                                            SettingRow {
                                                id: wallpaperRow
                                                width: wallpaperOption.width
                                                text: wallpaperOption.modelData.label
                                                description: wallpaperOption.modelData.description
                                                selected: Desktop.enabled(wallpaperOption.modelData.key)
                                                grouped: true
                                                onClicked: Desktop.toggle(wallpaperOption.modelData.key)
                                                onActiveFocusChanged: if (activeFocus) page.reveal(wallpaperRow)
                                            }
                                            Rectangle {
                                                x: 10
                                                width: parent.width - 20
                                                height: 1
                                                color: Caelestia.divider
                                            }
                                        }
                                    }
                                    SettingRow {
                                        width: parent.width
                                        text: "Tema oscuro"
                                        selected: true
                                        grouped: true
                                        enabled: false
                                    }
                                }
                            }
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

    component SettingRow: T.Button {
        id: row
        property bool selected: false
        property bool grouped: false
        property string description: ""

        implicitHeight: Math.max(46, label.implicitHeight + 16)
        leftPadding: 12
        rightPadding: 12
        topPadding: 8
        bottomPadding: 8
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.CheckBox
        Accessible.checked: selected
        Accessible.description: description

        background: Rectangle {
            radius: 14
            color: row.hovered ? Caelestia.high : row.grouped ? "transparent" : Caelestia.card
            border.width: row.visualFocus ? 2 : 0
            border.color: Caelestia.primary
        }

        contentItem: RowLayout {
            spacing: 8

            ColumnLayout {
                id: label
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: row.text
                    color: Caelestia.text
                    font.family: "Segoe UI"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }
                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: row.description
                    color: Caelestia.muted
                    font.family: "Segoe UI"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
            Rectangle {
                id: track
                Layout.preferredWidth: 42
                Layout.preferredHeight: 24
                radius: height / 2
                color: row.selected ? Caelestia.primary : Caelestia.high
                border.color: row.selected ? Caelestia.primary : Caelestia.outline
                border.width: 1

                Rectangle {
                    x: row.selected ? track.width - width - 3 : 3
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: width
                    radius: width / 2
                    color: row.selected ? Caelestia.primaryInk : Caelestia.outline

                    Text {
                        anchors.centerIn: parent
                        visible: row.selected
                        text: "\ue73e"
                        font.family: "Segoe Fluent Icons"
                        font.pixelSize: 9
                        color: Caelestia.primary
                    }
                }
            }
        }
    }
}
