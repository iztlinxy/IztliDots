# YASB 3.0 Preview

Base basada en la [guía oficial](https://docs.yasb.dev/preview/getting-started).
Barra superior flotante en todos los monitores, con ventana activa a la izquierda,
reloj al centro y CPU, memoria y volumen a la derecha. Reserva espacio para las
ventanas y usa desenfoque en Windows 11.

- `config.yaml`: barra y widgets integrados con sus opciones predeterminadas.
- `layouts/floating.qml`: bordes, esquinas y separación.
- `themes/yasb.qml`: colores y tipografía; sigue el modo claro/oscuro de Windows.
- `styles.css` y `css/` pertenecen a la configuración anterior y no se utilizan
  en la versión QML.

## Usar esta carpeta

En PowerShell, desde la raíz del repositorio, antes de iniciar YASB:

```powershell
$env:YASB_CONFIG_HOME = (Resolve-Path .\yasb).Path
yasbc start
```

Si YASB ya está abierto, ciérralo primero con `yasbc stop` y ejecuta los comandos
anteriores. La variable solo se establece para esa sesión de PowerShell.
Como alternativa, copia `config.yaml`, `layouts/` y `themes/` a
`%USERPROFILE%\.config\yasb`.

Los cambios en YAML y en los QML referenciados se recargan automáticamente.
Para diagnosticar errores, usa `yasbc log`.

Para personalizar un widget integrado, ejecuta por ejemplo
`yasbc addons install Clock` con `YASB_CONFIG_HOME` apuntando a esta carpeta;
se creará `widgets/Clock/Clock.qml` con sus opciones.
