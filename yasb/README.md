# YASB 3.0 Preview

Barra mínima vertical de 48 px en el borde izquierdo de todos los monitores.
Fondo oscuro opaco, texto gris, sin desenfoque, bordes ni animaciones decorativas.
Reserva espacio para que las ventanas no cubran la barra.

- Arriba: escritorios virtuales de Windows e icono de la ventana del monitor;
  el título aparece al pasar el ratón.
- Centro: hora y minutos apilados en formato de 24 horas.
- Abajo: icono de volumen y acceso a los controles de sonido.

## Usar esta carpeta

Desde la raíz del repositorio en PowerShell:

```powershell
$env:YASB_CONFIG_HOME = (Resolve-Path .\yasb).Path
[Environment]::SetEnvironmentVariable('YASB_CONFIG_HOME', $env:YASB_CONFIG_HOME, 'User')
yasbc stop
yasbc start
yasbc --config
```

## Ajustes

- `config.yaml`: posición, ancho, monitores y widgets activos. Define una sola barra.
- `layouts/minimal.qml`: único layout; separación y forma de la barra.
- `themes/yasb.qml`: colores neutros y fuente Segoe UI de 12 px.
- `widgets/Workspaces/Workspaces.qml`: hasta cuatro escritorios alrededor del activo;
  clic para cambiar y rueda para navegar. Son los escritorios de Windows.
- `widgets/Window/Window.qml`: icono con el título al pasar el ratón, limitado al monitor correspondiente.
- `widgets/Clock/Clock.qml`: reloj integrado de YASB; clic abre el calendario.
- `widgets/Volume/Volume.qml`: volumen integrado de YASB; clic abre controles,
  rueda ajusta el volumen.

El reloj y el volumen usan `Yasb.Widgets`, incluido en la instalación de YASB.
Los otros widgets y componentes del repositorio quedan disponibles, pero no están activos.

YASB recarga la configuración automáticamente. Para recargar también componentes
compartidos, ejecuta `yasbc reload`. Usa `yasbc log` para consultar errores de carga.

Para generar las rutas locales del editor QML:

```powershell
yasbc write-qml-ini
```

Referencia: [documentación de YASB 3.0](https://docs.yasb.dev/preview/getting-started).
