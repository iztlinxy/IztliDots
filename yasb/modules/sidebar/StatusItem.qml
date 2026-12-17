import QtQuick
import Yasb.Common
import "../../settings"

Loader {
    id: root
    anchors.horizontalCenter: parent.horizontalCenter
    height: 22
    visible: active

    property BackdropPopup panel: null
    readonly property bool panelVisible: panel?.visible ?? false
    property bool hoverOpened: false
    signal panelOpened(BackdropPopup popup)

    function updateCloseTimer() {
        if (hoverOpened && panelVisible && !triggerHover.hovered && !panelHover.hovered) closeTimer.restart()
        else closeTimer.stop()
    }

    onLoaded: {
        // The stock widgets keep their popup in the item's nonvisual resources.
        for (const resource of item.resources) {
            const popup = resource as BackdropPopup
            if (!popup) continue
            panel = popup
            break
        }
    }
    onItemChanged: if (!item) panel = null
    onVisibleChanged: {
        if (visible) return
        openTimer.stop()
        panel?.hide()
    }
    onPanelVisibleChanged: {
        if (panelVisible) {
            openTimer.stop()
            panelOpened(panel)
        } else {
            hoverOpened = false
        }
        updateCloseTimer()
    }

    Binding {
        target: root.panel?.backdropItem ?? null
        property: "transformOrigin"
        value: Item.Left
        when: root.panel !== null && !(root.panel as StatusPanel)
    }
    HoverHandler {
        id: triggerHover
        enabled: root.panel !== null
        onHoveredChanged: {
            if (hovered && (!root.panelVisible || root.panel?.closing)) openTimer.restart()
            else openTimer.stop()
            root.updateCloseTimer()
        }
    }
    HoverHandler {
        id: panelHover
        parent: root.panel?.backdropItem ?? null
        enabled: root.panelVisible
        onHoveredChanged: root.updateCloseTimer()
    }
    Timer {
        id: openTimer
        interval: Desktop.hoverDelay
        onTriggered: {
            if (!triggerHover.hovered || !root.visible || root.panelVisible || !root.panel) return
            root.hoverOpened = true
            root.item.togglePopup()
        }
    }
    Timer {
        id: closeTimer
        interval: Desktop.closeDelay
        onTriggered: root.panel?.close()
    }
}
