import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import Yasb.Bar
import Yasb.Common

Item {
    id: root
    required property BarBase bar
    property bool wallpaperMode: false
    property string errorMessage: ""
    readonly property var wallpaperFolders: {
        const path = Environment.value("YASB_WALLPAPERS_PATH").trim()
        return path ? [path] : []
    }
    readonly property string query: field.text.trim()
    readonly property bool commandMode: !wallpaperMode && query.startsWith(">")
    readonly property bool homeMode: !wallpaperMode && query === ""
    readonly property var homeApps: installedApps.apps.slice().sort((a, b) => a.name.localeCompare(b.name))
    readonly property var commands: {
        const term = query.slice(1).trim().toLowerCase()
        return "wallpapers".includes(term) || "fondos".includes(term)
            ? [{ title: "Wallpapers", description: "Cambiar el fondo de pantalla", glyph: "\ue7aa" }] : []
    }
    readonly property var images: library.images.filter(item =>
        item.name.toLowerCase().includes(query.toLowerCase()))
    readonly property var activeList: wallpaperMode ? wallpaperResults : commandMode ? commandResults
        : homeMode ? installedResults : appResults
    implicitWidth: 0
    implicitHeight: 0

    function toggle() {
        if (panel.visible) { panel.close(); return }
        wallpaperMode = false
        errorMessage = ""
        field.text = ""
        const screen = root.Screen
        panel.width = Math.min(600, screen.width - 80)
        panel.height = Math.min(540, screen.height - 96)
        panel.x = Math.round(screen.virtualX + (screen.width - panel.width) / 2)
        panel.y = Math.round(screen.virtualY + screen.height - 8 - panel.height)
        panel.open()
        search.activate(panel.window)
        field.forceActiveFocus()
        refreshQuery()
    }
    function refreshQuery() {
        errorMessage = ""
        if (!wallpaperMode && !commandMode && !homeMode) {
            const text = query.startsWith("=") ? "= " + query.slice(1).trim() : query
            search.search(text)
        }
        activeList.currentIndex = 0
    }
    function moveSelection(step) {
        const view = activeList
        if (!view.count) return
        let next = view.currentIndex
        for (let attempt = 0; attempt < view.count; attempt++) {
            next = (next + step + view.count) % view.count
            const item = view.itemAtIndex(next)
            if (!item || item.enabled) break
        }
        view.currentIndex = next
        view.positionViewAtIndex(next, ListView.Contain)
    }
    function openWallpapers() {
        search.deactivate()
        wallpaperMode = true
        field.text = ""
        library.refresh()
        wallpaperResults.currentIndex = 0
        field.forceActiveFocus()
    }
    function chooseWallpaper(path) {
        if (library.setWallpaper(path)) panel.close()
        else errorMessage = "No se pudo cambiar el fondo. Intenta con otra imagen."
    }
    function executeSelection() {
        const index = activeList.currentIndex
        if (index < 0 || index >= activeList.count) return
        if (wallpaperMode) chooseWallpaper(images[index].path)
        else if (commandMode) openWallpapers()
        else if (homeMode) { installedApps.launch(homeApps[index].id); panel.close() }
        else search.execute(index)
    }
    LaunchpadApps { id: installedApps }
    QuickLaunchSearch {
        id: search
        maxResults: 40
        providers: {
            const config = {}
            const disabled = ["bookmarks", "clipboard_history", "color", "binance", "currency", "dev_tools",
                "emoji", "file_search", "github_notifications", "hacker_news", "ip_info", "kill_process",
                "port_viewer", "settings", "snippets", "ssh", "system_commands", "unit_converter", "vscode",
                "web_search", "window_switcher", "windows_terminal", "world_clock", "wsl"]
            disabled.forEach(name => config[name] = { enabled: false })
            config.apps = { enabled: true, prefix: "*", show_recent: false, show_description: true }
            config.calculator = { enabled: true, prefix: "=" }
            return config
        }
        onCloseRequested: panel.close()
        onQueryRequested: text => { field.text = text; root.refreshQuery() }
    }
    WallpaperLibrary {
        id: library
        folders: root.wallpaperFolders
        animation: ""
    }
    Component.onDestruction: panel.hide()
    BackdropPopup {
        id: panel
        title: "Quick Launch"
        anchor: root
        theme: root.bar.theme
        font: root.bar.theme.bar.font
        backdropItem: frame
        onVisibleChanged: if (!visible) search.deactivate()
        Canvas {
            id: frame
            anchors.fill: parent
            readonly property color ink: root.bar.theme.bar.background
            onInkChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"), r = 22, w = width, h = height
                ctx.reset()
                ctx.fillStyle = ink
                ctx.beginPath()
                ctx.moveTo(0, h)
                ctx.quadraticCurveTo(r, h, r, h - r)
                ctx.lineTo(r, r)
                ctx.quadraticCurveTo(r, 0, 2 * r, 0)
                ctx.lineTo(w - 2 * r, 0)
                ctx.quadraticCurveTo(w - r, 0, w - r, r)
                ctx.lineTo(w - r, h - r)
                ctx.quadraticCurveTo(w - r, h, w, h)
                ctx.closePath()
                ctx.fill()
            }
            Rectangle {
                x: 24; y: 2
                width: parent.width - 48; height: parent.height - 2
                radius: 20
                color: root.bar.theme.popup.background
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width; height: 20
                    color: parent.color
                }
            }
            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 36; anchors.rightMargin: 36
                anchors.topMargin: 14; anchors.bottomMargin: 12
                spacing: 10
                StackLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    currentIndex: root.wallpaperMode ? 2 : root.commandMode ? 1 : root.homeMode ? 3 : 0
                    ListView {
                        id: appResults
                        clip: true
                        model: search.results
                        spacing: 2
                        boundsBehavior: Flickable.StopAtBounds
                        ScrollBar.vertical: ScrollBar {}
                        delegate: LauncherResult {
                            required property int index
                            required property var model
                            bar: root.bar
                            title: model.title
                            description: model.description
                            imageSource: model.icon
                            glyph: model.iconText || "\ue8a5"
                            selected: ListView.isCurrentItem && !model.separator
                            enabled: !model.separator
                            height: model.separator ? 28 : 56
                            onClicked: search.execute(index)
                        }
                        Connections {
                            target: search.results
                            function onModelReset() {
                                appResults.currentIndex = 0
                                Qt.callLater(function() {
                                    if (!root.commandMode && !root.wallpaperMode && !root.homeMode && appResults.currentItem && !appResults.currentItem.enabled)
                                        root.moveSelection(1)
                                })
                            }
                        }
                    }
                    ListView {
                        id: commandResults
                        clip: true
                        model: root.commands
                        delegate: LauncherResult {
                            required property var modelData
                            bar: root.bar
                            title: modelData.title
                            description: modelData.description
                            glyph: modelData.glyph
                            selected: ListView.isCurrentItem
                            onClicked: root.openWallpapers()
                        }
                    }
                    ListView {
                        id: wallpaperResults
                        clip: true
                        model: root.images
                        spacing: 4
                        boundsBehavior: Flickable.StopAtBounds
                        ScrollBar.vertical: ScrollBar {}
                        delegate: LauncherResult {
                            required property var modelData
                            bar: root.bar
                            title: modelData.name
                            description: "Aplicar como fondo de pantalla"
                            imageSource: preview.source
                            glyph: "\ue7aa"
                            thumbnail: true
                            selected: ListView.isCurrentItem
                            WallpaperThumbnail {
                                id: preview
                                path: modelData.path
                                size: Qt.size(216, 124)
                            }
                            onClicked: root.chooseWallpaper(modelData.path)
                        }
                    }
                    ListView {
                        id: installedResults
                        clip: true
                        model: root.homeApps
                        spacing: 2
                        boundsBehavior: Flickable.StopAtBounds
                        ScrollBar.vertical: ScrollBar {}
                        delegate: LauncherResult {
                            required property var modelData
                            bar: root.bar
                            title: modelData.name
                            description: "Abrir aplicacion"
                            imageSource: (modelData.icon || "").replace(/\/\d+$/, "/" + installedApps.iconRevision)
                            selected: ListView.isCurrentItem
                            onClicked: { installedApps.launch(modelData.id); panel.close() }
                        }
                    }
                }
                Label {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.errorMessage || (root.wallpaperMode
                        ? library.scanning ? "Buscando fondos..." : !wallpaperResults.count ? "No hay fondos. Agrega imagenes a la carpeta de fondos." : ""
                        : root.commandMode && !commandResults.count ? "Comando no encontrado. Escribe >wallpapers."
                        : root.homeMode ? installedApps.loading ? "Cargando aplicaciones..." : !installedResults.count ? "No se encontraron aplicaciones instaladas." : ""
                        : !root.commandMode && !appResults.count ? search.loading ? "Buscando..." : "Sin resultados" : "")
                    wrapMode: Text.Wrap
                    font.pixelSize: 12
                    color: root.bar.theme.colors.textSecondary
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 18
                    color: root.bar.theme.colors.card
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8; anchors.rightMargin: 8
                        spacing: 4
                        ToolButton {
                            Layout.preferredWidth: 24
                            text: root.wallpaperMode ? "\ue72b" : "\ue721"
                            font.family: root.bar.theme.bar.iconFont.family
                            palette.buttonText: root.bar.theme.colors.text
                            Accessible.name: root.wallpaperMode ? "Volver a buscar" : "Buscar"
                            background: Item {}
                            onClicked: {
                                root.wallpaperMode = false
                                field.text = ""
                                root.refreshQuery()
                                field.forceActiveFocus()
                            }
                        }
                        TextField {
                            id: field
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: root.bar.theme.colors.text
                            placeholderText: root.wallpaperMode ? "Filtrar fondos..." : "Buscar aplicaciones o >wallpapers"
                            font.pixelSize: 14
                            selectByMouse: true
                            background: Item {}
                            onTextEdited: root.refreshQuery()
                            Keys.onPressed: event => {
                                if (event.key === Qt.Key_Down || event.key === Qt.Key_Up)
                                    root.moveSelection(event.key === Qt.Key_Down ? 1 : -1)
                                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.executeSelection()
                                else return
                                event.accepted = true
                            }
                        }
                        ToolButton {
                            Layout.preferredWidth: 24
                            text: "\ue711"
                            font.family: root.bar.theme.bar.iconFont.family
                            palette.buttonText: root.bar.theme.colors.text
                            Accessible.name: "Cerrar Quick Launch"
                            background: Item {}
                            onClicked: panel.close()
                        }
                    }
                }
            }
        }
    }
}
