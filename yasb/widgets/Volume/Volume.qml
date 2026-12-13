import QtQuick
import Yasb.Bar
import Yasb.Widgets as Builtin

Item {
    id: root
    required property BarBase bar
    implicitWidth: 24
    implicitHeight: 32

    Builtin.Volume {
        bar: root.bar
        anchors.centerIn: parent
        settings.label: ""
        settings.mutedText: "Silencio"
        settings.noDeviceText: "Sin audio"
        settings.iconSize: 16
        settings.showApps: false
        settings.beepOnRelease: false
    }
}
