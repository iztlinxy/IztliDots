# YASB 3.0 Preview

Base basada en la [guía oficial](https://docs.yasb.dev/preview/getting-started).
Barra superior flotante en todos los monitores, con ventana activa a la izquierda,
reloj al centro y CPU, memoria y volumen a la derecha. Reserva espacio para las
ventanas y usa desenfoque en Windows 11.

- `config.yaml`: barra y distribución de nuestros widgets locales.
- `layouts/floating.qml`: bordes, esquinas y separación.
- `themes/yasb.qml`: colores y tipografía; sigue el modo claro/oscuro de Windows.
- `components/StatusLabel.qml`: apariencia compartida de las etiquetas.
- `widgets/Nombre/Nombre.qml`: código y opciones de cada widget propio.
- `templates/MyWidget/`: punto de partida para crear otro widget.

Todos los widgets activos están escritos aquí en QML. Usan los servicios de
YASB mediante `import Yasb` para leer datos de Windows. No requieren instalar
addons, manifiestos ni importar los widgets visuales de `Yasb.Widgets`.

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

## Editar y diseñar

Cada archivo de `widgets/` declara sus opciones al principio. Cambia su QML
para modificar el contenido, añadir controles, animaciones o popups.

| Widget | Opciones y comportamiento |
| --- | --- |
| `IztliWindow` | Título de la ventana; `monitorExclusive` y texto del escritorio. |
| `IztliClock` | Formato, idioma y zona horaria; clic alterna fecha completa y segundos. |
| `IztliCpu` | Intervalo de lectura y umbral de alerta `warnAt`. |
| `IztliMemory` | Intervalo de lectura y umbral de alerta `warnAt`. |
| `IztliVolume` | Clic silencia; rueda cambia volumen; `scrollStep` controla el incremento. |

Para cambiar la apariencia común, edita `components/StatusLabel.qml`.
Los colores y fuentes generales están en `themes/yasb.qml`; la forma y separación
de la barra están en `layouts/floating.qml`.

YASB recarga los cambios en `config.yaml`, widgets, tema y layout activos.
Después de editar componentes compartidos, ejecuta `yasbc reload` para asegurar
que las instancias usan el componente actualizado. Los widgets que crees en
`widgets/` solo se muestran cuando los agregas a `config.yaml`.

## Crear un widget

Desde la raíz del repositorio:

```powershell
Copy-Item -LiteralPath .\yasb\templates\MyWidget -Destination .\yasb\widgets\MyWidget -Recurse
```

Edita `widgets/MyWidget/MyWidget.qml` y agrega `MyWidget` a una lista `left`,
`center` o `right` en `config.yaml`. Si cambias el nombre, la carpeta y su QML
principal deben llamarse igual. La plantilla hereda `bar`, dimensiones y estilo
de `StatusLabel`. También puedes crear un `Item` desde cero con
`required property BarBase bar` e `import Yasb.Bar`.

Para datos del sistema, añade `import Yasb` e instancia el servicio que necesites;
`IztliCpu` muestra un ejemplo mínimo con `CpuMonitor`. Los recursos propios,
como iconos, pueden ir junto al widget y resolverse con `Qt.resolvedUrl()`.

## Editor y diagnóstico

En VS Code, instala la extensión recomendada **Qt Qml** para completar código
y mostrar diagnósticos. Desde una terminal que apunte a esta configuración:

```powershell
yasbc write-qml-ini
```

Genera `.qmlls.ini` y `.qmllint.ini` con las rutas de Qt y YASB de tu equipo.
Están excluidos de Git; vuelve a generarlos si mueves la instalación o esta carpeta.
Para revisar errores de carga usa `yasbc log`.

Referencias: [widgets propios](https://docs.yasb.dev/preview/writing-widgets),
[servicios](https://docs.yasb.dev/preview/services),
[temas](https://docs.yasb.dev/preview/themes) y
[layouts](https://docs.yasb.dev/preview/layouts).
