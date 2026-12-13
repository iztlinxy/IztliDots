import QtQuick
import QtQuick.Controls
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: Math.max(18, desktops.implicitHeight)
    tooltip: glaze.connected ? "Todos los escritorios de todos los monitores" : "GlazeWM desconectado"

    Local.WorkspaceCatalog {
        id: glaze
    }
    Column {
        id: desktops
        anchors.centerIn: parent
        spacing: 2
        Repeater {
            model: glaze.workspaces
            delegate: Button {
                id: workspace
                required property var modelData
                readonly property bool current: modelData.focused
                width: 28; height: 16
                padding: 0
                enabled: glaze.connected
                hoverEnabled: true
                Accessible.name: "Escritorio " + modelData.name
                ToolTip.visible: hovered
                ToolTip.text: (modelData.displayName || "Escritorio " + modelData.name)
                    + (modelData.focused ? " · activo" : modelData.displayed ? " · visible en otro monitor" : "")
                onClicked: glaze.activateWorkspace(modelData.name)
                background: Rectangle {
                    anchors.centerIn: parent
                    width: workspace.current ? 16 : workspace.modelData.displayed ? 9 : 5
                    height: width; radius: width / 2
                    color: Qt.alpha(root.bar.theme.colors.textOnAccent,
                        workspace.current ? 1 : workspace.modelData.displayed ? 0.8
                        : workspace.modelData.windowCount > 0 || workspace.hovered ? 0.65 : 0.22)
                }
                contentItem: Text {
                    text: workspace.current ? workspace.modelData.name : ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.family: root.bar.theme.bar.font.family
                    font.pixelSize: 9
                    font.weight: workspace.current ? Font.Bold : Font.Normal
                    color: root.bar.theme.bar.background
                }
            }
        }
    }
    Text {
        anchors.centerIn: parent
        text: "—"
        color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.5)
        visible: !glaze.connected && glaze.workspaces.length === 0
    }
    WheelHandler {
        enabled: glaze.connected
        onWheel: event => {
            if (event.angleDelta.y !== 0) {
                glaze.step(event.angleDelta.y > 0 ? -1 : 1)
                event.accepted = true
            }
        }
    }
}
