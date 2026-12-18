pragma Singleton

import QtQuick

// SPDX-License-Identifier: GPL-3.0-only
// Adapted by YACS from caelestia-dots/shell, services/Colours.qml (M3Palette), 2026-12-15.
QtObject {
    readonly property color surface: "#191114"
    readonly property color lowest: "#130c0e"
    readonly property color low: "#22191c"
    readonly property color card: "#261d20"
    readonly property color high: "#31282a"
    readonly property color highest: "#3c3235"
    readonly property color text: "#efdfe2"
    readonly property color muted: "#d5c2c6"
    readonly property color outline: "#9e8c91"
    readonly property color divider: "#514347"
    readonly property color rose: "#ffb0ca"
    readonly property string accent: Desktop.overrides.accent || "rose"
    readonly property color primary: accent === "peach" ? tertiary : accent === "sage" ? success : rose
    readonly property color primaryInk: accent === "peach" ? tertiaryInk : accent === "sage" ? "#213528" : "#541d34"
    readonly property color primaryContainer: accent === "peach" ? "#623f21" : accent === "sage" ? "#374b3e" : "#6f334a"
    readonly property color secondary: "#e2bdc7"
    readonly property color secondaryContainer: "#5a3f48"
    readonly property color tertiary: "#f0bc95"
    readonly property color tertiaryInk: "#48290c"
    readonly property color success: "#b5ccba"
    readonly property color error: "#ffb4ab"
    readonly property color scrim: "#000000"
}
