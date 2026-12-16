# Marco de escritorio para YASB 3.0

Marco azul alrededor de los cuatro bordes de cada monitor, con esquinas
interiores redondeadas y un lateral izquierdo de 48 px.
La parte superior e inferior reservan 28 px para dibujar las curvas; su linea
central visible mide 8 px. El borde derecho mide 8 px.

Los cuatro bordes componen un solo diseño y comparten `layouts/minimal.qml`.
Windows necesita una ventana de barra por borde; por eso `config.yaml` contiene
cuatro entradas. Todos los bordes se ocultan en pantalla completa.

El lateral izquierdo muestra, de arriba abajo:

- `仙` (inmortal) abre Quick Launch, sin texto al pasar el raton. Permite buscar
  aplicaciones y usar la calculadora mediante el prefijo `=`. Su icono mide 22 px.
- Capsula ovalada para los escritorios de GlazeWM, debajo de Quick Launch.
- Todas las barras muestran los mismos escritorios de todos los monitores,
  incluidos los vacios aun no abiertos. Clic para cambiar; rueda para navegar.
- En el centro del lateral aparece el icono y el titulo vertical de la ventana
  activa. Al pasar el raton se abre una vista previa en vivo con el nombre de la
  aplicacion; haz clic en la miniatura o su cabecera para activar la ventana.
  El titulo se recorta al espacio disponible para no tapar los otros controles.
- Abajo, una flecha abre la bandeja del sistema en un panel unido al lateral,
  con curvas concavas y el mismo fondo del marco. Muestra todos los iconos de
  la bandeja (incluidos los fijados) en una cuadricula de hasta cinco columnas,
  con iconos de 18 px y sus menus nativos al hacer clic derecho. Admite clic,
  doble clic y clic central. Otro clic en la flecha, Escape o un clic fuera
  cierran el panel; permanece abierto mientras se usa el menu de un icono.
  La bandeja no incluye una lista de ventanas abiertas.
- Calendario y reloj de 12 horas con
  hora y minutos centrados en filas separadas y A. M./P. M. en una sola linea
  debajo, con el mismo tamaño que los numeros.
  El reloj es solo informativo: los clics no abren el calendario ni cambian el formato.
  El bloque ajusta su altura al contenido. Una capsula agrupa red, Bluetooth, bateria
  (solo en equipos compatibles) y un selector de planes de energia. Este permite
  elegir Economizador (hoja), Equilibrado (balanza) o Alto rendimiento (cohete)
  mediante tres iconos en una fila. Muestra el perfil activo en texto y resalta
  su icono, sin tooltips. Al pasar el raton por el icono de planes de energia,
  el menu se abre tras 180 ms. Permanece abierto sobre el icono, el panel y la
  pequeña zona de paso entre ambos. Se cierra al salir de esas areas, sin retardo
  configurado (0 ms).
  El panel se une a los marcos izquierdo e inferior mediante curvas concavas,
  como una extension de la barra, y comparte su color de fondo.
  El boton de sesion y energia queda separado al final.

Los escritorios comparten una capsula sutil derivada del tema global.
Mide 28 px de ancho y queda centrada en el lateral de 48 px, con 10 px de margen
a cada lado. Los Pac-Man miden 14 px; el enfocado tiene un circulo de 24 px con
el color `selected`, los ocupados muestran un Pac-Man claro y los vacios un
punto tenue. Sus nombres y cantidad de ventanas aparecen al pasar el raton.
Los iconos de aplicaciones aparecen solo dentro de la bandeja desplegable.
El microfono sigue retirado.
Los colores se ajustan globalmente en `themes/yasb.qml`.
Si el grupo crece demasiado, se puede arrastrar verticalmente; la rueda cambia
de escritorio y mantiene visible el enfocado.

`components/WorkspaceCatalog.qml` combina el estado global de GlazeWM con los
nombres de la lista `workspaces` de su YAML. Lee `GLAZEWM_CONFIG_PATH`, la carpeta
`glazewm` del repositorio o la ubicacion predeterminada, y comprueba cambios cada
cinco segundos. Admite el formato de lista `- name:` de este repositorio.
Al elegir un escritorio aun no abierto, lo enfoca por nombre mediante la CLI.

La paleta temporal usa azul intenso para el marco, blanco para los elementos
del lateral y azules claros para el panel, facilitando distinguir sus limites.

## Abrir el panel

### Quick Launch en el borde inferior

Pulsa `仙` o **Alt + Espacio** para abrir el lanzador centrado y unido visualmente
al marco inferior. La lista aparece arriba y el campo de busqueda abajo.
El atajo sustituye al anterior `wm-cycle-focus` de GlazeWM. Escape, la cruz o
un clic fuera cierran el lanzador; las flechas y Enter permiten elegir.

Al abrir muestra las aplicaciones instaladas en orden alfabetico. Busca una
aplicacion por nombre o escribe `=` seguido de una operacion.
Con `>wallpapers` aparece la opcion **Wallpapers**: Enter abre las miniaturas.
Puedes filtrar los fondos por nombre y aplicar uno con clic o Enter.
Usa la carpeta definida por `YASB_WALLPAPERS_PATH` en `.env`, incluyendo sus
subcarpetas. No se cambian colores ni se ejecutan las acciones de sistema
mostradas en la imagen de referencia.

### Panel superior

Pasa el raton por una zona invisible de hasta 300 × 7 px en el centro superior
de la pantalla. No hay una marca clara sobre el frame. El dashboard comienza
justo debajo de esa zona para no taparla ni interrumpir la deteccion del raton.
Tras 180 ms se despliega un panel oscuro de 800 × 514 px con dos curvas de 24 px
que lo unen al marco. En pantallas pequeñas se reduce de forma proporcional.

