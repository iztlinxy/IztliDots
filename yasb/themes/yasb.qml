import QtQuick
import "../settings"
import Yasb.Themes

Theme {
    colors {
        accent: Caelestia.primary
        background: Caelestia.surface
        backgroundSecondary: Caelestia.low
        text: Caelestia.text
        textSecondary: Caelestia.muted
        textTertiary: Caelestia.outline
        textDisabled: Qt.alpha(Caelestia.muted, 0.45)
        textOnAccent: Caelestia.primaryInk
        card: Caelestia.card
        cardBorder: Caelestia.divider
        border: Caelestia.divider
        divider: Caelestia.divider
        hover: Caelestia.highest
        pressed: Caelestia.secondaryContainer
        selected: Caelestia.primaryContainer
        control: Caelestia.high
        controlHover: Caelestia.highest
        controlPressed: Caelestia.secondaryContainer
        controlBorder: Caelestia.divider
        smoke: Qt.alpha(Caelestia.scrim, 0.45)
        success: Caelestia.success
        warning: Caelestia.tertiary
        critical: Caelestia.error
    }
    bar {
        background: colors.background
        border: colors.border
        font.family: Typography.sans
        font.variableAxes: Typography.sansAxes
        iconFont.family: Typography.icon
        iconFont.variableAxes: Typography.iconAxes
        font.pixelSize: 13
    }
    popup {
        font.family: Typography.sans
        font.variableAxes: Typography.sansAxes
        iconFont.family: Typography.icon
        iconFont.variableAxes: Typography.iconAxes
        background: colors.backgroundSecondary
        border: colors.border
        radius: 22
        gap: 6
        openDuration: 120
        closeDuration: 100
    }
    menu {
        font.family: Typography.sans
        font.variableAxes: Typography.sansAxes
        background: colors.backgroundSecondary
        border: colors.border
        radius: 12
        openDuration: 100
    }
}
