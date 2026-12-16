pragma ComponentBehavior: Bound

import QtQuick
import Yasb.Bar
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

    Column {
        id: status
        anchors.centerIn: parent
        spacing: root.bar.height < 760 ? 1 : 4
        StatusItem {
            active: Desktop.enabled("notifications")
            sourceComponent: Builtin.Notifications { bar: root.bar; settings.iconSize: 16; settings.badgeColor: Caelestia.primary }
        }
        StatusItem {
            active: Desktop.enabled("keyboard")
            sourceComponent: Builtin.Language {
                bar: root.bar
                settings.label: "{lang[iso_language_code]}"
                settings.alternateLabel: "{lang[country_code]}"
                settings.icon: ""
                settings.font.pixelSize: 11
                settings.font.weight: Font.Bold
                settings.capsLockColor: Caelestia.tertiary
            }
        }
        StatusItem {
            active: Desktop.enabled("volume")
            sourceComponent: Builtin.Volume { bar: root.bar; settings.label: ""; settings.scrollStep: Desktop.volumeStep }
        }
        StatusItem {
            active: Desktop.enabled("microphone")
            sourceComponent: Builtin.Microphone { bar: root.bar; settings.label: "" }
        }
        StatusItem {
            active: Desktop.enabled("network")
            sourceComponent: Builtin.Network { bar: root.bar; settings.label: ""; settings.hideIfEthernet: false }
        }
        StatusItem {
            active: Desktop.enabled("bluetooth")
            sourceComponent: Builtin.Bluetooth {
                bar: root.bar
                settings.label: ""
                settings.connectedColor: Caelestia.primary
                settings.offColor: Caelestia.outline
            }
        }
        StatusItem {
            active: Desktop.enabled("battery")
            visible: (item as Builtin.Battery)?.shown ?? false
            sourceComponent: Builtin.Battery {
                bar: root.bar
                settings.label: ""
                settings.hideUnsupported: true
                settings.alternateLabel: ""
                settings.blinkCharging: false
            }
        }
        StatusItem {
            active: Desktop.enabled("powerPlans")
            sourceComponent: SidebarPowerPlans { bar: root.bar }
        }
    }
}
