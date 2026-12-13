import QtQuick
import Yasb.Themes

Theme {
    colors {
        accent: "#956252"
        background: "#FFF9F6"
        backgroundSecondary: "#FFF9F6"
        text: "#4B423D"
        textSecondary: "#82746C"
        textTertiary: "#9B8D85"
        textDisabled: "#C4B8B0"
        textOnAccent: "#FFFFFF"
        card: "#F4EAE4"
        cardBorder: "#E8DBD3"
        border: "#DCCEC5"
        divider: "#E6D9D0"
        hover: "#EDDDD4"
        pressed: "#E0C9BC"
        selected: "#EBD7CA"
        control: "#F4EAE4"
        controlHover: "#EDDDD4"
        controlPressed: "#E0C9BC"
        controlBorder: "#DCCEC5"
        smoke: "#24000000"
        success: "#65785B"
        warning: "#A17838"
        critical: "#AF554D"
    }
    bar {
        background: "#000000"
        border: colors.border
        font.family: "Segoe UI"
        font.pixelSize: 13
    }
    popup {
        background: colors.backgroundSecondary
        border: colors.border
        radius: 22
        gap: 6
        openDuration: 120
        closeDuration: 100
    }
    menu {
        background: colors.backgroundSecondary
        border: colors.border
        radius: 12
        openDuration: 100
    }
}
