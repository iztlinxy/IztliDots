import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb

PanelPage {
    id: root
    required property WeatherForecast weather
    Timer {
        id: searchDelay
        interval: 350
        onTriggered: if (field.text.trim().length >= 2) root.weather.search(field.text.trim())
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 14
        RowLayout {
            Layout.fillWidth: true
            TextField {
                id: field
                Layout.fillWidth: true
                placeholderText: "Buscar ciudad…"
                Accessible.name: "Ciudad para el pronóstico"
                selectByMouse: true
                onTextEdited: searchDelay.restart()
                onAccepted: if (text.trim().length >= 2) root.weather.search(text.trim())
            }
            FlatButton {
                bar: root.bar; glyph: "\ue72c"; tooltip: "Actualizar clima"
                enabled: root.weather.hasLocation && !root.weather.loading
                onClicked: root.weather.refresh()
            }
        }
        Label {
            Layout.fillWidth: true
            visible: text !== ""
            text: field.text.trim().length >= 2 ? root.weather.searchError || (root.weather.searching ? "Buscando ciudades…" : "")
                : root.weather.error
            wrapMode: Text.Wrap
            color: root.theme.colors.textSecondary
        }
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: field.text.trim().length >= 2
            clip: true
            spacing: 4
            model: root.weather.searchResults
            ScrollBar.vertical: ScrollBar {}
            delegate: ItemDelegate {
                required property var modelData
                width: ListView.view.width
                text: [modelData.name, modelData.region].filter(Boolean).join(", ")
                onClicked: { root.weather.setLocation(modelData); field.text = "" }
            }
            Label {
                anchors.centerIn: parent
                visible: !root.weather.searching && !root.weather.searchResults.length && !root.weather.searchError
                text: "No se encontraron ciudades"
                color: root.theme.colors.textSecondary
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: field.text.trim().length < 2
            spacing: 14
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: root.theme.colors.card
                radius: 22
                RowLayout {
                    anchors.centerIn: parent
                    width: parent.width - 64
                    spacing: 24
                    DashboardWeatherIcon {
                        Layout.preferredWidth: 96; Layout.preferredHeight: 96
                        condition: root.weather.condition
                        color: root.theme.colors.accent
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Label {
                            Layout.fillWidth: true
                            text: root.weather.hasLocation ? root.weather.location.name || "Clima" : "Elige tu ciudad"
                            font.pixelSize: 20
                            color: root.theme.colors.text
                        }
                        Label {
                            text: root.weather.ready ? root.weather.values.temp : "— °C"
                            font.pixelSize: 46
                            font.weight: Font.DemiBold
                            color: root.theme.colors.accent
                        }
                        Label {
                            Layout.fillWidth: true
                            text: !root.weather.hasLocation ? "Busca una ciudad arriba para ver el pronóstico."
                                : root.weather.loading ? "Actualizando pronóstico…"
                                : root.weather.ready ? root.weather.values.condition_text : "Pronóstico no disponible"
                            color: root.theme.colors.textSecondary
                            wrapMode: Text.Wrap
                        }
                        Label {
                            Layout.fillWidth: true
                            visible: root.weather.ready
                            text: "Sensación " + (root.weather.values.feelslike || "—")
                                + "  ·  Humedad " + (root.weather.values.humidity || "—")
                                + "  ·  Viento " + (root.weather.values.wind || "—")
                            color: root.theme.colors.textSecondary
                            wrapMode: Text.Wrap
                        }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 128
                visible: root.weather.ready
                spacing: 8
                Repeater {
                    model: root.weather.days.slice(0, 7)
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: root.theme.colors.card
                        radius: 18
                        Column {
                            anchors.centerIn: parent
                            spacing: 8
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: index === 0 ? "Hoy" : Qt.locale("es_MX").dayName(modelData.weekday, Locale.ShortFormat)
                                font.pixelSize: 12
                                color: root.theme.colors.text
                            }
                            DashboardWeatherIcon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 32; height: 32
                                condition: modelData.condition
                                color: root.theme.colors.accent
                            }
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Math.round(modelData.low) + "° / " + Math.round(modelData.high) + "°"
                                font.pixelSize: 11
                                color: root.theme.colors.textSecondary
                            }
                        }
                    }
                }
            }
            Label {
                Layout.alignment: Qt.AlignRight
                visible: root.weather.ready
                text: "Pronóstico de Open-Meteo"
                font.pixelSize: 10
                color: root.theme.colors.textTertiary
            }
        }
    }
}
