# Guía del escritorio YASB

## Paneles y widgets

El marco se oculta en pantalla completa. Cada monitor tiene borde izquierdo
de 48 px, derecho de 8 px y ventanas superior e inferior de 28 px para las
curvas. La línea horizontal visible mide 8 px.

- **Izquierda**. `仙` abre el lanzador. La cápsula muestra todos los escritorios,
  incluidos los inactivos. Haz clic o usa la rueda para cambiar de escritorio.
  El título vertical del centro se adapta al espacio libre. Al pasar el ratón
  se abre la vista previa de la ventana activa. La flecha inferior despliega
  la bandeja con menús nativos.
- **Estado**. La campana abre notificaciones de Windows. El selector de teclado
  cambia de color con Bloq Mayús. Hay controles independientes para volumen,
  micrófono, red, Bluetooth, batería y planes de energía. Los paneles se abren
  al pasar el cursor o al hacer clic en el icono y se acoplan a los bordes
  izquierdo e inferior del marco. La batería se oculta en equipos sin batería.
  El micrófono está desactivado inicialmente en la barra.
- **Sesión**. El botón inferior permite bloquear, suspender, hibernar, cerrar
  sesión, reiniciar o apagar. Cada acción requiere confirmación. Hibernar
  depende de la configuración de Windows.
- **Arriba**. El panel se abre desde el centro del borde o con **Alt + B**.
  El calendario cambia de mes con las flechas y vuelve al mes actual al pulsar
  el título. El perfil muestra la foto de Windows y el tiempo de actividad.
  El reproductor usa la sesión multimedia activa y habilita los controles
  disponibles. La pestaña Clima permite elegir ciudad y consultar siete días.
- **Rendimiento**. Los anillos muestran CPU, RAM y disco del sistema. Haz clic
  para ver GPU, unidades, tráfico de red y batería. La temperatura de CPU
  necesita un sensor compatible de LibreHardwareMonitor u OpenHardwareMonitor.
  El panel descarga las tarjetas y detiene la consulta de hardware al cerrarse.
- **Derecha**. Pasa el cursor por el borde derecho o pulsa **Alt + C** para abrir
  el panel a toda altura. Las notificaciones de Windows se agrupan por aplicación
  arriba. Los accesos rápidos alternan Wi-Fi, Bluetooth, sonido, micrófono y
  No molestar. El icono **Ajustes**, **Alt + S** y `>personalizar`
  abren la ventana de Ajustes en el monitor correspondiente. Si abriste el
  panel con el cursor, se cierra al salir tanto del panel como de la zona de
  apertura. El brillo depende de cada pantalla.
  El indicador temporal de nivel aparece al cambiar el volumen o el brillo.
  El del micrófono es opcional. El control **Mantener activo** mantiene activos
  el equipo y la pantalla hasta cancelarlo o cumplir una hora.
- **Grabación**. **Grabar** usa la escena activa de OBS. Si OBS está cerrado, lo
  inicia con la orden de grabar. Con el servidor WebSocket local activo, también
  puedes pausar, reanudar y detener la grabación desde el panel. El panel lee la
  configuración local del servidor. `OBS_PASSWORD` en `yasb/.env` permite usar
  una contraseña distinta. Para grabar un área, selecciona **Área** y pulsa **Recortes**.
  **Grabaciones** lista los vídeos recientes de la carpeta del perfil activo de
  OBS y de Recortes. Haz clic en un archivo para abrirlo.
- **Fondo**. Activa el reloj y el visualizador por separado en **Personalizar**.
  Se dibujan en una ventana transparente detrás de las aplicaciones. Pueden
  quedar ocultos al usar Mostrar escritorio o fondos animados.

## Lanzador

Pulsa **Alt + Espacio**, escribe para filtrar y selecciona con las flechas y
Enter. La lista inicial ordena las aplicaciones por nombre. Esc cierra el panel.

| Entrada | Resultado |
| --- | --- |
| `>` | Ver todas las acciones disponibles. |
| `>fondos` o `>wallpapers` | Filtrar miniaturas por nombre y aplicar un fondo. |
| `>random` | Aplicar un fondo aleatorio de la biblioteca. |
| `>personalizar` o `>settings` | Editar preferencias locales. |
| `>controles` | Abrir los controles rápidos. |
| `>dashboard`, `>musica`, `>rendimiento`, `>clima` | Abrir una pestaña directamente. |
| `@` | Buscar ventanas abiertas. |
| `= 12 * 8` | Calcular. |
| `~ 5 km to mi` | Convertir unidades. |

