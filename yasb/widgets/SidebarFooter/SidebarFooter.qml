import QtQuick
import Yasb.Widgets as Builtin
import "../../components" as Local
import "../SidebarApps" as Apps
import "../SidebarPower" as Power
import "../SidebarPowerPlans" as Plans

Local.BarItem {
    id: root
    implicitWidth: bar.width
    implicitHeight: sections.implicitHeight
    readonly property bool compact: bar.height < 900
    HoverHandler {
        id: footerHover
        margin: root.bar.padding
    }
    Column {
        id: sections
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        spacing: 10
        Apps.SidebarApps { bar: root.bar; width: parent.width }
        Item {
            width: parent.width
            height: root.compact ? 76 : 84
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                text: "\ue787"
                font.family: root.bar.theme.bar.iconFont.family
                font.pixelSize: 15
                color: root.bar.theme.colors.textOnAccent
            }
            Builtin.Clock {
                bar: root.bar
                anchors.horizontalCenter: parent.horizontalCenter
                y: 22
                horizontalAlignment: Text.AlignHCenter
                settings.locale: "es_MX"
                textFormat: Text.RichText
                settings.format: "hh'<br/>'mm'<br/><span style=\"font-size:9px\">'ap'</span>'"
                settings.alternateFormat: "dd'<br/>'MMM"
                color: root.bar.theme.colors.textOnAccent
                settings.font.pixelSize: root.compact ? 13 : 14
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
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
                Plans.SidebarPowerPlans {
                    bar: root.bar
                    hoverRegionActive: footerHover.hovered
                    width: 24; height: 22
                }
            }
        }
        Power.SidebarPower {
            bar: root.bar
            anchors.horizontalCenter: parent.horizontalCenter
            width: 28
        }
    }
}
