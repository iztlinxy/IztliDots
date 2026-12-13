import QtQuick
import QtQuick.Controls
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: glaze.connected ? desktops.implicitHeight : 24
    tooltip: glaze.connected ? "Escritorios de GlazeWM" : "GlazeWM desconectado"

    GlazewmWorkspaceList {
        id: glaze
        screenName: root.bar.screenName
        monitorExclusive: true
    }
    Column {
        id: desktops
        anchors.centerIn: parent
        spacing: 2
        visible: glaze.connected
        Repeater {
            model: glaze.workspaces
            delegate: Button {
                id: workspace
                required property var modelData
                readonly property bool current: modelData.focused || modelData.displayed
                width: 26; height: 20
                hoverEnabled: true
                Accessible.name: "Escritorio " + modelData.name
                ToolTip.visible: hovered
                ToolTip.text: modelData.displayName || "Escritorio " + modelData.name
                onClicked: glaze.activateWorkspace(modelData.name)
                background: Rectangle {
                    anchors.centerIn: parent
                    width: 22; height: 20; radius: 7
                    color: Qt.alpha(root.bar.theme.colors.textOnAccent,
                        workspace.current ? 0.28 : workspace.hovered ? 0.14 : 0)
                }
                contentItem: Text {
                    text: workspace.modelData.displayName || workspace.modelData.name
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.family: root.bar.theme.bar.font.family
                    font.pixelSize: 10
                    font.weight: workspace.current ? Font.Bold : Font.Normal
                    color: root.bar.theme.colors.textOnAccent
                    opacity: workspace.current || workspace.modelData.windowCount > 0 ? 1 : 0.5
                }
            }
        }
    }
    Text {
        anchors.centerIn: parent
        text: "—"
        color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.5)
        visible: !glaze.connected
    }
    WheelHandler {
        enabled: glaze.connected
        onWheel: event => {
            if (event.angleDelta.y !== 0) {
                glaze.switchWorkspace(event.angleDelta.y > 0 ? 1 : -1)
                event.accepted = true
            }
        }
    }
}
