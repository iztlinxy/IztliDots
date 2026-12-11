# YASB 3.0 Preview

Base basada en la [guía oficial](https://docs.yasb.dev/preview/getting-started).
Barra superior flotante en todos los monitores, con ventana activa a la izquierda,
reloj al centro y CPU, memoria y volumen a la derecha. Reserva espacio para las
ventanas y usa desenfoque en Windows 11.

- `config.yaml`: barra y widgets integrados con sus opciones predeterminadas.
- `layouts/floating.qml`: bordes, esquinas y separación.
- `themes/yasb.qml`: colores y tipografía; sigue el modo claro/oscuro de Windows.

## Usar esta carpeta

En PowerShell, desde la raíz del repositorio, guarda la ruta para tu usuario
y aplícala también a la sesión actual:

```powershell
$env:YASB_CONFIG_HOME = (Resolve-Path .\yasb).Path
[Environment]::SetEnvironmentVariable('YASB_CONFIG_HOME', $env:YASB_CONFIG_HOME, 'User')
yasbc stop
yasbc start
yasbc --config
```

La variable queda guardada para futuras sesiones. Las terminales ya abiertas
deben volver a abrirse para heredarla. `yasbc --config` debe mostrar la carpeta
`yasb` de este repositorio.

Los cambios en YAML y en los QML referenciados se recargan automáticamente.
Para diagnosticar errores, usa `yasbc log`.

Para personalizar un widget integrado, ejecuta por ejemplo
`yasbc addons install Clock` con `YASB_CONFIG_HOME` apuntando a esta carpeta;
se creará `widgets/Clock/Clock.qml` con sus opciones.
