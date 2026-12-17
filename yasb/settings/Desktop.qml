pragma Singleton

import QtQml
import Yasb

QtObject {
    // Shared by all bars. Only explicit overrides are stored outside the repository.
    readonly property string file: "%LOCALAPPDATA%/YASB/data/IztliDots/preferences.json"
    readonly property var options: [
        { key: "wallpaperPreview", group: "wallpaper", label: "Mostrar fondo de pantalla", description: "En la vista previa de Ajustes", initial: true },
        { key: "settingsTransparency", group: "wallpaper", label: "Transparencia", description: "Base 0.85, capas 0.4", initial: true },
        { key: "clock24", group: "appearance", label: "Reloj de 24 horas", initial: false },
        { key: "dashboardHover", group: "panels", label: "Abrir panel superior al pasar", initial: true },
        { key: "notifications", group: "bar", label: "Notificaciones", initial: true },
        { key: "keyboard", group: "bar", label: "Teclado y Bloq Mayús", initial: true },
        { key: "volume", group: "bar", label: "Volumen en la barra", initial: true },
        { key: "microphone", group: "bar", label: "Micrófono en la barra", initial: false },
        { key: "network", group: "bar", label: "Red", initial: true },
        { key: "bluetooth", group: "bar", label: "Bluetooth", initial: true },
        { key: "battery", group: "bar", label: "Batería", initial: true },
        { key: "powerPlans", group: "bar", label: "Planes de energía", initial: true },
        { key: "visualizer", group: "panels", label: "Visualizador de música", initial: true },
        { key: "desktopClock", group: "desktop", label: "Reloj sobre el fondo", initial: false },
        { key: "desktopVisualizer", group: "desktop", label: "Visualizador sobre el fondo", initial: false },
        { key: "osd", group: "panels", label: "Indicadores de nivel", initial: true },
        { key: "micOsd", group: "panels", label: "Indicador de micrófono", initial: false }
    ]
    readonly property int frameLine: 8
    readonly property int hoverDelay: 180
    readonly property int closeDelay: 450
    readonly property int osdDuration: 2000
    readonly property int volumeStep: 5
    readonly property string launcherKey: "alt+space"
    readonly property string controlsKey: "alt+c"
    readonly property string dashboardKey: "alt+b"
    readonly property string settingsKey: "alt+s"
    property var overrides: ({})
    property string warning: ""
    signal openControls(string screenName)
    signal openSettings(string screenName)
    signal toggleSettings(string screenName)
    signal openDashboard(string screenName, int page)

    function enabled(key: string): bool {
        const value = overrides[key]
        if (typeof value === "boolean") return value
        return options.find(entry => entry.key === key)?.initial ?? false
    }

    function save(values: var) {
        overrides = values
        warning = FileStore.write(file, JSON.stringify(values, null, 2))
            ? "" : "No se pudieron guardar las preferencias."
    }

    function toggle(key: string) {
        const next = Object.assign({}, overrides)
        next[key] = !enabled(key)
        save(next)
    }

    Component.onCompleted: {
        try {
            const data = JSON.parse(FileStore.read(file) || "{}")
            if (!data || Array.isArray(data) || typeof data !== "object") throw new Error()
            overrides = data
        } catch (error) {
            warning = "Preferencias inválidas. Se usan los valores iniciales."
        }
    }
}