La pestaña Dashboard reúne seis tarjetas. Arriba aparecen el clima y el perfil
de Windows con su foto de usuario circular y el tiempo que lleva encendido el equipo.
Si la foto no está disponible, aparece un icono de usuario. Abajo están el reloj de
12 horas, el calendario y tres medidores circulares. Las flechas cambian de mes
y el título del calendario vuelve al mes actual. El reproductor ocupa la columna
derecha y muestra la portada, el progreso y los controles disponibles.

- **Media** amplía el reproductor y permite cambiar de posición si la aplicación
  lo admite.
- **Rendimiento** muestra CPU y GPU arriba, con almacenamiento, red y memoria
  debajo. La batería solo aparece si Windows la detecta. La columna se llena
  según el porcentaje y muestra si se está cargando. Sin batería, las demás
  tarjetas aprovechan todo el ancho.
  El selector de almacenamiento permite cambiar entre unidades locales.
  La gráfica de red muestra descarga y subida, con totales de la sesión.
  La temperatura de CPU se obtiene de LibreHardwareMonitor u OpenHardwareMonitor
  si están en ejecución y exponen un sensor compatible. Si faltan temperaturas,
  se muestra la frecuencia de CPU o el uso de memoria de video, según corresponda.
  En la vista principal, los anillos muestran CPU, RAM y disco del sistema.
  Pasa el ratón para ver el porcentaje o haz clic para abrir Rendimiento.
- **Clima** permite buscar y seleccionar una ciudad y ver el pronóstico de siete
  días. Usa la ubicación guardada en YASB con el identificador `weather`.
  También se abre con un clic en la tarjeta del clima.

El panel permanece abierto mientras el raton esta en el activador o dentro del
panel. Se cierra 450 ms despues de salir o al pulsar Escape.
Tambien puedes abrirlo con un clic; el activador admite Tab y Enter.
Los cambios de foco entre ventanas no cierran el panel mientras se usa con el raton.
El panel se cierra cuando su borde superior se oculta en pantalla completa.

Al cerrar se descargan las tarjetas y se detienen las consultas del disco.
El pronóstico se conserva entre aperturas.

## Configuracion

- `config.yaml`: los cuatro bordes, grosores, monitores y ocultacion en pantalla completa.
- `.env`: rutas y claves locales; excluido de Git. `.env.example` es la plantilla compartida.
- `layouts/minimal.qml`: unico layout; superficie y curvas interiores del marco.
- `layouts/FrameState/`: comparte el ancho de los laterales por monitor para alinear las esquinas.
- `themes/yasb.qml`: paleta azul y esquinas de los paneles.
- `widgets/QuickLaunch/`, `SidebarNavigation/` y `GlazeWorkspaces/`: buscador y navegacion superior.
- `widgets/SidebarActiveWindow/`: titulo vertical y vista previa de la ventana activa.
- `widgets/SidebarFooter/`, `SidebarTray/` y `SidebarPower/`: bandeja del sistema, reloj y controles inferiores.
- `widgets/SidebarPowerPlans/`: selector de los tres planes de energia principales de Windows.
- `components/PowerProfileIcon.qml`: iconos de hoja, balanza y cohete del selector.
- `components/WorkspaceCatalog.qml`: lista completa de escritorios de GlazeWM para el lateral.
- `components/BottomLauncher.qml` y `LauncherResult.qml`: lanzador inferior y selector de fondos.
- `widgets/Dashboard/Dashboard.qml`: activador, tiempos de hover y marco del panel.
- `components/DashboardOverview.qml`: pestañas, perfil, reloj y distribución del Dashboard.
- `components/DashboardCalendar.qml`, `DashboardMedia.qml`, `DashboardPerformance.qml` y
  `DashboardWeather.qml`: calendario, reproductor, medidores y clima.
- `components/Performance*.qml`: tarjetas de rendimiento, gráfica de red y anillos.
- `components/BarItem.qml` y `SidePanel.qml`: piezas compartidas del lateral.

Solo se conservan los widgets utilizados por el marco y sus paneles.
Los paneles de Dashboard se declaran en `components/DashboardOverview.qml`.
Los widgets del lateral se declaran en `frame-left`, dentro de `config.yaml`.
Para elegir la carpeta de fondos del lanzador, edita `YASB_WALLPAPERS_PATH` en
`yasb/.env`. Si aun no existe, copia `yasb/.env.example` a `yasb/.env` y ajusta
la ruta; usa barras `/` en Windows. Sin esta variable, la lista de fondos queda vacia.
Puedes agregar otras rutas o claves como `NOMBRE=valor` y leerlas en QML con
`Environment.value("NOMBRE")`. No guardes claves reales en `.env.example`.
YASB carga `.env` desde su carpeta de configuracion al iniciar; despues de editarlo,
ejecuta `yasbc reload`. Consulta la [documentacion de Environment](https://docs.yasb.dev/preview/types/type-environment).

## Usar esta carpeta

Desde la raiz del repositorio en PowerShell:

```powershell
.\Scripts\Set-DotfilesEnvironment.ps1

yasbc stop
yasbc start
yasbc --config
```

YASB recarga `config.yaml` automaticamente. Despues de editar componentes
compartidos, ejecuta `yasbc reload`. Para consultar errores usa `yasbc log`.
Para generar las rutas locales del editor QML ejecuta `yasbc write-qml-ini`.

Referencias: [layouts](https://docs.yasb.dev/preview/layouts),
[busqueda de Quick Launch](https://docs.yasb.dev/preview/services/service-quicklaunch) y
[servicios multimedia](https://docs.yasb.dev/preview/services/service-media).
