import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar

Item {
    id: root
    required property BarBase bar
    property bool monitorExclusive: true
    property string emptyText: "Escritorio"
    implicitWidth: 24
    implicitHeight: 28

    ActiveWindowTracker {
        id: tracker
        screenName: root.bar.screenName
        monitorExclusive: root.monitorExclusive
        noWindowLabel: root.emptyText
        label: "{win[title]}"
    }

    Image {
        id: appIcon
        anchors.centerIn: parent
        width: 18
        height: 18
        sourceSize: Qt.size(18, 18)
        source: tracker.icon
        visible: status === Image.Ready
    }

    Text {
        anchors.centerIn: parent
        text: "\ue7f4"
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 18
        color: root.bar.theme.colors.textSecondary
        visible: appIcon.status !== Image.Ready
    }

    ToolTip.visible: mouse.containsMouse
    ToolTip.text: tracker.text
    ToolTip.delay: 500

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
    }
}
