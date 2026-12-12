import QtQuick
import Yasb
import "../../components" as Local

Local.StatusLabel {
    id: root

    property int updateInterval: 2000
    property real warnAt: 90
    readonly property real usage: monitor.data.percent.total

    text: "CPU " + usage.toFixed(0) + "%"
    textColor: usage >= warnAt ? bar.theme.colors.critical : bar.theme.colors.text

    CpuMonitor {
        id: monitor
        updateInterval: root.updateInterval
    }
}
