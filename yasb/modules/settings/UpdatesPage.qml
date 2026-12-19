pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Yasb
import "../../components"
import "../../settings"

ColumnLayout {
    id: root
    required property AvailableUpdates monitor
    signal revealRequested(Item item)
    readonly property var sources: monitor.sources.filter(source => source.installed)
    readonly property bool installing: sources.some(source => source.installing)
    readonly property bool checkFailed: sources.some(source => !!source.error)
    readonly property bool busy: monitor.checking || installing
    readonly property string lastChecked: {
        const checked = monitor.checked
        return checked instanceof Date && !isNaN(checked)
            ? Qt.formatDateTime(checked, Qt.locale(Desktop.localeName), Locale.ShortFormat) : ""
    }
    readonly property string summary: {
        if (installing) return "Installing app updates…"
        if (monitor.checking) return "Checking for updates…"
        if (checkFailed) return "Some update sources reported a problem"
        if (monitor.count > 0) return monitor.count === 1 ? "1 update available" : monitor.count + " updates available"
        return lastChecked ? "No updates found" : "Ready to check for updates"
    }
    property string launchError: ""
    spacing: 12

    function openWindowsUpdate() {
        if (Qt.openUrlExternally("ms-settings:windowsupdate")) root.Window.window?.close()
        else launchError = "Could not open Windows Update."
    }

    UpdateCard {
        Layout.fillWidth: true
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Rectangle {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                radius: 15
                color: Caelestia.primaryContainer
                MaterialIcon {
                    anchors.fill: parent
                    text: root.checkFailed && !root.busy ? Symbols.info
                        : root.lastChecked && !root.busy && root.monitor.count === 0 ? Symbols.check : Symbols.system_update_alt
                    font.pixelSize: 22
                    color: root.checkFailed && !root.busy ? Caelestia.error : Caelestia.primary
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                UpdateText {
                    Layout.fillWidth: true
                    text: root.summary
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                }
                UpdateText {
                    Layout.fillWidth: true
                    visible: root.lastChecked !== ""
                    text: "Last checked " + root.lastChecked
                    font.pixelSize: 12
                    color: Caelestia.muted
                }
            }
        }
        Flow {
            id: actions
            Layout.fillWidth: true
            spacing: 8
            UpdateAction {
                width: Math.min(actions.width, implicitWidth)
                implicitWidth: 184
                text: "Check for updates"
                glyph: Symbols.refresh
                selected: true
                enabled: !root.busy
                onClicked: root.monitor.check("")
            }
            UpdateAction {
                width: Math.min(actions.width, implicitWidth)
                implicitWidth: 208
                text: "Open Windows Update"
                glyph: Symbols.open_in_new
                onClicked: root.openWindowsUpdate()
            }
        }
        UpdateText {
            Layout.fillWidth: true
            visible: root.launchError !== ""
            text: root.launchError
            color: Caelestia.error
        }
    }

    UpdateCard {
        Layout.fillWidth: true
        visible: root.monitor.restartRequired
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            MaterialIcon {
                text: Symbols.restart_alt
                font.pixelSize: 20
                color: Caelestia.tertiary
            }
            UpdateText {
                Layout.fillWidth: true
                text: "Restart your PC to finish installing Windows updates."
                color: Caelestia.tertiary
            }
        }
    }

    Repeater {
        model: root.sources
        delegate: UpdateCard {
            id: sourceCard
            required property var modelData
            readonly property bool windows: modelData.id === "windows"
            readonly property var items: root.monitor.updates.filter(update => update.source === modelData.id)
            Layout.fillWidth: true

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                UpdateText {
                    Layout.fillWidth: true
                    text: sourceCard.modelData.name
                    font.weight: Font.DemiBold
                    font.pixelSize: 16
                }
                UpdateText {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: {
                        const source = sourceCard.modelData
                        if (source.installing) return "Updating…"
                        if (source.checking) return "Checking…"
                        if (sourceCard.items.length > 0)
                            return sourceCard.items.length === 1 ? "1 update available" : sourceCard.items.length + " updates available"
                        if (source.error) return ""
                        return root.lastChecked ? "No updates found" : "Waiting for first check"
                    }
                    font.pixelSize: 12
                    color: Caelestia.muted
                }
            }
            UpdateText {
                Layout.fillWidth: true
                visible: !!sourceCard.modelData.error
                text: sourceCard.modelData.error || ""
                color: Caelestia.error
            }
            Repeater {
                model: sourceCard.items
                delegate: ColumnLayout {
                    id: entry
                    required property var modelData
                    readonly property string name: modelData.name || modelData.id
                    readonly property string details: sourceCard.windows
                        ? [modelData.kb, modelData.category, modelData.severity,
                            modelData.downloaded ? "Downloaded" : ""].filter(Boolean).join(" · ")
                        : (modelData.installedVersion || "Unknown version") + " → " + modelData.availableVersion
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Caelestia.divider
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            UpdateText {
                                Layout.fillWidth: true
                                text: entry.name
                            }
                            UpdateText {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: entry.details
                                font.pixelSize: 12
                                color: Caelestia.muted
                            }
                        }
                        UpdateAction {
                            visible: !sourceCard.windows
                            iconOnly: root.width < 300
                            Layout.preferredWidth: iconOnly ? 38 : 112
                            glyph: Symbols.system_update_alt
                            text: iconOnly ? "Update " + entry.name : "Update"
                            Accessible.name: "Update " + entry.name
                            enabled: !root.busy && !!entry.modelData.id
                            onClicked: root.monitor.install(sourceCard.modelData.id, [entry.modelData.id])
                        }
                    }
                }
            }
        }
    }

    component UpdateCard: Rectangle {
        default property alias contents: body.data
        implicitHeight: body.implicitHeight + 28
        radius: 18
        color: Caelestia.card
        ColumnLayout {
            id: body
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14
            spacing: 10
        }
    }
    component UpdateText: Text {
        Layout.minimumWidth: 0
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        font.family: Typography.sans
        font.variableAxes: Typography.sansAxes
        font.pixelSize: 14
        color: Caelestia.text
    }
    component UpdateAction: ActionTile {
        id: button
        implicitHeight: 38
        onActiveFocusChanged: if (activeFocus) root.revealRequested(button)
    }
}
