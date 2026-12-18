<h1 align="center">YACS</h1>
<p align="center"><strong>Yet Another Caelestia Style</strong></p>

<p align="center">
  Un escritorio para Windows 11 inspirado en <a href="https://github.com/caelestia-dots/shell">Caelestia</a>.<br>
  Nueve espacios de trabajo, un marco por monitor y tus controles a un atajo de distancia.
</p>

<p align="center">
  <a href="#primer-inicio">Primer inicio</a> ·
  <a href="#atajos">Atajos</a> ·
  <a href="yasb/README.md">Guía de YASB</a> ·
  <a href="glazewm/README.md">Guía de GlazeWM</a>
</p>

<p align="center">
  <img src="docs/previews/dashboard.png" width="800" alt="Panel superior de YACS con el clima, el calendario, el uso de recursos y el reproductor de música">
  <br>
  <sub>Panel superior · Alt + B · Datos de ejemplo</sub>
</p>

## Un recorrido por el escritorio

YACS combina los paneles de **YASB** con el mosaico de ventanas de **GlazeWM**.
Cada monitor tiene su propio marco, que se oculta al entrar en pantalla completa.

- **A la izquierda**, cambia de escritorio con la rueda del ratón, consulta la ventana activa y abre la bandeja del sistema.
- **Arriba**, consulta el pronóstico de siete días, cambia de canción o abre los indicadores de CPU, memoria y disco para ver más detalles.
- **A la derecha**, revisa las notificaciones por aplicación, silencia el micrófono o inicia una grabación con OBS.
- **Desde el teclado**, pulsa **Alt + Espacio** y escribe el nombre de una aplicación. Usa `@` para encontrar una ventana abierta, `>fondos` para elegir un fondo o `= 12 * 8` para calcular.

## Ajustes en el monitor activo

Abre **Settings** con **Alt + S**. En **Audio** puedes pasar de los altavoces a
los auriculares, elegir el micrófono y ajustar el volumen de cada aplicación
desde **App volumes**.

<p align="center">
  <img src="docs/previews/ajustes.png" width="800" alt="Ajustes de audio de YACS con selectores de salida y micrófono, niveles de volumen y mezclador por aplicación">
  <br>
  <sub>Settings → Audio · Dispositivos de ejemplo</sub>
</p>

En **Wallpaper &amp; Style**, elige un fondo y un acento rosa, durazno o salvia.
**Network** permite conectarte a redes Wi-Fi y consultar la conexión Ethernet.
En **Connected devices** puedes gestionar los dispositivos Bluetooth guardados.
Las secciones de **Updates** a **About** están en desarrollo.

## Primer inicio

### Instalador para Windows 11 x64

