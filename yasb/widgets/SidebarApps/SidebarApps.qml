import QtQuick
import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    implicitWidth: bar.width
    implicitHeight: Math.min(apps.implicitHeight, bar.height < 900 ? 56 : 100)
    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: apps.implicitHeight
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        Builtin.Taskbar {
            id: apps
            bar: root.bar
            width: root.width
            height: implicitHeight
            settings.iconSize: 18
            settings.buttonPadding: 4
            settings.buttonMargin: 4
            settings.buttonRadius: 12
            settings.spacing: 3
            settings.titles: "never"
            settings.onlyThisScreen: false
            settings.onlyVisible: false
            settings.showCount: false
            settings.preview: false
            settings.animation: false
            settings.hoverColor: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.12)
            settings.selectedColor: Qt.alpha(root.bar.theme.colors.textOnAccent, 0.18)
            settings.indicatorColor: root.bar.theme.colors.textOnAccent
        }
    }
}
