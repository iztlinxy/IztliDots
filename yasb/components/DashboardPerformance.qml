pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Yasb

Item {
    id: root
    required property bool expanded
    signal requested()
    width: expanded ? 768 : 105
    height: expanded ? 410 : 278

    CpuMonitor { id: cpu; updateInterval: 2000 }
    MemoryMonitor { id: memory; updateInterval: 3000 }
    Process {
        id: probe
        command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-Command", `
$cpu = [Microsoft.Win32.Registry]::GetValue('HKEY_LOCAL_MACHINE\\HARDWARE\\DESCRIPTION\\System\\CentralProcessor\\0', 'ProcessorNameString', '')
$drives = foreach ($d in [IO.DriveInfo]::GetDrives()) {
    if ($d.DriveType -in 'Fixed','Removable' -and $d.IsReady -and $d.TotalSize -gt 0) {
        @{ name = $d.Name.TrimEnd('\\'); total = $d.TotalSize; used = $d.TotalSize - $d.TotalFreeSpace }
    }
}
$temp = $null
foreach ($provider in 'LibreHardwareMonitor','OpenHardwareMonitor') {
    if (Get-Process -Name $provider -ErrorAction SilentlyContinue) {
        $sensor = Get-CimInstance -Namespace "root\\$provider" -ClassName Sensor -Filter "SensorType='Temperature'" -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^CPU (Package|Core|CCD|Tctl)' -and $_.Value -gt 0 } |
            Sort-Object Value -Descending | Select-Object -First 1
        if ($sensor) { $temp = $sensor.Value; break }
    }
}
@{ cpu = $cpu.Trim(); system = $env:SystemDrive; drives = @($drives); temperature = $temp } | ConvertTo-Json -Depth 3 -Compress
`]
        format: "json"
        active: root.visible
        interval: root.expanded ? 10000 : 30000
        timeout: 5000
    }
    readonly property var drives: probe.data?.drives ?? []
    readonly property var systemDisk: drives.find(d => d.name === probe.data?.system) ?? drives[0]
    readonly property real cpuUsage: cpu.data.percent?.total ?? -1
    readonly property real ramUsage: memory.data.virtual?.percent ?? -1

    Loader {
        anchors.fill: parent
        active: root.expanded
        sourceComponent: PerformanceDetails {
            hardware: probe.data ?? ({})
            cpuUsage: root.cpuUsage
            frequency: cpu.data.freq ?? ({})
            ram: memory.data.virtual ?? ({})
        }
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.expanded
        color: "#0affffff"
        radius: 16
    }
    Repeater {
        model: root.expanded ? [] : ["CPU", "RAM", "Disco"]
        delegate: Item {
            id: stat
            required property int index
            required property string modelData
            readonly property real percent: index === 0 ? root.cpuUsage : index === 1 ? root.ramUsage
                : root.systemDisk ? 100 * root.systemDisk.used / root.systemDisk.total : -1
            readonly property string label: modelData + "  " + (percent < 0 ? "—" : Math.round(percent) + " %")
            y: 10 + index * 86
            width: 105; height: 86
            Accessible.role: Accessible.Button
            Accessible.name: label
            Accessible.onPressAction: root.requested()
            ToolTip.text: label
            ToolTip.delay: 250
            ToolTip.visible: hover.hovered
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: root.requested() }
            PerformanceRing {
                anchors.centerIn: parent
                width: 78
                percent: stat.percent
                Text {
                    visible: stat.index !== 2
                    anchors.centerIn: parent
                    text: stat.index === 0 ? "\ue950" : "\ue964"
                    color: stat.percent < 0 ? "#888" : "#f5f5f5"
                    font.family: "Segoe Fluent Icons"
                    font.pixelSize: 22
                }
                Rectangle {
                    id: drive
                    visible: stat.index === 2
                    anchors.centerIn: parent
                    width: 17; height: 24; radius: 3
                    color: "transparent"
                    border.width: 2
                    border.color: stat.percent < 0 ? "#888" : "#f5f5f5"
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 5; width: 9; height: 9; radius: 5
                        color: "transparent"
                        border.width: 2; border.color: drive.border.color
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 17; width: 8; height: 2; radius: 1
                        color: drive.border.color
                    }
                }
            }
        }
    }
}
