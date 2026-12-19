pragma ComponentBehavior: Bound

import QtQuick
import "../../settings"
import QtQuick.Controls
import Yasb.Bar
import "../../services" as Services
import "../../components" as Local

Local.BarItem {
    id: root
    readonly property color capsuleColor: bar.theme.colors.card
    readonly property color activeColor: bar.theme.colors.accent
    readonly property color iconColor: bar.theme.colors.text
    readonly property color activeIconColor: bar.theme.colors.textOnAccent
    readonly property color emptyColor: bar.theme.colors.textTertiary
    implicitWidth: 28
    readonly property Bar frame: bar as Bar
    readonly property real available: bar.height - bar.topPadding - bar.bottomPadding
        - (frame?.bottomSlot.contentLength ?? 0) - 28 - 3 * bar.spacing
    implicitHeight: Math.max(34, Math.min(desktops.implicitHeight + 12, Math.floor(bar.height * 0.36), available))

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

    Services.WorkspaceCatalog {
        id: glaze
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
        anchors.topMargin: 6
        anchors.bottomMargin: 6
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
                    font.family: Typography.workspaces
                    required property var modelData
                    readonly property bool current: modelData.focused
                    readonly property bool populated: modelData.windowCount > 0
                    readonly property string windowCountText: modelData.windowCount === 1 ? "1 window"
                        : modelData.windowCount + " windows"
                    readonly property color foreground: current ? root.activeIconColor : root.iconColor
                    readonly property color surface: current ? root.activeColor
                        : hovered ? Qt.alpha(root.iconColor, 0.12) : "transparent"
                    width: viewport.width
                    height: 24
                    padding: 0
                    enabled: glaze.connected
                    hoverEnabled: true
                    Accessible.name: "Workspace " + modelData.name + ", " + windowCountText
                    onActiveFocusChanged: {
                        if (activeFocus) viewport.contentY = Math.min(y, Math.max(0, viewport.contentHeight - viewport.height))
                    }
                    ToolTip.visible: hovered
                    ToolTip.text: (modelData.displayName || "Workspace " + modelData.name)
                        + (modelData.focused ? " · active" : modelData.displayed ? " · visible on another monitor" : "")
                        + (glaze.connected ? " · " + windowCountText : " · GlazeWM disconnected")
                    onClicked: glaze.activateWorkspace(modelData.name)
                    background: Rectangle {
                        anchors.centerIn: parent
                        width: 24; height: 24
                        radius: width / 2
                        color: workspace.surface
                    }
                    contentItem: Item {
                        UiText {
                            id: number
                            anchors.centerIn: parent
                            visible: workspace.current || workspace.hovered || workspace.visualFocus
                            text: workspace.modelData.name
                            font.family: Typography.workspaces
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: workspace.foreground
                        }
                        MaterialIcon {
                            anchors.centerIn: parent
                            visible: !number.visible && workspace.populated
                            text: Symbols.desktop_windows
                            font.pixelSize: 15
                            color: workspace.foreground
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: 4; height: 4; radius: 2
                            visible: !number.visible && !workspace.populated
                            color: root.emptyColor
                        }
                    }
                }
            }
        }
    }
    UiText {
        font.family: Typography.workspaces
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
