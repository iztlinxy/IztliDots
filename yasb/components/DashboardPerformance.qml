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
        id: disk
        command: ["powershell.exe", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-Command",
            "$d = [IO.DriveInfo]::new($env:SystemDrive); [int](100 * (1 - $d.TotalFreeSpace / $d.TotalSize))"]
        active: root.visible
        interval: 30000
        timeout: 5000
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.expanded
        color: "#0affffff"
        radius: 16
    }
    Repeater {
        model: ["CPU", "RAM", "Disco"]
        delegate: Item {
            id: stat
            required property int index
            required property string modelData
            readonly property var reading: index === 0 ? cpu.data.percent?.total
                : index === 1 ? memory.data.virtual?.percent
                : String(disk.output ?? "").trim() !== "" ? Number(disk.output) : undefined
            readonly property real percent: Number.isFinite(reading) ? Math.min(100, Math.max(0, reading)) : -1
            readonly property string label: modelData + "  " + (percent < 0 ? "—" : Math.round(percent) + " %")
            x: root.expanded ? index * 260 : 0
            y: root.expanded ? 0 : 10 + index * 86
            width: root.expanded ? 248 : 105
            height: root.expanded ? 410 : 86
            Accessible.role: Accessible.Button
            Accessible.name: label
            Accessible.onPressAction: root.requested()
            ToolTip.text: label
            ToolTip.delay: 250
            ToolTip.visible: hover.hovered && !root.expanded
            HoverHandler {
                id: hover
                enabled: !root.expanded
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler { enabled: !root.expanded; onTapped: root.requested() }
            Rectangle {
                anchors.fill: parent
                visible: root.expanded
                radius: 30
                color: "#0affffff"
            }
            Canvas {
                id: ring
                anchors.centerIn: parent
                anchors.verticalCenterOffset: root.expanded ? -26 : 0
                width: root.expanded ? 184 : 78
                height: width
                readonly property real value: stat.percent
                onValueChanged: requestPaint()
                onWidthChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d"), c = width / 2, r = c * 0.90
                    ctx.reset()
                    ctx.lineWidth = c * 0.14
                    ctx.lineCap = "round"
                    ctx.strokeStyle = "#454545"
                    ctx.beginPath()
                    ctx.arc(c, c, r, 0, 2 * Math.PI)
                    ctx.stroke()
                    if (value < 0) return
                    const start = -Math.PI / 2
                    ctx.beginPath()
                    ctx.strokeStyle = "#fafafa"
                    ctx.arc(c, c, r, start, start + Math.PI * 2 * value / 100)
                    ctx.stroke()
                    ctx.fillStyle = "#eee"
                    ctx.beginPath()
                    ctx.arc(c - r * 0.36, c - r * 0.93, c * 0.048, 0, 2 * Math.PI)
                    ctx.fill()
                }
                Text {
                    visible: stat.index !== 2
                    anchors.centerIn: parent
                    text: stat.index === 0 ? "\ue950" : "\ue964"
                    color: stat.percent < 0 ? "#888" : "#f5f5f5"
                    font.family: "Segoe Fluent Icons"
                    font.pixelSize: root.expanded ? 46 : 22
                }
                Rectangle {
                    id: drive
                    visible: stat.index === 2
                    anchors.centerIn: parent
                    width: 17; height: 24; radius: 3
                    scale: root.expanded ? 2 : 1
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
            Text {
                visible: root.expanded
                anchors.horizontalCenter: parent.horizontalCenter
                y: 296
                text: stat.label
                font.pixelSize: 22
                font.weight: Font.DemiBold
                color: "white"
            }
        }
    }
}
