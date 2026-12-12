import QtQuick
import Yasb
import "../../components" as Local

Local.StatusLabel {
    id: root

    property string timeZone: "local"
    property string locale: "es_MX"
    property string format: "ddd d MMM  HH:mm"
    property string alternateFormat: "dddd d MMMM yyyy  HH:mm:ss"
    property bool expanded: false

    function refresh() {
        text = zones.format(timeZone, expanded ? alternateFormat : format, locale)
    }

    onTimeZoneChanged: refresh()
    onLocaleChanged: refresh()
    onFormatChanged: refresh()
    onAlternateFormatChanged: refresh()
    onExpandedChanged: refresh()
    Component.onCompleted: refresh()

    TimeZones { id: zones }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expanded = !root.expanded
    }
}
