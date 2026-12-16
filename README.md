# IztliDots

Un escritorio personalizable para Windows con el marco y los paneles de
[Caelestia](https://github.com/caelestia-dots/shell) adaptados a
[YASB 3.0](https://docs.yasb.dev/preview/) y [GlazeWM](https://github.com/glzr-io/glazewm).
La configuración incluye cuatro bordes por monitor y nueve espacios de trabajo.

![Panel superior con clima, perfil, calendario, rendimiento y música](docs/previews/dashboard.png)

*Vista previa de los componentes QML con datos simulados.*

## Primer inicio

Usa Windows 11, YASB Reborn 3.0 con soporte QML y GlazeWM. La configuración de
YASB 2 no es compatible. Abre PowerShell en la raíz de este repositorio.

```powershell
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot . -WhatIf
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot .
```

El primer comando muestra las rutas. El segundo guarda `YASB_CONFIG_HOME` y
`GLAZEWM_CONFIG_PATH` para tu usuario y la terminal actual. Sin `-ConfigRoot`,
el script pregunta por la carpeta y acepta la del repositorio con Enter.

Abre ambas aplicaciones desde esa terminal para que lean las variables.
Si ya estaban abiertas con otras rutas, ciérralas antes de volver a iniciarlas.

```powershell
yasbc --config
yasbc start
glazewm start
```

## Uso diario

| Acceso | Función |
| --- | --- |
| **Alt + Espacio** o `仙` | Buscar aplicaciones. Escribe `>` para ver las acciones. |
| **Alt + B** o centro del borde superior | Abrir el panel con clima, música, perfil y rendimiento. |
| **Alt + C** o centro del borde derecho | Abrir controles y preferencias. |
| Rueda en el borde derecho | Cambiar volumen. Con **Mayús**, ajustar el brillo si el monitor lo admite. |
| **Alt + 1…9** | Cambiar de escritorio. Con **Mayús**, mover la ventana. |
| **Esc** | Cerrar el panel abierto. |

En **Alt + C → Personalizar** se pueden cambiar el acento, el formato del reloj,
los iconos, la apertura al pasar el ratón, los indicadores y los elementos sobre
el fondo. Los cambios se guardan por usuario en
`%LOCALAPPDATA%\YASB\data\IztliDots\preferences.json`. **Restablecer preferencias**
recupera los valores definidos en el repositorio.

| Controles | Personalizar |
| --- | --- |
| ![Controles con datos de ejemplo](docs/previews/controles.png) | ![Preferencias del escritorio](docs/previews/preferencias.png) |

## Dónde hacer cambios

| Ruta | Responsabilidad |
| --- | --- |
| [yasb/config.yaml](yasb/config.yaml) | Monitores, bordes, dimensiones y orden de los widgets. |
| [yasb/settings](yasb/settings) | Colores, atajos, tiempos, opciones iniciales y preferencias. |
| [Guía de YASB](yasb/README.md) | Mapa de componentes, acciones, fondos y compatibilidad. |
| [GlazeWM](glazewm/README.md) | Escritorios, reglas de ventanas, atajos y bordes. |
| [Scripts](Scripts) | Configuración de rutas y utilidades independientes de mantenimiento. |
| [tests](tests) | Pruebas de la configuración, el lanzador y los componentes QML. |

El script opcional `Scripts\maintenance\Remove-DefaultUserFolders.ps1` puede
eliminar carpetas personales de forma permanente. Es independiente de la
instalación y no se ejecuta al iniciar el escritorio.

## Verificar cambios

Las pruebas necesitan Python, YASB 3 instalado y las dependencias de desarrollo.
Si YASB está fuera de `C:\Program Files\YASB`, define `YASB_INSTALL_DIR` con la
carpeta de instalación que contiene `core`.

```powershell
python -m pip install -r tests/requirements.txt
python -B tests/test_desktop.py -v
```

Para probar en el escritorio, recarga YASB con `yasbc reload` y revisa `yasbc log`.
Usa **Alt + Mayús + R** para recargar la configuración de GlazeWM.
