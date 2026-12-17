pragma ComponentBehavior: Bound

import QtQuick
import Yasb.Bar
import Yasb.Common
import Yasb.Widgets as Builtin
import "../../settings"

Rectangle {
    id: root
    required property BarBase bar
    width: 28
    visible: status.implicitHeight > 0
    height: status.implicitHeight + 12
    radius: 14
    color: Caelestia.card
    property BackdropPopup currentPanel: null

    component Icon: StatusItem {
        ownerBar: root.bar
        onPanelOpened: popup => {
            if (root.currentPanel !== popup) root.currentPanel?.close()
            root.currentPanel = popup
        }
    }

    Column {
        id: status
        anchors.centerIn: parent
        width: parent.width
        spacing: root.bar.height < 760 ? 1 : 4
        Icon {
            active: Desktop.enabled("notifications")
            sourceComponent: Builtin.Notifications { bar: root.bar; settings.iconSize: 16; settings.badgeColor: Caelestia.primary }
        }
        Icon {
            active: Desktop.enabled("keyboard")
            sourceComponent: Builtin.Language {
                bar: root.bar
                settings.label: ""
                settings.alternateLabel: ""
                settings.icon: "\ue765"
                settings.capsLockColor: Caelestia.tertiary
            }
        }
        Icon {
            active: Desktop.enabled("volume")
            sourceComponent: Builtin.Volume { bar: root.bar; settings.label: ""; settings.scrollStep: Desktop.volumeStep }
        }
        Icon {
            active: Desktop.enabled("microphone")
            sourceComponent: Builtin.Microphone { bar: root.bar; settings.label: "" }
        }
        Icon {
            active: Desktop.enabled("network")
            sourceComponent: Builtin.Network { bar: root.bar; settings.label: ""; settings.hideIfEthernet: false }
        }
        Icon {
            active: Desktop.enabled("bluetooth")
            sourceComponent: Builtin.Bluetooth {
                bar: root.bar
                settings.label: ""
                settings.connectedColor: Caelestia.primary
                settings.offColor: Caelestia.outline
            }
        }
        Icon {
            active: Desktop.enabled("battery")
            visible: (item as SidebarBattery)?.shown ?? false
            sourceComponent: SidebarBattery { bar: root.bar }
        }
        Icon {
            active: Desktop.enabled("powerPlans")
            sourceComponent: SidebarPowerPlans { bar: root.bar }
        }
    }
}