**Settings → Wallpaper & Style** muestra el fondo actual. **Wallpapers** abre
la biblioteca o permite elegir un archivo. **Colours** abre el selector de acento.

Para elegir qué carpeta recorre la biblioteca, copia [.env.example](.env.example)
a `yasb/.env` si aún no existe y define
`YASB_WALLPAPERS_PATH=C:/Users/tu-usuario/Pictures/wallpapers`.
YASB incluye las subcarpetas. Usa barras `/` y ejecuta `yasbc reload` después
de editar la ruta. El archivo `.env` se excluye de Git.

**Settings → Network** busca redes cercanas en **Wi-Fi**. Selecciona una red
para conectarte e introduce la contraseña si hace falta. **Ethernet** muestra
los datos de la conexión principal por cable y abre su configuración en Windows.

**Settings → Audio** permite elegir la salida y el micrófono, ajustar sus niveles
y silenciarlos por separado. Abre **App volumes** para actualizar la lista
y controlar el volumen y el silencio de cada aplicación.

## Arquitectura

| Carpeta | Qué contiene |
| --- | --- |
| [settings](settings) | `Desktop.qml` registra opciones, señales compartidas y atajos. `Caelestia.qml` define la paleta Material 3. |
| [themes](themes) | `yasb.qml` conecta la paleta con los roles de color de los widgets nativos. |
| [layouts](layouts) | `minimal.qml` distribuye las ranuras. Los auxiliares en [components/frame](components/frame) pintan las curvas con las dimensiones por monitor de `FrameState`. |
| [widgets](widgets) | Puntos de entrada que se pueden colocar en [config.yaml](config.yaml). |
| [components](components) | `BarPopup` gestiona el ciclo de vida de los popups. `SidePanel` y `DockedSurface` comparten el anclaje al marco. `PopupHover` gestiona los tiempos del cursor. |
| [modules/sidebar](modules/sidebar) | Reloj, bandeja, estado, perfiles de energía y sesión. |
| [modules/dashboard](modules/dashboard) | Pestañas, perfil, calendario, clima, música y [rendimiento](modules/dashboard/performance). |
| [modules/controls](modules/controls) | Centro de control, accesos rápidos e indicadores de nivel. |
| [modules/settings](modules/settings) | La ventana se crea al abrir Ajustes y carga solo la página seleccionada. Audio reutiliza los servicios del centro de control. |
| [modules/launcher](modules/launcher) | Proveedores de búsqueda, lista de acciones, resultados y selector de fondos. |
| [services](services) | Catálogo de GlazeWM, consultas de hardware y utilidades de Windows. |

Para agregar un widget, crea `widgets/Nombre/Nombre.qml` con la propiedad
`required property BarBase bar` y registra `Nombre` en el borde correspondiente.
Coloca las vistas bajo `modules`, los controles compartidos bajo `components`
y las consultas al sistema bajo `services`. Una preferencia booleana nueva
se declara en `Desktop.options` y se consulta con `Desktop.enabled("clave")`.
Las preferencias locales tienen prioridad sobre los valores iniciales.

Tras cambiar módulos o archivos `qmldir`, usa `yasbc reload` para renovar la
caché de QML. Si un componente falla, revisa `yasbc log`. Para generar rutas
locales del editor, usa `yasbc write-qml-ini`.

## Alcance de la adaptación

La referencia es [Caelestia Shell](https://github.com/caelestia-dots/shell)
y su [paleta base M3Palette](https://github.com/caelestia-dots/shell/blob/main/services/Colours.qml).
El color inicial es rosa sobre superficies oscuras. El selector ofrece también
durazno y salvia. Cambiar el fondo conserva los colores elegidos.

El bloqueo, la autenticación y los avisos emergentes siguen a cargo de Windows.
La campana usa el [centro de notificaciones de YASB](https://docs.yasb.dev/preview/services/service-notifications).
**Recortes** abre la herramienta de Windows para capturas y grabación interactiva.
**Modo de juego** y **VPN** abren las páginas de configuración del sistema.
El modo temporal de pantalla activa usa
[SetThreadExecutionState](https://learn.microsoft.com/es-es/windows/win32/api/winbase/nf-winbase-setthreadexecutionstate).
La configuración no instala Hyprland, Quickshell ni los servicios de Linux.
