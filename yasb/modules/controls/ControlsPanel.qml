pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import Yasb
import "../../components"
import "../../services"
import "../../settings"

Flickable {
    id: root
    required property AudioOutput output
    required property AudioInput input
    required property DisplayBrightness display
    required property string page
    signal pageRequested(string page)
    signal dismissed()

    implicitHeight: pageLoader.height
    contentWidth: width
    contentHeight: implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {
        width: 5
        policy: root.page === "quick" ? ScrollBar.AlwaysOff : ScrollBar.AsNeeded
        background: Item {}
        contentItem: Rectangle { radius: 2.5; color: Caelestia.outline }
    }

    Loader {
        id: pageLoader
        width: root.width
        sourceComponent: root.page === "preferences" ? preferences : root.page === "levels" ? levels : controls
        onLoaded: root.contentY = 0
    }

    function openSettings(page: string) {
        dismissed()
        Qt.openUrlExternally("ms-settings:" + page)
    }

    component BackButton: ActionTile {
        implicitWidth: 90
        text: "Volver"
        glyph: "\ue72b"
        onClicked: root.pageRequested("quick")
    }

    Component {
        id: controls
        QuickControls {
            output: root.output
            input: root.input
            onSettingsRequested: root.pageRequested("levels")
            onDismissed: root.dismissed()
        }
    }

    Component {
        id: levels
        Column {
            spacing: 10

            Row {
                spacing: 8
                BackButton {}
                ActionTile {
                    text: "Personalizar"
                    glyph: "\ue771"
                    onClicked: root.pageRequested("preferences")
                }
            }
            LevelSlider {
                width: parent.width
                caption: root.output.deviceName || "Salida de audio"
                glyph: "\ue767"
                enabled: root.output.available
                muted: root.output.muted
                value: root.output.volume
                onMoved: root.output.setVolume(Math.round(value))
            }
            LevelSlider {
                width: parent.width
                caption: root.input.deviceName || "Micrófono"
                glyph: "\ue720"
                enabled: root.input.available
                muted: root.input.muted
                value: root.input.volume
                onMoved: root.input.setVolume(Math.round(value))
            }
            LevelSlider {
                width: parent.width
                caption: "Brillo"
                glyph: "\ue706"
                visible: root.display.available
                value: Math.max(0, root.display.brightness)
                onMoved: root.display.setBrightness(Math.round(value))
            }
            Grid {
                width: parent.width
                columns: 2
                spacing: 8
                ActionTile {
                    width: (parent.width - parent.spacing) / 2
                    text: "Modo de juego"
                    glyph: "\ue7fc"
                    onClicked: root.openSettings("gaming-gamemode")
                }
                ActionTile {
                    width: (parent.width - parent.spacing) / 2
                    text: "VPN"
                    glyph: "\ue705"
                    onClicked: root.openSettings("network-vpn")
                }
                ActionTile {
                    width: (parent.width - parent.spacing) / 2
                    text: "Windows"
                    glyph: "\ue713"
                    onClicked: root.openSettings("")
                }
                ActionTile {
                    width: (parent.width - parent.spacing) / 2
                    text: "Recortes"
                    glyph: "\ue8c8"
                    onClicked: { root.dismissed(); Utilities.snippingTool.start() }
                }
            }
        }
    }

    Component {
        id: preferences
        Column {
            spacing: 10
            BackButton {}
            Preferences { width: parent.width }
        }
    }
}
