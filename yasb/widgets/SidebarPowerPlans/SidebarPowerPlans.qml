import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import "../../components" as Local

Button {
    id: root
    required property BarBase bar
    implicitWidth: 24
    implicitHeight: 22
    padding: 0
    hoverEnabled: true
    property bool hoverRegionActive: false
    onHoverRegionActiveChanged: {
        if (hoverRegionActive) {
            closeTimer.stop()
            if (!panel.visible) openTimer.restart()
        } else {
            openTimer.stop()
            if (panel.visible) closeTimer.restart()
        }
    }
    readonly property var mainPlans: [
        { id: "a1841308-3541-4fab-bc81-f71556f20b4a", name: "Economizador", icon: "saver" },
        { id: "381b4222-f694-41f0-9685-ff5bb260df2e", name: "Equilibrado", icon: "balanced" },
        { id: "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c", name: "Alto rendimiento", icon: "performance" }
    ]
    readonly property string activePlan: PowerPlans.plans.find(plan => plan.id === PowerPlans.activeId)?.name || "Desconocido"
    readonly property string activeIcon: mainPlans.find(plan => plan.id === PowerPlans.activeId)?.icon || "performance"
    Accessible.name: "Planes de energía. Perfil actual: " + activePlan
    function showPanel() {
        openTimer.stop()
        closeTimer.stop()
        if (!root.Window.window?.visible || panel.visible) return
        if (!PowerPlans.loading) PowerPlans.refresh()
        panel.showPanel()
    }
    onClicked: {
        openTimer.stop()
        closeTimer.stop()
        if (panel.visible) panel.close()
        else showPanel()
    }
    Component.onCompleted: if (!PowerPlans.loading) PowerPlans.refresh()
    Timer { id: openTimer; interval: 180; onTriggered: root.showPanel() }
    Timer {
        id: closeTimer
        interval: 350
        onTriggered: if (!root.hoverRegionActive && !panel.hovered) panel.close()
    }

    background: Rectangle {
        radius: 11
        color: root.down ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.18)
            : root.hovered || root.activeFocus ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12) : "transparent"
    }
    contentItem: Item {
        Local.PowerProfileIcon {
            anchors.centerIn: parent
            width: 16; height: 16
            profile: root.activeIcon
            color: root.bar.theme.colors.textOnAccent
        }
    }
    Connections {
        target: root.Window.window
        function onVisibleChanged() {
            if (!root.Window.window?.visible) { openTimer.stop(); closeTimer.stop(); panel.hide() }
        }
        function onXChanged() { openTimer.stop(); closeTimer.stop(); panel.hide() }
        function onYChanged() { openTimer.stop(); closeTimer.stop(); panel.hide() }
    }
    Local.SidePanel {
        id: panel
        ownerBar: root.bar
        docked: true
        dockToBottom: true
        anchor: root
        title: "Perfil de energía"
        width: 300
        height: content.implicitHeight + 32 + 2 * dockInset
        onHoveredChanged: {
            if (hovered) closeTimer.stop()
            else if (visible && !root.hoverRegionActive) closeTimer.restart()
        }
        onVisibleChanged: if (!visible) { openTimer.stop(); closeTimer.stop() }
        Column {
            id: content
            x: 16; y: 16 + panel.dockInset
            width: parent.width - 32 - panel.dockInset
            spacing: 8
            Label {
                width: parent.width
                text: "Perfil de energía: " + root.activePlan
                wrapMode: Text.Wrap
                font.pixelSize: 14
                color: root.bar.theme.colors.textOnAccent
            }
            Rectangle {
                width: parent.width
                height: 48
                radius: 24
                color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.07)
                Row {
                    anchors.fill: parent
                    anchors.margins: 4
                    Repeater {
                        model: root.mainPlans
                        delegate: Button {
                            id: option
                            required property var modelData
                            readonly property bool selected: modelData.id === PowerPlans.activeId
                            readonly property bool available: PowerPlans.plans.some(plan => plan.id === modelData.id)
                            width: parent.width / 3
                            height: parent.height
                            padding: 0
                            hoverEnabled: true
                            enabled: available && !PowerPlans.loading
                            Accessible.role: Accessible.RadioButton
                            Accessible.name: modelData.name
                            Accessible.checkable: true
                            Accessible.checked: selected
                            onClicked: PowerPlans.selectPlan(modelData.id)
                            background: Item {
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 40; height: 40
                                    radius: 20
                                    color: option.selected ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.22)
                                        : option.hovered || option.activeFocus ? Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12) : "transparent"
                                    border.width: option.activeFocus ? 1 : 0
                                    border.color: root.bar.theme.colors.textOnAccent
                                }
                            }
                            contentItem: Item {
                                Local.PowerProfileIcon {
                                    anchors.centerIn: parent
                                    width: 22; height: 22
                                    profile: option.modelData.icon
                                    color: Qt.alpha(root.bar.theme.colors.textOnAccent, option.available ? 1 : 0.35)
                                }
                            }
                        }
                    }
                }
            }
            Label {
                width: parent.width
                visible: PowerPlans.loading || PowerPlans.error !== ""
                text: PowerPlans.error || "Actualizando planes..."
                wrapMode: Text.Wrap
                color: root.bar.theme.colors.textOnAccent
            }
        }
    }
}
