import QtQuick
import Yasb.Themes

Theme {
    colors {
        accent: "#256CC0"
        background: "#EFF6FF"
        backgroundSecondary: "#EFF6FF"
        text: "#17365B"
        textSecondary: "#50749C"
        textTertiary: "#7393B6"
        textDisabled: "#A8BED8"
        textOnAccent: "#FFFFFF"
        card: "#DFECFC"
        cardBorder: "#C3DAF5"
        border: "#A9C9EE"
        divider: "#CCDEF4"
        hover: "#CCE2FC"
        pressed: "#B5D3F8"
        selected: "#BBD9FC"
        control: "#DFECFC"
        controlHover: "#CCE2FC"
        controlPressed: "#B5D3F8"
        controlBorder: "#A9C9EE"
        smoke: "#30102746"
        success: "#347FAD"
        warning: "#7578BA"
        critical: "#B65D86"
    }
    bar {
        background: "#174D85"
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
