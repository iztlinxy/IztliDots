import QtQuick
import QtQuick.Controls
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: Math.min(Math.max(18, desktops.implicitHeight), Math.max(100, Math.floor(bar.height * 0.36)))

    function revealFocused() {
        const index = glaze.workspaces.findIndex(item => item.focused)
        const item = workspaceButtons.itemAt(index)
        if (!item) return
        const bottom = item.y + Math.min(item.height, viewport.height)
        const limit = Math.max(0, viewport.contentHeight - viewport.height)
        if (item.y < viewport.contentY) viewport.contentY = Math.min(limit, item.y)
        else if (bottom > viewport.contentY + viewport.height)
            viewport.contentY = Math.min(limit, bottom - viewport.height)
    }
    onHeightChanged: Qt.callLater(revealFocused)

    Local.WorkspaceCatalog {
        id: glaze
        showAppIcons: true
        onWorkspacesChanged: Qt.callLater(root.revealFocused)
    }
    Flickable {
        id: viewport
        anchors.fill: parent
        contentWidth: width
        contentHeight: desktops.implicitHeight
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        Column {
            id: desktops
            width: viewport.width
            spacing: 4
            Repeater {
                id: workspaceButtons
                model: glaze.workspaces
                delegate: Button {
                    id: workspace
                    required property var modelData
                    readonly property bool current: modelData.focused
                    readonly property var appIcons: modelData.icons || []
                    width: 28
                    height: contents.implicitHeight + 6
                    leftPadding: 1; rightPadding: 1
                    topPadding: 3; bottomPadding: 3
                    enabled: glaze.connected
                    hoverEnabled: true
                    Accessible.name: "Escritorio " + modelData.name + ", " + modelData.windowCount + " ventanas"
                    onActiveFocusChanged: {
                        if (activeFocus) viewport.contentY = Math.min(y, Math.max(0, viewport.contentHeight - viewport.height))
                    }
                    ToolTip.visible: hovered
                    ToolTip.text: (modelData.displayName || "Escritorio " + modelData.name)
                        + (modelData.focused ? " · activo" : modelData.displayed ? " · visible en otro monitor" : "")
                        + (glaze.connected ? " · " + modelData.windowCount + " ventanas" : " · GlazeWM desconectado")
                    onClicked: glaze.activateWorkspace(modelData.name)
                    background: Rectangle {
                        radius: 12
                        color: Qt.alpha(root.bar.theme.colors.textOnAccent,
                            workspace.current ? 0.18 : workspace.hovered ? 0.12 : 0)
                    }
                    contentItem: Column {
                        id: contents
                        spacing: 3
                        Canvas {
                            id: pacman
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 18; height: 18
                            opacity: workspace.current ? 1 : workspace.modelData.displayed ? 0.85
                                : workspace.modelData.windowCount > 0 || workspace.hovered ? 0.65 : 0.3
                            readonly property color ink: root.bar.theme.colors.textOnAccent
                            readonly property color eye: root.bar.theme.bar.background
                            onInkChanged: requestPaint()
                            onEyeChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.reset()
                                ctx.fillStyle = ink
                                ctx.beginPath()
                                ctx.moveTo(9, 9)
                                ctx.arc(9, 9, 8, Math.PI / 4, Math.PI * 7 / 4)
                                ctx.closePath()
                                ctx.fill()
                                ctx.fillStyle = eye
                                ctx.beginPath()
                                ctx.arc(9, 4.5, 1.2, 0, Math.PI * 2)
                                ctx.fill()
                            }
                        }
                        Flow {
                            width: parent.width
                            spacing: 2
                            visible: workspace.appIcons.length > 0
                            Repeater {
                                model: workspace.appIcons
                                delegate: Item {
                                    required property var modelData
                                    width: 12; height: 12
                                    Accessible.name: modelData.title || "Aplicacion"
                                    Image {
                                        id: appIcon
                                        anchors.fill: parent
                                        sourceSize: Qt.size(24, 24)
                                        source: parent.modelData.source
                                        fillMode: Image.PreserveAspectFit
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        visible: appIcon.status !== Image.Ready
                                        text: "\ue7f4"
                                        font.family: root.bar.theme.bar.iconFont.family
                                        font.pixelSize: 12
                                        color: root.bar.theme.colors.textOnAccent
                                    }
                                }
                            }
                        }
                    }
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
