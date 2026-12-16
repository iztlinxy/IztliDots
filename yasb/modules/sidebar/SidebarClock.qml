import QtQuick
import "../../settings"
import Yasb.Bar
import Yasb.Widgets as Builtin

Column {
    id: root
    required property BarBase bar
    readonly property bool compact: bar.height < 900
    spacing: 6
    Text {
        width: parent.width
        height: 18
        text: "\ue787"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: root.bar.theme.bar.iconFont.family
        font.pixelSize: 15
        color: root.bar.theme.colors.text
    }
    Builtin.Clock {
        enabled: false
        bar: root.bar
        width: parent.width
        padding: 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.NoWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: root.compact ? 18 : 20
        settings.locale: "es_MX"
        textFormat: Text.RichText
        settings.format: Desktop.enabled("clock24") ? "HH'<br/>'mm" : "hh'<br/>'mm'<br/><span style=\"font-size:10px\">'AP'</span>'"
        settings.alternateFormat: "dd'<br/>'MMM"
        color: root.bar.theme.colors.text
        settings.font.pixelSize: root.compact ? 13 : 14
    }
}
