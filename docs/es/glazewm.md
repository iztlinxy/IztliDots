[YACS](../../README.md#español) · [English](../en/glazewm.md) · [Instalación](installation.md) · [Paneles](yasb.md) · [Desarrollo](development.md)

# GlazeWM

[config.yaml](../../glazewm/config.yaml) controla la disposición de ventanas. YASB se inicia
por separado. La regla `ignore` para `yasb` permite que el marco y los paneles
conserven su posición.

| Combinación | Acción |
| --- | --- |
| Alt + flechas | Enfocar una ventana. También puedes usar Alt + H/J/K para izquierda, abajo y arriba. |
| Alt + Mayús + H/J/K/L o flechas | Mover una ventana. |
| Alt + 1…9 | Ir a un escritorio. Con Mayús, enviar la ventana y seguirla. |
| Alt + A / S / D | Escritorio anterior, siguiente o más reciente. |
| Alt + R | Redimensionar con flechas o H/J/K/L. Enter o Esc para salir. |
| Alt + F / M | Pantalla completa o minimizar. |
| Alt + Mayús + Espacio | Alternar ventana flotante. |
| Alt + Mayús + R | Recargar la configuración. |
| Alt + Mayús + P | Pausar o reactivar GlazeWM. |

**Alt + S** también está asignado a Ajustes. Si cambia de escritorio, usa el engranaje del centro de control o `>settings` en el lanzador.

La lista `workspaces` usa nombres entre comillas con el formato `- name: '1'`.
Al añadir o quitar escritorios, actualiza sus atajos en `keybindings`.
El [catálogo de YASB](../../yasb/services/WorkspaceCatalog.qml) consulta esa lista
cada cinco segundos y la combina con los escritorios que GlazeWM tiene abiertos.

Los bordes en `window_effects` usan el rosa inicial y el contorno de
[Caelestia.qml](../../yasb/settings/Caelestia.qml). GlazeWM lee colores literales.
El selector de acento de YASB cambia los paneles, sin reescribir el YAML.
Para personalizar también los bordes, edita los dos archivos y recarga GlazeWM.

## Área de trabajo dentro del marco

1. Mantén `reserve_space: true` en los cuatro bordes de [YASB](../../yasb/config.yaml).
   El tamaño reservado sigue `thickness`. La configuración actual usa
   28 px arriba y abajo, 48 px a la izquierda y 8 px a la derecha.
   Los 28 px horizontales incluyen la zona donde se dibujan las curvas.
   Windows usa su área de trabajo para acomodar las ventanas que se maximizan
   normalmente. [Barras de escritorio de Windows](https://learn.microsoft.com/en-us/windows/win32/shell/application-desktop-toolbars).
2. Ajusta `gaps.outer_gap` en [GlazeWM](../../glazewm/config.yaml) para añadir margen al
   mosaico dentro de esa área. El archivo ya suma 10 px a cada lado. Para
   acercar las ventanas al área reservada, usa `'0px'` en los cuatro lados.
   `inner_gap` controla la distancia entre ventanas.
   [Cálculo del área en GlazeWM 3.10.1](https://github.com/glzr-io/glazewm/blob/v3.10.1/packages/wm/src/models/workspace.rs).
3. Recarga YASB con `yasbc reload` si cambiaste las barras. Recarga GlazeWM
   con **Alt + Mayús + R** y prueba en cada monitor con una ventana en mosaico
   y otra maximizada de forma normal.

`Alt + F` activa la pantalla completa de GlazeWM. Para que esa acción intente
maximizar dentro del área de trabajo, cambia
`window_behavior.state_defaults.fullscreen.maximized` a `true`. Las apps con
su propia pantalla completa y las ventanas flotantes arrastradas manualmente
pueden cruzar el límite. Para devolver al mosaico una ventana flotante que
GlazeWM administra, enfócala y pulsa **Alt + T**. Los márgenes de GlazeWM delimitan el
mosaico. Un límite obligatorio para ventanas flotantes requiere control
adicional de su posición y tamaño.
