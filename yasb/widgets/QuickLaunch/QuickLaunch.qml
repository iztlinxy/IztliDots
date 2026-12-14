import QtQuick
import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: 36
    Builtin.QuickLaunch {
        bar: root.bar
        anchors.centerIn: parent
        settings.icon: "仙"
        settings.iconSize: 26
        settings.iconFont.family: "Microsoft YaHei"
        settings.iconFont.weight: Font.DemiBold
        settings.textColor: root.bar.vertical ? root.bar.theme.colors.textOnAccent : root.bar.theme.colors.textSecondary
        settings.placeholder: "Buscar aplicaciones..."
        settings.apps.enabled: true
        settings.githubNotifications.enabled: false
        settings.fileSearch.enabled: false
        settings.calculator.enabled: true
    }
}
