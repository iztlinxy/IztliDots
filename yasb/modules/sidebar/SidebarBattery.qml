import QtQuick
import QtQuick.Controls
import Yasb.Widgets as Builtin

Builtin.Battery {
    id: root
    settings.label: ""
    settings.alternateLabel: ""
    settings.hideUnsupported: true
    settings.blinkCharging: false
    activeFocusOnTab: shown
    Accessible.role: Accessible.Button
    Accessible.name: `Batería ${info.percent} %`
    Accessible.expanded: panel.visible
    Accessible.onPressAction: togglePopup()
    Keys.onReturnPressed: togglePopup()
    Keys.onSpacePressed: togglePopup()

    function togglePopup() { panel.toggle() }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.togglePopup()
    }

    StatusPanel {
        id: panel
        ownerBar: root.bar
        anchor: root
        title: "Batería"
        width: 220
        height: details.implicitHeight + 32 + 2 * dockInset

        Column {
            id: details
            x: 16
            y: 16 + panel.dockInset
            spacing: 4
            Label {
                text: `Batería · ${root.info.percent} %`
                color: root.bar.theme.colors.text
                font.pixelSize: 16
            }
            Label {
                text: root.info.charging ? "Cargando" : root.pluggedIn ? "Conectada a la corriente" : "En batería"
                color: root.bar.theme.colors.textSecondary
            }
        }
    }
}
