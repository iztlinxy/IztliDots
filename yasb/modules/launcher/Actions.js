// Only these actions can be dispatched. Search text is never passed to a shell.
const actions = [
    { id: "wallpapers", title: "Fondos", description: "Elegir un fondo de pantalla", symbol: "wallpaper" },
    { id: "random", title: "Fondo aleatorio", description: "Usar una imagen de la biblioteca", symbol: "shuffle" },
    { id: "settings", title: "Personalizar", description: "Acento, widgets, reloj e indicadores", symbol: "tune" },
    { id: "controls", title: "Controles", description: "Audio, brillo y conectividad", symbol: "tune" },
    { id: "dashboard", title: "Dashboard", description: "Resumen del escritorio", symbol: "dashboard", page: 0 },
    { id: "media", title: "Música", description: "Abrir el reproductor", symbol: "library_music", page: 1 },
    { id: "performance", title: "Rendimiento", description: "CPU, memoria, GPU, discos y red", symbol: "speed", page: 2 },
    { id: "weather", title: "Clima", description: "Buscar una ciudad y ver el pronóstico", symbol: "cloud", page: 3 },
    { id: "windows", title: "Ventanas", description: "Cambiar de ventana", symbol: "desktop_windows", prefix: "@ " },
    { id: "calculator", title: "Calculadora", description: "Escribir una operación", symbol: "calculate", prefix: "= " },
    { id: "units", title: "Conversor", description: "Convertir unidades", symbol: "straighten", prefix: "~ " }
]

function normalize(value) {
    return value.trim().toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
}

function matching(query) {
    const term = normalize(query)
    return actions.filter(action => action.id.includes(term) || normalize(action.title).includes(term))
}