Descarga **YACS-Setup** desde [GitHub Releases](https://github.com/iztlinxy/IztliDots/releases/latest).
Abre el ejecutable, elige una carpeta nueva y pulsa
**Instalar YACS**. El asistente incluye los dots y descarga YASB 3 Dev y
GlazeWM si faltan. Puedes abrir el escritorio desde **Inicio → YACS** y
elegir que YACS se abra al iniciar sesión.

Consulta la [guía del instalador](docs/instalador.md) para compilar el EXE
desde este repositorio, comprobarlo o retirar YACS.

### Instalación manual desde el repositorio

Necesitas Windows 11, [YASB Reborn 3.0 con QML](https://docs.yasb.dev/preview/)
y [GlazeWM](https://github.com/glzr-io/glazewm). YASB 2 es incompatible con esta configuración.

### 1. Obtén YACS

Si ya tienes el repositorio, abre PowerShell en su carpeta raíz. También puedes clonarlo con Git.

```powershell
git clone https://github.com/iztlinxy/IztliDots.git
Set-Location IztliDots
```

### 2. Configura las rutas

El primer comando muestra las rutas que se van a usar. El segundo guarda
`YASB_CONFIG_HOME` y `GLAZEWM_CONFIG_PATH` para tu usuario y la sesión actual
de PowerShell.

```powershell
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot . -WhatIf
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot .
```

### 3. Inicia el escritorio

Si YASB o GlazeWM ya estaban abiertos, ciérralos. Desde la misma terminal,
comprueba la ruta de YASB e inicia ambas aplicaciones.

```powershell
yasbc --config
yasbc start
glazewm start
```

Pulsa **Alt + B** para abrir el panel superior que aparece en la portada.

## Atajos

| Acción | Teclado | Con el ratón |
| --- | --- | --- |
| Abrir el lanzador | **Alt + Espacio** | Pulsa `仙` en la barra izquierda. |
| Ver el panel superior | **Alt + B** | Acerca el cursor al centro del borde superior. |
| Abrir el centro de control | **Alt + C** | Acerca el cursor al borde derecho. |
| Abrir Ajustes | **Alt + S** | Pulsa el engranaje del centro de control. |
| Cambiar de escritorio | **Alt + 1…9** | Usa la rueda sobre el selector de escritorios. |

Con **Alt + Mayús + 1…9** mueves la ventana activa y la sigues al escritorio
elegido. **Esc** cierra el panel abierto.

GlazeWM también asigna **Alt + S** al escritorio siguiente. Si ese atajo cambia
de escritorio, abre Ajustes desde el engranaje o escribe `>settings` en el lanzador.

## Personalización y desarrollo

La [guía de YASB](yasb/README.md) explica cómo añadir tu biblioteca de fondos,
configurar OBS y crear widgets. La [guía de GlazeWM](glazewm/README.md) cubre
el mosaico, los márgenes y las reglas de ventanas.

<details>
<summary>Archivos de configuración y preferencias</summary>

| Archivo o carpeta | Qué puedes cambiar |
| --- | --- |
| [yasb/config.yaml](yasb/config.yaml) | Monitores, bordes, dimensiones y orden de los widgets. |
| [yasb/settings](yasb/settings) | Paleta, atajos, tiempos y valores iniciales. |
| [glazewm/config.yaml](glazewm/config.yaml) | Espacios de trabajo, atajos y bordes de las ventanas. |

Las preferencias de YACS se guardan por usuario en
`%LOCALAPPDATA%\YASB\data\IztliDots\preferences.json`.

El [script de configuración](Scripts/Set-DotfilesEnvironment.ps1) solo prepara
las rutas. Para guardar opciones privadas, copia [yasb/.env.example](yasb/.env.example)
a `yasb/.env`. Git ignora ese archivo.

</details>

<details>
<summary>Organización del repositorio</summary>

| Carpeta | Contenido |
| --- | --- |
| [yasb](yasb/) y [glazewm](glazewm/) | Configuración del escritorio que usa el lanzador. |
| [Scripts](Scripts/) | Comandos de configuración, versión y compilación. |
| [installer/src](installer/src/) y [installer/tests](installer/tests/) | Código y pruebas del instalador de Windows. |
| [tests](tests/) | Pruebas del escritorio y del número de versión. |
| [docs](docs/) | Guía de instalación, capturas y notas de versión. |
| [.github/workflows](.github/workflows/) | Automatización de GitHub Releases. |

Los paquetes compilados se generan localmente en `dist/`. Las instrucciones
para construirlos y probarlos están en la [guía del instalador](docs/instalador.md#construir-y-verificar).

</details>

<details>
<summary>Pruebas y recarga del escritorio</summary>

Las [pruebas](tests) requieren Python y YASB 3. Si instalaste YASB fuera de
`C:\Program Files\YASB`, define `YASB_INSTALL_DIR` con la carpeta que contiene `core`.

```powershell
python -m pip install -r tests/requirements.txt
python -B tests/test_desktop.py -v
```

Para probar los cambios en el escritorio, recarga YASB con `yasbc reload`
y consulta `yasbc log`. Usa **Alt + Mayús + R** para recargar GlazeWM.

</details>
