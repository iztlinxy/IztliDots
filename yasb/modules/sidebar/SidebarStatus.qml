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
    readonly property font panelTitleFont: Qt.font({ family: Typography.sans, pixelSize: 14 })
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
            sourceComponent: Builtin.Notifications {
                bar: root.bar
                settings.popupTitleFont: root.panelTitleFont
                settings.popupSecondaryBackgroundColor: root.bar.theme.colors.card
                settings.iconSize: 16
                settings.badgeColor: Caelestia.primary
                settings.icon: Symbols.notifications
                settings.doNotDisturbIcon: Symbols.do_not_disturb_on
                settings.popupIcons.doNotDisturb: Symbols.do_not_disturb_on
                settings.popupIcons.clearAll: Symbols.delete_sweep
                settings.popupIcons.dismiss: Symbols.close
                settings.popupIcons.empty: Symbols.notifications
                settings.popupIcons.open: Symbols.chevron_right
            }
        }
        Icon {
            active: Desktop.enabled("keyboard")
            sourceComponent: Builtin.Language {
                bar: root.bar
                settings.popupTitleFont: root.panelTitleFont
                settings.popupSecondaryBackgroundColor: root.bar.theme.colors.card
                settings.label: ""
                settings.alternateLabel: ""
                settings.icon: Symbols.keyboard
                settings.popupIcons.layout: Symbols.keyboard
                settings.popupIcons.open: Symbols.chevron_right
                settings.capsLockColor: Caelestia.tertiary
            }
        }
        Icon {
            active: Desktop.enabled("volume")
            sourceComponent: Builtin.Volume {
                bar: root.bar
                settings.popupTitleFont: root.panelTitleFont
                settings.popupSecondaryBackgroundColor: root.bar.theme.colors.card
                settings.label: ""
                settings.scrollStep: Desktop.volumeStep
                settings.icons: [Symbols.volume_mute, Symbols.volume_down, Symbols.volume_down_alt, Symbols.volume_up]
                settings.mutedIcon: Symbols.volume_off
                settings.popupIcons.device: Symbols.speaker
                settings.popupIcons.check: Symbols.check
                settings.popupIcons.open: Symbols.chevron_right
                settings.popupIcons.expand: Symbols.expand_more
                settings.popupIcons.collapse: Symbols.expand_less
            }
        }
        Icon {
            active: Desktop.enabled("microphone")
            sourceComponent: Builtin.Microphone {
                bar: root.bar
                settings.popupTitleFont: root.panelTitleFont
                settings.popupSecondaryBackgroundColor: root.bar.theme.colors.card
                settings.label: ""
                settings.icon: Symbols.mic
                settings.mutedIcon: Symbols.mic_off
                settings.popupIcons.device: Symbols.mic
                settings.popupIcons.check: Symbols.check
                settings.popupIcons.open: Symbols.chevron_right
                settings.popupIcons.expand: Symbols.expand_more
                settings.popupIcons.collapse: Symbols.expand_less
            }
        }
        Icon {
            active: Desktop.enabled("network")
            sourceComponent: Builtin.Network {
                bar: root.bar
                settings.popupTitleFont: root.panelTitleFont
                settings.popupSecondaryBackgroundColor: root.bar.theme.colors.card
                settings.label: ""
                settings.hideIfEthernet: false
                settings.wifiIcons: Symbols.wifiLevels
                settings.mobileIcons: Symbols.cellularLevels
                settings.ethernetIcon: Symbols.lan
                settings.otherIcon: Symbols.globe
                settings.disconnectedIcon: Symbols.wifi_off
                settings.noInternetIcon: Symbols.public_off
                settings.popupIcons.refresh: Symbols.refresh
                settings.popupIcons.wifi: Symbols.wifi
                settings.popupIcons.secured: [Symbols.wifi_lock]
                settings.popupIcons.unsecured: Symbols.wifiLevels
            }
        }
        Icon {
            active: Desktop.enabled("bluetooth")
            sourceComponent: Builtin.Bluetooth {
                bar: root.bar
                settings.popupTitleFont: root.panelTitleFont
                settings.popupSecondaryBackgroundColor: root.bar.theme.colors.card
                settings.label: ""
                settings.connectedColor: Caelestia.primary
                settings.offColor: Caelestia.outline
                settings.offIcon: Symbols.bluetooth_disabled
                settings.onIcon: Symbols.bluetooth
                settings.connectedIcon: Symbols.bluetooth_connected
                settings.popupIcons.devices: Symbols.devicesByKind
                settings.popupIcons.battery: [Symbols.battery_0_bar, Symbols.battery_2_bar,
                    Symbols.battery_4_bar, Symbols.battery_6_bar, Symbols.battery_full]
                settings.popupIcons.refresh: Symbols.refresh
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
