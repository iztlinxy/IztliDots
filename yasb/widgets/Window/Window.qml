import Yasb
import "../../components" as Local

Local.StatusLabel {
    id: root
    property bool monitorExclusive: true
    property string emptyText: "Escritorio"
    maximumWidth: Math.min(320, bar.width * 0.25)
    horizontalPadding: 0
    textColor: bar.theme.colors.textSecondary
    text: tracker.text

    ActiveWindowTracker {
        id: tracker
        screenName: root.bar.screenName
        monitorExclusive: root.monitorExclusive
        noWindowLabel: root.emptyText
        label: "{win[title]}"
    }
}
