import QtQuick
import Yasb.Themes

Theme {
    colors {
        accent: "#4CC2FF"
        background: dark ? "#1C1C1C" : "#F3F3F3"
    }

    bar {
        background: Qt.alpha(colors.background, 0.85)
        font.family: "Segoe UI Variable Text"
        font.pixelSize: 14
    }
}
