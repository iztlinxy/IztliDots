import QtQuick
import Yasb
import "../../components" as Local

Local.StatusLabel {
    id: root

    property int updateInterval: 5000
    property real warnAt: 90
    readonly property real usage: monitor.data.virtual.percent

    text: "RAM " + usage.toFixed(0) + "%"
    textColor: usage >= warnAt ? bar.theme.colors.critical : bar.theme.colors.text

    MemoryMonitor {
        id: monitor
        updateInterval: root.updateInterval
    }
}
