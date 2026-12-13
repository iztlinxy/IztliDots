import QtQuick
import Yasb.Widgets as Builtin
import "../../components" as Local
import "../SidebarApps" as Apps
import "../SidebarPower" as Power

Local.BarItem {
    id: root
    implicitWidth: bar.width
    implicitHeight: sections.implicitHeight
    readonly property bool compact: bar.height < 900
    Column {
        id: sections
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        spacing: 8
        Apps.SidebarApps { bar: root.bar; width: parent.width }
        Item {
            width: parent.width
            height: root.compact ? 60 : 84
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
                settings.format: "HH\nmm"
                settings.alternateFormat: "dd\nMMM"
                color: root.bar.theme.colors.textOnAccent
                settings.font.pixelSize: root.compact ? 13 : 16
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 32
            height: status.implicitHeight + 12
            radius: 16
            color: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.07)
            Column {
                id: status
                anchors.centerIn: parent
                spacing: 4
                Item {
                    width: 28; height: 22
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
                    width: 28; height: 22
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
                    width: 28; height: 22
                    Builtin.Volume {
                        bar: root.bar
                        anchors.centerIn: parent
                        settings.iconSize: 16
                        settings.label: ""
                        settings.textColor: root.bar.theme.colors.textOnAccent
                        settings.showApps: false
                        settings.beepOnRelease: false
                    }
                }
                Power.SidebarPower { bar: root.bar; width: 28; implicitHeight: 28 }
            }
        }
    }
}
