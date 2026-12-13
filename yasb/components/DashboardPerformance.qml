import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb

PanelPage {
    id: root
    readonly property real cpuUsage: cpu.data?.percent?.total ?? 0
    readonly property real ramUsage: memory.data?.virtual?.percent ?? 0
    readonly property real usedGiB: (memory.data?.virtual?.used ?? 0) / 1073741824
    readonly property real totalGiB: (memory.data?.virtual?.total ?? 0) / 1073741824
    property var history: Array(48).fill(0)
    CpuMonitor {
        id: cpu
        updateInterval: root.active ? 2000 : 10000
        onDataChanged: {
            if (root.active) {
                root.history = root.history.slice(1).concat(root.cpuUsage)
                chart.requestPaint()
            }
        }
    }
    MemoryMonitor { id: memory; updateInterval: root.active ? 3000 : 10000 }
    ColumnLayout {
        anchors.fill: parent
        spacing: 16
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            StatCard { bar: root.bar; caption: "Procesador"; value: root.cpuUsage; Layout.fillWidth: true; Layout.preferredHeight: 120 }
            StatCard { bar: root.bar; caption: "Memoria RAM"; value: root.ramUsage; Layout.fillWidth: true; Layout.preferredHeight: 120 }
            StatCard {
                bar: root.bar
                caption: "En uso / " + root.totalGiB.toFixed(1) + " GiB"
                value: root.usedGiB; unit: " GiB"; maximum: root.totalGiB
                Layout.fillWidth: true; Layout.preferredHeight: 120
            }
        }
        Label { text: "Actividad del procesador · ultimas 48 muestras"; color: root.theme.colors.textSecondary }
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: root.theme.colors.card
            radius: 16
            Canvas {
                id: chart
                anchors.fill: parent
                anchors.margins: 16
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.theme.colors.divider
                    ctx.lineWidth = 1
                    for (let i = 1; i < 4; i++) {
                        ctx.beginPath(); ctx.moveTo(0, height * i / 4); ctx.lineTo(width, height * i / 4); ctx.stroke()
                    }
                    ctx.strokeStyle = root.theme.colors.accent
                    ctx.lineWidth = 2
                    ctx.beginPath()
                    root.history.forEach((value, i) => {
                        const x = width * i / 47, y = height * (1 - Math.min(100, value) / 100)
                        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                    })
                    ctx.stroke()
                }
            }
        }
    }
}
