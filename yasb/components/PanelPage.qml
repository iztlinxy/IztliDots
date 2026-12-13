import QtQuick
import Yasb.Bar

Item {
    required property BarBase bar
    readonly property var theme: bar.theme
    property bool active: false
}
