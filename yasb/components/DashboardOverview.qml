import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import "../widgets/Home" as HomeWidget
import "../widgets/Notifications" as NotificationsWidget
import "../widgets/Systray" as TrayWidget
import "../widgets/Wallpapers" as WallpapersWidget
import "../widgets/ControlCenter" as ControlWidget

PanelPage {
    id: root
    required property WeatherForecast weather
    signal weatherRequested()
    signal workspacesRequested()
    property date now: new Date()
    CpuMonitor { id: cpu; updateInterval: root.active ? 2000 : 15000 }
    MemoryMonitor { id: memory; updateInterval: root.active ? 3000 : 15000 }
    PowerSession { id: session }
    Process {
        id: disk
        command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-Command",
            "$d = Get-PSDrive -Name $env:SystemDrive.TrimEnd(':'); if ($d -and ($d.Used + $d.Free) -gt 0) { @{ percent = 100 * $d.Used / ($d.Used + $d.Free) } | ConvertTo-Json -Compress }"]
        format: "json"
        interval: 20000
        timeout: 5000
        active: root.active
    }
    Timer { interval: 1000; running: root.active; repeat: true; onTriggered: root.now = new Date() }
    onActiveChanged: if (active) now = new Date()
    function uptime(seconds) {
        const days = Math.floor(seconds / 86400), hours = Math.floor(seconds % 86400 / 3600)
        const minutes = Math.floor(seconds % 3600 / 60)
        return (days ? days + " d " : "") + hours + " h " + minutes + " min"
    }
    RowLayout {
        anchors.fill: parent
        spacing: 12
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(140, root.height * 0.29)
                Layout.minimumHeight: 118
                spacing: 12
                Rectangle {
                    Layout.preferredWidth: root.width * 0.29
                    Layout.fillHeight: true
                    color: root.theme.colors.card
                    radius: 22
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 14
                        DashboardWeatherIcon {
                            Layout.preferredWidth: 56; Layout.preferredHeight: 56
                            condition: root.weather.condition
                            color: root.theme.colors.accent
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Label {
                                Layout.fillWidth: true
                                text: root.weather.ready ? root.weather.values.temp : "— °C"
                                font.pixelSize: 30
                                font.weight: Font.DemiBold
                                color: root.theme.colors.text
                            }
                            Label {
                                Layout.fillWidth: true
                                text: !root.weather.hasLocation ? "Elegir ciudad" : root.weather.loading ? "Actualizando…"
                                    : root.weather.ready ? root.weather.values.condition_text : "Sin conexión"
                                font.pixelSize: 12
                                color: root.theme.colors.textSecondary
                                elide: Text.ElideRight
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.weatherRequested()
                    }
                    Accessible.role: Accessible.Button
                    Accessible.name: "Abrir clima"
                    Accessible.onPressAction: root.weatherRequested()
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: root.theme.colors.card
                    radius: 22
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 6
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            Text {
                                text: "\ue782"
                                font.family: root.bar.theme.bar.iconFont.family
                                font.pixelSize: 29
                                color: root.theme.colors.accent
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Label {
                                    Layout.fillWidth: true
                                    text: Environment.value("COMPUTERNAME") || "Mi equipo"
                                    font.pixelSize: 15
                                    font.weight: Font.DemiBold
                                    color: root.theme.colors.text
                                    elide: Text.ElideRight
                                }
                                Label { text: "Windows"; font.pixelSize: 11; color: root.theme.colors.textSecondary }
                            }
                        }
                        Label {
                            Layout.fillWidth: true
                            text: "Encendido · " + root.uptime(session.uptime)
                            font.pixelSize: 11
                            color: root.theme.colors.textSecondary
                            elide: Text.ElideRight
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            HomeWidget.Home { bar: root.bar; Layout.preferredWidth: 28; Layout.preferredHeight: 28 }
                            NotificationsWidget.Notifications { bar: root.bar; Layout.preferredWidth: 28; Layout.preferredHeight: 28 }
                            WallpapersWidget.Wallpapers { bar: root.bar; Layout.preferredWidth: 28; Layout.preferredHeight: 28 }
                            ControlWidget.ControlCenter { bar: root.bar; Layout.preferredWidth: 28; Layout.preferredHeight: 28 }
                            FlatButton { bar: root.bar; glyph: "\ue8a9"; tooltip: "Escritorios"; onClicked: root.workspacesRequested() }
                            Item { Layout.fillWidth: true }
                            TrayWidget.Systray {
                                bar: root.bar
                                Layout.preferredWidth: Math.min(implicitWidth, 72)
                                Layout.preferredHeight: 28
                                clip: true
                            }
                        }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12
                Rectangle {
                    Layout.preferredWidth: 78
                    Layout.fillHeight: true
                    color: root.theme.colors.card
                    radius: 22
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatTime(root.now, "HH")
                            font.pixelSize: 34
                            font.weight: Font.Bold
                            color: root.theme.colors.text
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "•••"
                            font.pixelSize: 17
                            color: root.theme.colors.accent
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatTime(root.now, "mm")
                            font.pixelSize: 34
                            font.weight: Font.Bold
                            color: root.theme.colors.text
                        }
                    }
                }
                DashboardCalendar { bar: root.bar; today: root.now; Layout.fillWidth: true; Layout.fillHeight: true }
                Rectangle {
                    Layout.preferredWidth: 90
                    Layout.fillHeight: true
                    color: root.theme.colors.card
                    radius: 22
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 7
                        spacing: 3
                        DashboardGauge {
                            bar: root.bar; caption: "CPU"; glyph: "\ue950"
                            value: cpu.data?.percent?.total ?? 0
                            available: cpu.data?.percent?.total !== undefined
                            Layout.fillWidth: true; Layout.fillHeight: true
                        }
                        DashboardGauge {
                            bar: root.bar; caption: "RAM"; glyph: "\ue964"
                            value: memory.data?.virtual?.percent ?? 0
                            available: memory.data?.virtual?.percent !== undefined
                            Layout.fillWidth: true; Layout.fillHeight: true
                        }
                        DashboardGauge {
                            bar: root.bar; caption: "Disco"; glyph: "\ue7f1"
                            value: disk.data?.percent ?? 0
                            available: disk.data?.percent !== undefined
                            Layout.fillWidth: true; Layout.fillHeight: true
                        }
                    }
                }
            }
        }
        DashboardPlayerCard {
            bar: root.bar
            active: root.active
            Layout.preferredWidth: Math.max(200, root.width * 0.255)
            Layout.fillHeight: true
        }
    }
}
