pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Templates as T
import "../../components"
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

    title: "Ajustes de IztliDots"
    transientParent: null
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    screen: Application.screens.find(display => display.name === root.owner.Screen.name) ?? null
    width: Math.max(1, Math.min(1080, owner.Screen.width - 48))
    height: Math.max(1, Math.min(660, owner.Screen.height - 72))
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
                                height: Math.round(width * 0.55)
                                anchors.horizontalCenter: parent.horizontalCenter
                                radius: 24
                                gradient: Gradient {
                                    GradientStop { position: 0; color: Caelestia.high }
                                    GradientStop { position: 1; color: Caelestia.surface }
                                }

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: Math.round(preview.height * 0.52)
                                    height: width
                                    radius: width / 2
                                    color: Caelestia.primaryContainer

                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: Math.round(parent.width * 0.72)
                                        height: width
                                        radius: Math.round(width * 0.34)
                                        color: Caelestia.primary

                                        Text {
                                            anchors.centerIn: parent
                                            text: "\ue7aa"
                                            font.family: "Segoe Fluent Icons"
                                            font.pixelSize: Math.round(parent.width * 0.48)
                                            color: Caelestia.primaryInk
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                width: Math.min(parent.width, 236)
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: 6

                                ActionTile {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 40
                                    text: "Fondos"
                                    glyph: "\ue7aa"
                                    enabled: false
                                    opacity: 1
                                }
                                ActionTile {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 40
                                    text: "Colores"
                                    glyph: "\ue790"
                                    enabled: false
                                    opacity: 1
                                }
                            }

                            Column {
                                width: parent.width
                                spacing: 4

                                SettingRow {
                                    width: parent.width
                                    text: "Mostrar fondo de pantalla"
                                    selected: true
                                    enabled: false
                                }
                                SettingRow {
                                    width: parent.width
                                    text: "Decodificador de video"
                                    value: "Automático"
                                    enabled: false
                                }
                                SettingRow {
                                    width: parent.width
                                    text: "Pausar fondos animados con batería"
                                    selected: true
                                    enabled: false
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

                        Rectangle {
                            id: accentCard
                            visible: root.section.id === "appearance"
                            width: options.width
                            height: accentOptions.implicitHeight + 24
                            radius: 16
                            color: Caelestia.card

                            Column {
                                id: accentOptions
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                spacing: 8

                                Text {
                                    text: "Color de acento"
                                    color: Caelestia.text
                                    font.family: "Segoe UI"
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                }
                                FocusScope {
                                    width: accentOptions.width
                                    height: accents.implicitHeight
                                    onActiveFocusChanged: if (activeFocus) page.reveal(accentCard)

                                    AccentPicker {
                                        id: accents
                                        width: parent.width
                                    }
                                }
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
            if (item.y < contentY) contentY = item.y
            else if (item.y + item.height > contentY + height)
                contentY = Math.min(item.y, item.y + item.height - height)
        }
    }

    component SettingRow: T.Button {
        id: row
        property bool selected: false
        property string value: ""

        implicitHeight: Math.max(44, label.implicitHeight + 16)
        leftPadding: 12
        rightPadding: 12
        topPadding: 8
        bottomPadding: 8
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: value === "" ? Accessible.CheckBox : Accessible.Button
        Accessible.checked: selected

        background: Rectangle {
            radius: 14
            color: row.hovered ? Caelestia.high : Caelestia.card
            border.width: row.visualFocus ? 2 : 0
            border.color: Caelestia.primary
        }

        contentItem: RowLayout {
            spacing: 8

            Text {
                id: label
                Layout.fillWidth: true
                text: row.text
                color: Caelestia.text
                font.family: "Segoe UI"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }
            Rectangle {
                id: track
                visible: row.value === ""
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
            Rectangle {
                visible: row.value !== ""
                Layout.preferredWidth: valueLabel.implicitWidth + 20
                Layout.preferredHeight: 30
                radius: height / 2
                color: Caelestia.high

                Text {
                    id: valueLabel
                    anchors.centerIn: parent
                    text: row.value + "  \u2304"
                    color: Caelestia.muted
                    font.family: "Segoe UI"
                    font.pixelSize: 12
                }
            }
        }
    }
}
