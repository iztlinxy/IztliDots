import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb.Bar

Rectangle {
    id: root
    required property BarBase bar
    property date today: new Date()
    property int month: today.getMonth()
    property int year: today.getFullYear()
    readonly property var locale: Qt.locale("es_MX")
    color: bar.theme.colors.card
    radius: 22
    function shiftMonth(step) {
        const date = new Date(year, month + step, 1)
        month = date.getMonth()
        year = date.getFullYear()
    }
    function isToday(date) { return date.toDateString() === today.toDateString() }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8
        RowLayout {
            Layout.fillWidth: true
            FlatButton { bar: root.bar; glyph: "\ue76b"; tooltip: "Mes anterior"; onClicked: root.shiftMonth(-1) }
            Button {
                id: heading
                Layout.fillWidth: true
                text: root.locale.standaloneMonthName(root.month) + " " + root.year
                Accessible.name: text + ". Volver al mes actual"
                onClicked: { root.month = root.today.getMonth(); root.year = root.today.getFullYear() }
                background: Item {}
                contentItem: Text {
                    text: heading.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: root.bar.theme.colors.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            FlatButton { bar: root.bar; glyph: "\ue76c"; tooltip: "Mes siguiente"; onClicked: root.shiftMonth(1) }
        }
        DayOfWeekRow {
            Layout.fillWidth: true
            locale: root.locale
            delegate: Text {
                required property string shortName
                text: shortName
                color: root.bar.theme.colors.textSecondary
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
            }
        }
        MonthGrid {
            Layout.fillWidth: true
            Layout.fillHeight: true
            month: root.month
            year: root.year
            locale: root.locale
            delegate: Text {
                id: day
                required property var model
                readonly property bool current: root.isToday(model.date)
                text: model.day
                color: current ? root.bar.theme.colors.textOnAccent : root.bar.theme.colors.text
                opacity: model.month === root.month ? 1 : 0.3
                font.pixelSize: 12
                font.weight: current ? Font.Bold : Font.Normal
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(28, parent.width, parent.height)
                    height: width
                    radius: width / 2
                    color: root.bar.theme.colors.accent
                    visible: day.current
                    z: -1
                }
            }
        }
    }
}
