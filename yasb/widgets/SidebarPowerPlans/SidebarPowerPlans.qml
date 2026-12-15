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
    readonly property var mainPlans: [
        { id: "a1841308-3541-4fab-bc81-f71556f20b4a", name: "Economizador", icon: "saver" },
        { id: "381b4222-f694-41f0-9685-ff5bb260df2e", name: "Equilibrado", icon: "balanced" },
        { id: "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c", name: "Alto rendimiento", icon: "performance" }
    ]
    readonly property string activePlan: PowerPlans.plans.find(plan => plan.id === PowerPlans.activeId)?.name || "Desconocido"
    readonly property string activeIcon: mainPlans.find(plan => plan.id === PowerPlans.activeId)?.icon || "performance"
    Accessible.name: "Planes de energía. Perfil actual: " + activePlan
    onClicked: {
        if (!panel.visible && !PowerPlans.loading) PowerPlans.refresh()
        panel.toggle()
    }
    Component.onCompleted: if (!PowerPlans.loading) PowerPlans.refresh()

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
        function onVisibleChanged() { if (!root.Window.window?.visible) panel.hide() }
        function onXChanged() { if (panel.visible) panel.hide() }
        function onYChanged() { if (panel.visible) panel.hide() }
    }
    Local.SidePanel {
        id: panel
        ownerBar: root.bar
        anchor: root
        title: "Perfil de energía"
        width: 300
        height: content.implicitHeight + 32
        Column {
            id: content
            x: 16; y: 16
            width: parent.width - 32
            spacing: 8
            Label {
                width: parent.width
                text: "Perfil de energía: " + root.activePlan
                wrapMode: Text.Wrap
                font.pixelSize: 14
                color: root.bar.theme.colors.text
            }
            Rectangle {
                width: parent.width
                height: 48
                radius: 24
                color: root.bar.theme.colors.card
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
                                    color: option.selected ? root.bar.theme.colors.selected
                                        : option.hovered || option.activeFocus ? root.bar.theme.colors.hover : "transparent"
                                    border.width: option.activeFocus ? 1 : 0
                                    border.color: root.bar.theme.colors.accent
                                }
                            }
                            contentItem: Item {
                                Local.PowerProfileIcon {
                                    anchors.centerIn: parent
                                    width: 22; height: 22
                                    profile: option.modelData.icon
                                    color: option.available ? root.bar.theme.colors.text : root.bar.theme.colors.textDisabled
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
                color: PowerPlans.error ? root.bar.theme.colors.critical : root.bar.theme.colors.textSecondary
            }
        }
    }
}
