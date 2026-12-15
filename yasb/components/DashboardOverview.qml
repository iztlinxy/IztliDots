import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb.Bar

Item {
    id: root
    required property BarBase bar

    component NumberedPanel: Rectangle {
        required property int number
        color: root.bar.theme.colors.card
        radius: 22
        Accessible.role: Accessible.StaticText
        Accessible.name: "Panel " + number
        Label {
            anchors.centerIn: parent
            text: parent.number
            font.pixelSize: 28
            font.weight: Font.DemiBold
            color: root.bar.theme.colors.text
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 12
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(140, root.height * 0.29)
                spacing: 12
                NumberedPanel {
                    number: 1
                    Layout.preferredWidth: root.width * 0.29
                    Layout.fillHeight: true
                }
                NumberedPanel {
                    number: 2
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12
                NumberedPanel {
                    number: 3
                    Layout.preferredWidth: 78
                    Layout.fillHeight: true
                }
                NumberedPanel {
                    number: 4
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
                NumberedPanel {
                    number: 5
                    Layout.preferredWidth: 90
                    Layout.fillHeight: true
                }
            }
        }
        NumberedPanel {
            number: 6
            Layout.preferredWidth: Math.max(200, root.width * 0.255)
            Layout.fillHeight: true
        }
    }
}
