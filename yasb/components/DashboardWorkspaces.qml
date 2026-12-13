import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb

PanelPage {
    id: root
    VirtualDesktops { id: desktops }
    GlazewmWorkspaceList {
        id: glaze
        screenName: root.bar.screenName
        monitorExclusive: true
    }
    ScrollView {
        anchors.fill: parent
        contentWidth: availableWidth
        clip: true
        Column {
            width: parent.width
            spacing: 16
            Label { text: "Escritorios de Windows"; font.pixelSize: 20; color: root.theme.colors.text }
            Flow {
                width: parent.width
                spacing: 10
                Repeater {
                    model: desktops.desktops
                    delegate: PanelAction {
                        required property var modelData
                        bar: root.bar
                        width: 160
                        height: 64
                        text: modelData.name || "Escritorio " + modelData.number
                        primary: modelData.number === desktops.current
                        onClicked: desktops.switchTo(modelData.number)
                    }
                }
                PanelAction { bar: root.bar; text: "+ Nuevo escritorio"; height: 64; onClicked: desktops.create() }
            }
            Rectangle { width: parent.width; height: 1; color: root.theme.colors.divider }
            Label { text: "GlazeWM"; font.pixelSize: 20; color: root.theme.colors.text }
            Label {
                width: parent.width
                text: glaze.connected ? "Espacios de trabajo de este monitor"
                    : "GlazeWM no esta conectado. Los escritorios de Windows siguen disponibles."
                wrapMode: Text.Wrap
                color: root.theme.colors.textSecondary
            }
            Flow {
                width: parent.width
                spacing: 10
                Repeater {
                    model: glaze.connected ? glaze.workspaces : []
                    delegate: PanelAction {
                        required property var modelData
                        bar: root.bar
                        width: 120
                        height: 56
                        text: modelData.displayName || modelData.name
                        primary: modelData.status === "focused_populated" || modelData.status === "focused_empty"
                        onClicked: glaze.activateWorkspace(modelData.name)
                    }
                }
            }
        }
    }
}
