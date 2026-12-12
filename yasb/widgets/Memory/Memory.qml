import QtQuick
import Yasb
import "../../components" as Local

Local.Metric {
    id: root
    property int updateInterval: 5000
    readonly property real usage: monitor.data.virtual.percent
    value: usage
    caption: "RAM"
    details: "Memoria: " + (monitor.data.virtual.used / 1073741824).toFixed(1)
        + " / " + (monitor.data.virtual.total / 1073741824).toFixed(1) + " GiB"
    MemoryMonitor { id: monitor; updateInterval: root.updateInterval }
}
