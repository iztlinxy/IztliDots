pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import Yasb.Bar
import "../../components"
import "../../services"
import "../../settings"
import "Actions.js" as Actions

Item {
    id: root
    required property BarBase bar
    property bool wallpaperMode: false
    property string errorMessage: ""
    readonly property string query: field.text.trim()
    readonly property bool commandMode: !wallpaperMode && query.startsWith(">")
    readonly property bool homeMode: !wallpaperMode && query === ""
    readonly property var homeApps: installedApps.apps.slice().sort((a, b) => a.name.localeCompare(b.name))
    readonly property var commands: commandMode ? Actions.matching(query.slice(1)) : []
    readonly property var images: WallpaperCatalog.images.filter(item =>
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
        panel.y = Math.round(screen.virtualY + screen.height - Desktop.frameLine - panel.height)
        panel.open()
        search.activate(panel.window)
        field.forceActiveFocus()
        refreshQuery()
    }
    function refreshQuery() {
        errorMessage = ""
        if (!wallpaperMode && !commandMode && !homeMode) {
            const text = /^[=@~]/.test(query) ? query[0] + " " + query.slice(1).trim() : query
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
        WallpaperCatalog.refresh()
        wallpaperResults.currentIndex = 0
        field.forceActiveFocus()
    }
    function chooseWallpaper(path) {
        if (WallpaperCatalog.setWallpaper(path)) panel.close()
        else errorMessage = "No se pudo cambiar el fondo. Intenta con otra imagen."
    }
    function dispatch(action) {
        if (!action) return
        if (action.id === "wallpapers") {
            openWallpapers()
        } else if (action.id === "random") {
            if (WallpaperCatalog.scanning || !WallpaperCatalog.images.length) {
                errorMessage = WallpaperCatalog.scanning ? "Buscando fondos…" : "No hay fondos disponibles."
                return
            }
            chooseWallpaper(WallpaperCatalog.images[Math.floor(Math.random() * WallpaperCatalog.images.length)].path)
        } else if (action.prefix) {
            field.text = action.prefix
            field.cursorPosition = field.text.length
            field.forceActiveFocus()
            refreshQuery()
        } else {
            panel.close()
            const screenName = bar.screenName
            Qt.callLater(() => {
                if (action.page !== undefined) Desktop.openDashboard(screenName, action.page)
                else if (action.id === "settings") Desktop.openSettings(screenName)
                else Desktop.openControls(screenName)
            })
        }
    }
    function executeSelection() {
        const index = activeList.currentIndex
        if (index < 0 || index >= activeList.count) return
        if (wallpaperMode) chooseWallpaper(images[index].path)
        else if (commandMode) dispatch(commands[index])
        else if (homeMode) { installedApps.launch(homeApps[index].id); panel.close() }
        else search.execute(index)
    }
    LaunchpadApps { id: installedApps }
    AppSearch {
        id: search
        onCloseRequested: panel.close()
        onQueryRequested: text => { field.text = text; root.refreshQuery() }
    }
    BarPopup {
        id: panel
        ownerBar: root.bar
        trackBar: false
        title: "Quick Launch"
        anchor: root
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
                            glyph: root.query.startsWith("=") ? Symbols.calculate
                                : root.query.startsWith("~") ? Symbols.straighten
                                : root.query.startsWith("@") ? Symbols.desktop_windows : Symbols.apps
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
                            glyph: Symbols[modelData.symbol]
                            selected: ListView.isCurrentItem
                            onClicked: root.dispatch(modelData)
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
                            id: wallpaperRow
                            title: modelData.name
                            description: "Aplicar como fondo de pantalla"
                            imageSource: preview.source
                            glyph: Symbols.wallpaper
                            thumbnail: true
                            selected: ListView.isCurrentItem
                            WallpaperThumbnail {
                                id: preview
                                path: wallpaperRow.modelData.path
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
                            description: "Abrir aplicación"
                            imageSource: (modelData.icon || "").replace(/\/\d+$/, "/" + installedApps.iconRevision)
                            selected: ListView.isCurrentItem
                            onClicked: { installedApps.launch(modelData.id); panel.close() }
                        }
                    }
                }
                Label {
                    font.family: Typography.sans
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.errorMessage || (root.wallpaperMode
                        ? WallpaperCatalog.scanning ? "Buscando fondos..." : !wallpaperResults.count ? "No hay fondos. Configura YASB_WALLPAPERS_PATH en .env." : ""
                        : root.commandMode && !commandResults.count ? "Sin acciones. Escribe > para verlas todas."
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
                            text: root.wallpaperMode ? Symbols.arrow_back : Symbols.search
                            font.family: Typography.icon
                            font.variableAxes: Typography.iconAxes
                            font.pixelSize: 20
                            palette.buttonText: root.bar.theme.colors.text
                            Accessible.name: root.wallpaperMode ? "Volver a buscar" : "Buscar"
                            background: Item {}
                            onClicked: {
                                if (root.wallpaperMode) search.activate(panel.window)
                                root.wallpaperMode = false
                                field.text = ""
                                root.refreshQuery()
                                field.forceActiveFocus()
                            }
                        }
                        TextField {
                            id: field
                            font.family: Typography.sans
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: root.bar.theme.colors.text
                            placeholderTextColor: root.bar.theme.colors.textSecondary
                            selectionColor: root.bar.theme.colors.accent
                            selectedTextColor: root.bar.theme.colors.textOnAccent
                            placeholderText: root.wallpaperMode ? "Filtrar fondos..." : "Buscar aplicaciones, > acciones, @ ventanas o = calcular"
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
                            text: Symbols.close
                            font.family: Typography.icon
                            font.variableAxes: Typography.iconAxes
                            font.pixelSize: 20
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
