import QtQuick
import Yasb.Widgets as Builtin

Builtin.Clock {
    settings.locale: "es_MX"
    horizontalAlignment: Text.AlignHCenter
    settings.format: "HH\nmm"
    settings.alternateFormat: "dd\nMMM"
}
