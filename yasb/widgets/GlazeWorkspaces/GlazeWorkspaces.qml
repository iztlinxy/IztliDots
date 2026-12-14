import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl as ControlsImpl
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    readonly property color capsuleColor: bar.theme.colors.card
    readonly property color activeColor: bar.theme.colors.accent
    readonly property color iconColor: bar.theme.colors.text
    readonly property color activeIconColor: bar.theme.colors.textOnAccent
    readonly property color emptyColor: bar.theme.colors.textDisabled
    implicitWidth: 28
    implicitHeight: Math.min(Math.max(34, desktops.implicitHeight + 16), Math.max(100, Math.floor(bar.height * 0.36)))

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
    Rectangle {
        id: capsule
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(28, parent.width)
        height: parent.height
        radius: width / 2
        color: root.capsuleColor
    }
    Flickable {
        id: viewport
        anchors.fill: capsule
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        anchors.leftMargin: 3
        anchors.rightMargin: 3
        contentWidth: width
        contentHeight: desktops.implicitHeight
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        Column {
            id: desktops
            width: viewport.width
            spacing: 8
            Repeater {
                id: workspaceButtons
                model: glaze.workspaces
                delegate: Button {
                    id: workspace
                    required property var modelData
                    readonly property bool current: modelData.focused
                    readonly property var appIcons: modelData.icons || []
                    readonly property bool populated: modelData.windowCount > 0
                    readonly property color foreground: current ? root.activeIconColor : root.iconColor
                    readonly property color surface: current ? root.activeColor
                        : hovered ? root.bar.theme.colors.hover : root.capsuleColor
                    width: viewport.width
                    height: contents.implicitHeight + 16
                    leftPadding: 3; rightPadding: 3
                    topPadding: 8; bottomPadding: 8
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
                        radius: width / 2
                        color: workspace.surface
                    }
                    contentItem: Column {
                        id: contents
                        spacing: 8
                        Canvas {
                            id: pacman
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 14; height: 14
                            visible: workspace.current || workspace.populated
                            readonly property color ink: workspace.foreground
                            readonly property color eye: workspace.surface
                            onInkChanged: requestPaint()
                            onEyeChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.reset()
                                ctx.scale(width / 18, height / 18)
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
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 4; height: 4; radius: 2
                            visible: !pacman.visible
                            color: root.emptyColor
                        }
                        Column {
                            width: parent.width
                            spacing: 8
                            visible: workspace.appIcons.length > 0
                            Repeater {
                                model: workspace.appIcons
                                delegate: Item {
                                    required property var modelData
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 16; height: 16
                                    Accessible.name: modelData.title || "Aplicacion"
                                    ControlsImpl.IconImage {
                                        id: appIcon
                                        anchors.fill: parent
                                        sourceSize: Qt.size(32, 32)
                                        source: parent.modelData.source
                                        fillMode: Image.PreserveAspectFit
                                        color: workspace.foreground
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        visible: appIcon.status !== Image.Ready
                                        text: "\ue7f4"
                                        font.family: root.bar.theme.bar.iconFont.family
                                        font.pixelSize: 16
                                        color: workspace.foreground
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
        color: root.emptyColor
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
