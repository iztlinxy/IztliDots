import Yasb.Widgets as Builtin
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: 36
    tooltip: "Sesion y energia"
    Builtin.PowerMenu {
        bar: root.bar
        anchors.centerIn: parent
        settings.icon: "\ue7e8"
        settings.iconSize: 20
        settings.textColor: root.bar.theme.colors.textOnAccent
        settings.showUser: false
        settings.animationDuration: 120
        settings.buttons: [
            { action: "lock", label: "Bloquear" },
            { action: "sleep", label: "Suspender" },
            { action: "signout", label: "Cerrar sesion" },
            { action: "restart", label: "Reiniciar" },
            { action: "shutdown", label: "Apagar" }
        ]
    }
}
