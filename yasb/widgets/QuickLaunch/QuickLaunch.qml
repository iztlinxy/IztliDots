import QtQuick
import Yasb
import "../../components" as Local

Local.BarItem {
    id: root
    implicitHeight: 28
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Abrir Quick Launch"
    function toggleLauncher() {
        if (launcher.status !== Loader.Ready)
            launcher.setSource(Qt.resolvedUrl("../../components/BottomLauncher.qml"), { bar: root.bar })
        if (launcher.item) launcher.item.toggle()
    }
    Accessible.onPressAction: toggleLauncher()
    Keys.onReturnPressed: toggleLauncher()
    Keys.onSpacePressed: toggleLauncher()
    Hotkey {
        keys: root.bar.edge === "left" ? "alt+space" : ""
        screen: "active"
        onActivated: root.toggleLauncher()
    }
    Loader {
        id: launcher
    }
    Text {
        anchors.centerIn: parent
        text: "仙"
        font.family: "Microsoft YaHei"
        font.weight: Font.DemiBold
        font.pixelSize: 22
        color: root.bar.vertical ? root.bar.theme.colors.textOnAccent : root.bar.theme.colors.textSecondary
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleLauncher()
    }
}
