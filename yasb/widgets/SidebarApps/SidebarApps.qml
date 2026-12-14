import QtQuick
import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    implicitWidth: bar.width
    implicitHeight: Math.min(apps.implicitHeight, bar.height < 900 ? 56 : 112)
    Flickable {
        id: viewport
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(28, parent.width)
        height: parent.height
        contentWidth: width
        contentHeight: apps.implicitHeight
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        Builtin.Taskbar {
            id: apps
            bar: root.bar
            width: viewport.width
            height: implicitHeight
            settings.iconSize: 18
            settings.buttonPadding: 4
            settings.buttonMargin: 4
            settings.buttonRadius: 10
            settings.spacing: 4
            settings.titles: "never"
            settings.onlyThisScreen: false
            settings.onlyVisible: false
            settings.showCount: false
            settings.showIndicator: false
            settings.preview: false
            settings.animation: false
            settings.hoverColor: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12)
            settings.selectedColor: "transparent"
            settings.indicatorColor: root.bar.theme.colors.textOnAccent
        }
    }
}
