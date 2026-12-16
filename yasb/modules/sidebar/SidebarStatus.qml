import QtQuick
import Yasb.Bar
import Yasb.Widgets as Builtin

Rectangle {
    id: root
    required property BarBase bar
    width: 28
    height: status.implicitHeight + 12
    radius: 14
    color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.07)
    Column {
        id: status
        anchors.centerIn: parent
        spacing: 4
        Item {
            width: 24; height: 22
            Builtin.Network {
                bar: root.bar
                anchors.centerIn: parent
                settings.iconSize: 16
                settings.label: ""
                settings.textColor: root.bar.theme.colors.textOnAccent
                settings.hideIfEthernet: false
            }
        }
        Item {
            width: 24; height: 22
            Builtin.Bluetooth {
                bar: root.bar
                anchors.centerIn: parent
                settings.iconSize: 16
                settings.label: ""
                settings.textColor: root.bar.theme.colors.textOnAccent
                settings.connectedColor: root.bar.theme.colors.textOnAccent
                settings.offColor: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.35)
            }
        }
        Item {
            width: 24; height: 22
            visible: battery.shown
            Builtin.Battery {
                id: battery
                bar: root.bar
                anchors.centerIn: parent
                settings.iconSize: 16
                settings.label: ""
                settings.textColor: root.bar.theme.colors.textOnAccent
                settings.hideUnsupported: true
                settings.alternateLabel: ""
                settings.blinkCharging: false
            }
        }
        SidebarPowerPlans {
            bar: root.bar
            width: 24; height: 22
        }
    }
}
