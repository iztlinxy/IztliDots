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
- En el centro, icono y nombre vertical de la aplicacion activa; el titulo
  completo se muestra al pasar el raton. Sin ventana activa muestra Escritorio.
- Abajo, aplicaciones abiertas o fijadas, calendario y reloj de 12 horas con
  hora y minutos centrados en filas separadas y A. M./P. M. en una sola linea
  debajo, con el mismo tamaño que los numeros.
  El reloj es solo informativo: los clics no abren el calendario ni cambian el formato.
  El bloque ajusta su altura al contenido. Una capsula agrupa red, Bluetooth, bateria
  (solo en equipos compatibles) y un selector de planes de energia. Este permite
  elegir Economizador (hoja), Equilibrado (balanza) o Alto rendimiento (cohete)
  mediante tres iconos en una fila. Muestra el perfil activo en texto y resalta
  su icono, sin tooltips. Al pasar el raton por el icono de planes de energia,
  el menu se abre tras 180 ms. Se cierra al salir de ese icono, sin retardo
  configurado (0 ms), incluso al mover el raton sobre el panel.
  El panel se une a los marcos izquierdo e inferior mediante curvas concavas,
  como una extension de la barra, y comparte su color de fondo.
  El boton de sesion y energia queda separado al final.

Los escritorios comparten una capsula sutil derivada del tema global.
Mide 28 px de ancho y queda centrada en el lateral de 48 px, con 10 px de margen
a cada lado. Los Pac-Man miden 14 px; el enfocado tiene un circulo de 24 px con
el color `selected`, los ocupados muestran un Pac-Man claro y los vacios un
punto tenue. Sus nombres y cantidad de ventanas aparecen al pasar el raton.
Las aplicaciones se muestran solo en el grupo inferior, con iconos de 18 px,
sin indicadores laterales ni fondo de seleccion. El microfono sigue retirado.
Los colores se ajustan globalmente en `themes/yasb.qml`.
Si el grupo crece demasiado, se puede arrastrar verticalmente; la rueda cambia
de escritorio y mantiene visible el enfocado. El grupo inferior de aplicaciones
conserva su propio desplazamiento.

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
Usa `C:\Users\iztli\Pictures\wallpapers`, incluyendo sus subcarpetas.
La lista `wallpaperFolders` en `components/BottomLauncher.qml` permite elegir
otras carpetas. No se cambian colores ni se ejecutan las acciones de sistema
mostradas en la imagen de referencia.

### Panel superior

Pasa el raton por la marca situada en el centro superior de la pantalla.
Tras 180 ms se despliega un dashboard de hasta 1000 × 610 px, adaptado al monitor.
Se une a la franja visible del frame superior con curvas concavas y comparte su
color de fondo. Las tarjetas conservan la paleta global. Tiene cuatro pestañas:

- **Dashboard:** clima y sistema arriba; reloj vertical, calendario mensual e
  indicadores circulares de CPU, RAM y disco debajo; musica en una tarjeta
  vertical a la derecha, con caratula, visualizador y controles de reproduccion.
  La tarjeta de sistema muestra el equipo y tiempo encendido, junto con accesos
  a aplicaciones, notificaciones, fondos, centro de control y bandeja del sistema.
- **Media:** caratula, espectro circular del audio, titulo, artista, controles,
  posicion y selector de reproductor.
- **Rendimiento:** CPU, RAM y grafica de actividad del procesador.
- **Clima:** busqueda de ciudad, condiciones actuales y pronostico de siete dias.
  La ciudad elegida se conserva mediante el servicio de clima de YASB. Sin una
  ubicacion configurada, la tarjeta invita a elegirla y no muestra datos ficticios.

El calendario permite cambiar de mes con las flechas; pulsa su encabezado para
volver al mes actual. El boton Escritorios en la tarjeta de sistema conserva el
acceso a los escritorios de Windows y espacios de GlazeWM.

El panel permanece abierto mientras el raton esta en el activador o dentro del
panel. Se cierra 450 ms despues de salir, al pulsar Escape o con el boton de
cerrar. Tambien puedes abrirlo con un clic; el activador admite Tab y Enter.
El panel se cierra cuando su borde superior se oculta en pantalla completa.

Los controles de reproduccion y posicion dependen de lo que la aplicacion
publique mediante Windows. El brillo solo funciona con monitores compatibles.
El visualizador usa el audio de salida del sistema, no el microfono. Se activa
en Dashboard durante la reproduccion y en la pestaña Media mientras este abierta.
El indicador de disco consulta el uso de la unidad de Windows cada 20 segundos
solo mientras Dashboard esta activo. El escritorio y el fondo se conservan.

## Configuracion

- `config.yaml`: los cuatro bordes, grosores, monitores y ocultacion en pantalla completa.
- `layouts/minimal.qml`: unico layout; superficie y curvas interiores del marco.
- `layouts/FrameState/`: comparte el ancho de los laterales por monitor para alinear las esquinas.
- `themes/yasb.qml`: paleta azul y esquinas de los paneles.
- `widgets/QuickLaunch/`, `SidebarNavigation/` y `GlazeWorkspaces/`: buscador y navegacion superior.
- `widgets/SidebarApp/`: aplicacion activa al centro.
- `widgets/SidebarFooter/`, `SidebarApps/` y `SidebarPower/`: aplicaciones, reloj y controles inferiores.
- `widgets/SidebarPowerPlans/`: selector de los tres planes de energia principales de Windows.
- `components/PowerProfileIcon.qml`: iconos de hoja, balanza y cohete del selector.
- `components/WorkspaceCatalog.qml`: lista completa de escritorios, compartida por la barra y el panel.
- `components/BottomLauncher.qml` y `LauncherResult.qml`: lanzador inferior y selector de fondos.
- `widgets/Dashboard/Dashboard.qml`: activador, tiempos de hover y navegacion del panel.
- `components/DashboardOverview.qml`: distribucion de tarjetas de Dashboard.
- `components/DashboardCalendar.qml`: calendario mensual con navegacion.
- `components/DashboardGauge.qml`: indicadores circulares de CPU, RAM y disco.
- `components/DashboardPlayerCard.qml`: tarjeta vertical de musica y visualizador.
- `components/DashboardWeather.qml` y `DashboardWeatherIcon.qml`: pagina de clima e iconos.
- `components/DashboardMedia.qml`: pagina Media.
- `components/DashboardPerformance.qml`: pagina Rendimiento.
- `components/DashboardWorkspaces.qml`: pagina Escritorios.
- `components/PanelAction.qml`, `PanelPage.qml` y `StatCard.qml`: piezas compartidas.

Solo se conservan los widgets utilizados por el marco y sus paneles.
Los controles de Dashboard se cargan desde `components/DashboardOverview.qml`.
Los widgets del lateral se declaran en `frame-left`, dentro de `config.yaml`.
Para elegir la carpeta de fondos, edita `settings.folders` en
`widgets/Wallpapers/Wallpapers.qml`; usa `C:\Users\iztli\Pictures\wallpapers`.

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
