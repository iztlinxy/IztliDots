import QtQuick
import Yasb
import "../../components" as Local

Local.Metric {
    id: root
    property int updateInterval: 2000
    readonly property real usage: monitor.data.percent.total
    value: usage
    caption: "CPU"
    details: "Procesador: " + usage.toFixed(1) + "%"
    CpuMonitor { id: monitor; updateInterval: root.updateInterval }
}
