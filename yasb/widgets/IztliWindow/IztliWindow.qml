import QtQuick
import Yasb
import "../../components" as Local

Local.StatusLabel {
    id: root

    // Options for this widget.
    property bool monitorExclusive: false
    property string emptyText: "Escritorio"

    maximumWidth: Math.min(320, bar.width * 0.28)
    text: tracker.text

    ActiveWindowTracker {
        id: tracker
        screenName: root.bar.screenName
        monitorExclusive: root.monitorExclusive
        noWindowLabel: root.emptyText
        label: "{win[title]}"
    }
}
