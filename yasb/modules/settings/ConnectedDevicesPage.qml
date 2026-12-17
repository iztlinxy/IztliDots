pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Yasb
import "../../components"
import "../../settings"

Column {
    id: root
    required property bool active
    signal revealRequested(Item item)

    readonly property var icons: ({
        headphones: "\ue7f6", headset: "\ue95b", speaker: "\ue7f5",
        phone: "\ue8ea", tablet: "\ue70a", laptop: "\ue7f8", computer: "\ue950",
        keyboard: "\ue765", mouse: "\ue962", controller: "\ue7fc", watch: "\ue918", camera: "\ue722"
    })
    property string expandedAddress: ""
    property string launchError: ""
    visible: active
    spacing: 14
    onActiveChanged: {
        expandedAddress = ""
        launchError = ""
    }

    function openBluetoothSettings() {
        if (Qt.openUrlExternally("ms-settings:bluetooth")) root.Window.window?.close()
        else launchError = "Could not open Windows Bluetooth settings."
    }

    BluetoothMonitor {
        id: bluetooth
        watching: root.active
        onStatusChanged: if (!radioOn) root.expandedAddress = ""
    }

    Rectangle {
        width: root.width
        height: deviceRows.implicitHeight
        color: Caelestia.card
        radius: 18

        Column {
            id: deviceRows
            width: parent.width

            SettingRow {
                id: power
                width: deviceRows.width
                text: "Bluetooth"
                grouped: true
                selected: bluetooth.radioOn
                enabled: !bluetooth.busy && !bluetooth.pending
                onClicked: bluetooth.setRadio(!bluetooth.radioOn)
                onActiveFocusChanged: if (activeFocus) root.revealRequested(power)
            }

            Repeater {
                id: savedDevices
                model: root.active && bluetooth.radioOn ? bluetooth.devices : null
                delegate: Column {
                    id: device
                    required property string address
                    required property string name
                    required property string kind
                    required property bool connected
                    required property bool canConnect
                    required property bool known
                    readonly property bool expanded: !!address && root.expandedAddress === address
                    readonly property bool working: bluetooth.pending === address
                    readonly property string status: working ? "Updating…" : connected ? "Connected" : "Saved"
                    width: deviceRows.width

                    Divider { width: device.width }
                    T.Button {
                        id: header
                        width: device.width
                        height: 60
                        leftPadding: 14
                        rightPadding: 20
                        focusPolicy: Qt.StrongFocus
                        hoverEnabled: true
                        text: device.name || "Bluetooth device"
                        Accessible.description: device.status
                        Accessible.expanded: device.expanded
                        onClicked: {
                            if (!device.address) root.openBluetoothSettings()
                            else root.expandedAddress = device.expanded ? "" : device.address
                        }
                        onActiveFocusChanged: if (activeFocus) root.revealRequested(header)

                        background: Rectangle {
                            color: header.hovered ? Caelestia.high : "transparent"
                            border.width: header.visualFocus ? 2 : 0
                            border.color: Caelestia.primary
                            radius: 12
                        }
                        contentItem: RowLayout {
                            spacing: 10
                            Rectangle {
                                Layout.preferredWidth: 36
                                Layout.preferredHeight: 36
                                radius: width / 2
                                color: Caelestia.highest
                                Text {
                                    anchors.centerIn: parent
                                    text: root.icons[device.kind] ?? "\ue702"
                                    font.family: "Segoe Fluent Icons"
                                    font.pixelSize: 16
                                    color: Caelestia.muted
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    Layout.fillWidth: true
                                    text: header.text
                                    textFormat: Text.PlainText
                                    font.family: "Segoe UI"
                                    font.pixelSize: 14
                                    color: Caelestia.text
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: device.status
                                    font.family: "Segoe UI"
                                    font.pixelSize: 12
                                    color: device.connected ? Caelestia.primary : Caelestia.muted
                                }
                            }
                            Text {
                                text: "\ue713"
                                font.family: "Segoe Fluent Icons"
                                font.pixelSize: 17
                                color: device.expanded ? Caelestia.primary : Caelestia.muted
                            }
                        }
                    }
                    RowLayout {
                        id: actions
                        visible: device.expanded
                        width: device.width
                        onVisibleChanged: if (visible) Qt.callLater(reveal)
                        function reveal() {
                            if (visible) root.revealRequested(actions)
                        }

                        ActionTile {
                            Layout.fillWidth: true
                            Layout.bottomMargin: 8
                            Layout.leftMargin: 8
                            visible: device.known && device.canConnect
                            text: device.connected ? "Disconnect" : "Connect"
                            selected: true
                            enabled: !bluetooth.pending && !bluetooth.busy
                            onClicked: {
                                if (device.connected) bluetooth.disconnectDevice(device.address)
                                else bluetooth.connectDevice(device.address)
                            }
                        }
                        ActionTile {
                            Layout.fillWidth: true
                            Layout.bottomMargin: 8
                            Layout.rightMargin: 8
                            text: actions.width < 320 ? "Manage" : "Manage in Windows"
                            glyph: "\ue8a7"
                            onClicked: root.openBluetoothSettings()
                        }
                    }
                }
            }
            Divider { width: deviceRows.width }
            T.Button {
                id: pair
                width: deviceRows.width
                height: 46
                leftPadding: 18
                hoverEnabled: true
                focusPolicy: Qt.StrongFocus
                text: "Pair new device"
                onClicked: root.openBluetoothSettings()
                onActiveFocusChanged: if (activeFocus) root.revealRequested(pair)
                background: Rectangle {
                    radius: 16
                    color: pair.hovered ? Caelestia.high : "transparent"
                    border.color: Caelestia.primary
                    border.width: pair.visualFocus ? 2 : 0
                }
                contentItem: RowLayout {
                    spacing: 14
                    Text {
                        text: "\ue710"
                        font.family: "Segoe Fluent Icons"
                        font.pixelSize: 14
                        color: Caelestia.muted
                    }
                    Text {
                        Layout.fillWidth: true
                        text: pair.text
                        font.family: "Segoe UI"
                        font.pixelSize: 14
                        color: Caelestia.text
                    }
                }
            }
        }
    }

    Rectangle {
        width: root.width
        height: visibilityRows.implicitHeight
        color: Caelestia.card
        radius: 18

        // Windows manages these states outside YASB's BluetoothMonitor.
        Column {
            id: visibilityRows
            width: parent.width
            SettingRow {
                width: parent.width
                grouped: true
                text: "Discoverable"
                description: "Allow nearby devices to find this one"
                enabled: false
            }
            Divider { width: visibilityRows.width }
            SettingRow {
                width: parent.width
                grouped: true
                text: "Pairable"
                description: "Allow nearby devices to pair with this one"
                enabled: false
            }
        }
    }
    Text {
        width: root.width
        visible: text !== ""
        text: root.launchError || bluetooth.error
        textFormat: Text.PlainText
        wrapMode: Text.WordWrap
        font.family: "Segoe UI"
        color: Caelestia.error
    }

    component Divider: Rectangle {
        height: 2
        color: Caelestia.lowest
    }
}
