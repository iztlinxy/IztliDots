import QtQuick
import Yasb.Themes

Theme {
    colors {
        accent: "#E0E0E0"
        background: "#202020"
        backgroundSecondary: "#282828"
        text: "#E0E0E0"
        textSecondary: "#B0B0B0"
        textTertiary: "#909090"
        textDisabled: "#606060"
        textOnAccent: "#202020"
        card: "#282828"
        cardBorder: "#383838"
        border: "#383838"
        divider: "#383838"
        hover: "#303030"
        pressed: "#404040"
        selected: "#383838"
        success: "#AEDAC3"
        warning: "#F4D6A0"
        critical: "#FFB4AB"
    }

    bar {
        background: colors.background
        border: colors.cardBorder
        font.family: "Segoe UI"
        font.pixelSize: 12
    }

    popup {
        background: colors.backgroundSecondary
        border: colors.border
        radius: 4
        gap: 4
        openDuration: 0
        closeDuration: 0
    }

    menu {
        background: colors.backgroundSecondary
        border: colors.border
        radius: 4
    }
}
