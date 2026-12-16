// Only these actions can be dispatched. Search text is never passed to a shell.
const actions = [
    { id: "wallpapers", title: "Fondos", description: "Elegir un fondo de pantalla", glyph: "\ue7aa" },
    { id: "random", title: "Fondo aleatorio", description: "Usar una imagen de la biblioteca", glyph: "\ue8b1" },
    { id: "settings", title: "Personalizar", description: "Acento, widgets, reloj e indicadores", glyph: "\ue771" },
    { id: "controls", title: "Controles", description: "Audio, brillo y conectividad", glyph: "\ue9e9" },
    { id: "dashboard", title: "Dashboard", description: "Resumen del escritorio", glyph: "\ueca5", page: 0 },
    { id: "media", title: "Música", description: "Abrir el reproductor", glyph: "\ue8d6", page: 1 },
    { id: "performance", title: "Rendimiento", description: "CPU, memoria, GPU, discos y red", glyph: "\uec4a", page: 2 },
    { id: "weather", title: "Clima", description: "Buscar una ciudad y ver el pronóstico", glyph: "\ue753", page: 3 },
    { id: "windows", title: "Ventanas", description: "Cambiar de ventana", glyph: "\ue7f4", prefix: "@ " },
    { id: "calculator", title: "Calculadora", description: "Escribir una operación", glyph: "\ue8ef", prefix: "= " },
    { id: "units", title: "Conversor", description: "Convertir unidades", glyph: "\ue8ab", prefix: "~ " }
]

function normalize(value) {
    return value.trim().toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
}

function matching(query) {
    const term = normalize(query)
    return actions.filter(action => action.id.includes(term) || normalize(action.title).includes(term))
}
