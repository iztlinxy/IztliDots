pragma Singleton

import QtQml
import Yasb

QtObject {
    // Shared by all bars. Only explicit overrides are stored outside the repository.
    readonly property string file: "%LOCALAPPDATA%/YASB/data/IztliDots/preferences.json"
    readonly property var options: [
        { key: "clock24", label: "Reloj de 24 horas", initial: false },
        { key: "dashboardHover", label: "Abrir panel superior al pasar", initial: true },
        { key: "controlsHover", label: "Abrir controles al pasar", initial: true },
        { key: "notifications", label: "Notificaciones", initial: true },
        { key: "keyboard", label: "Teclado y Bloq Mayús", initial: true },
        { key: "volume", label: "Volumen en la barra", initial: true },
        { key: "microphone", label: "Micrófono en la barra", initial: false },
        { key: "network", label: "Red", initial: true },
        { key: "bluetooth", label: "Bluetooth", initial: true },
        { key: "battery", label: "Batería", initial: true },
        { key: "powerPlans", label: "Planes de energía", initial: true },
        { key: "visualizer", label: "Visualizador de música", initial: true },
        { key: "desktopClock", label: "Reloj sobre el fondo", initial: false },
        { key: "desktopVisualizer", label: "Visualizador sobre el fondo", initial: false },
        { key: "osd", label: "Indicadores de nivel", initial: true },
        { key: "micOsd", label: "Indicador de micrófono", initial: false }
    ]
    readonly property int hoverDelay: 180
    readonly property int closeDelay: 450
    readonly property int osdDuration: 2000
    readonly property int volumeStep: 5
    readonly property int brightnessStep: 5
    readonly property string launcherKey: "alt+space"
    readonly property string controlsKey: "alt+c"
    readonly property string dashboardKey: "alt+b"
    property var overrides: ({})
    property string warning: ""
    signal openControls(string screenName, bool preferences)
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
