# GlazeWM

[config.yaml](config.yaml) controla la disposición de ventanas. YASB se inicia
por separado. La regla `ignore` para `yasb` permite que el marco y los paneles
conserven su posición.

| Combinación | Acción |
| --- | --- |
| Alt + H/J/K/L o flechas | Enfocar una ventana. Con Mayús, moverla. |
| Alt + 1…9 | Ir a un escritorio. Con Mayús, enviar la ventana y seguirla. |
| Alt + A / S / D | Escritorio anterior, siguiente o más reciente. |
| Alt + R | Redimensionar con flechas o H/J/K/L. Enter o Esc para salir. |
| Alt + F / M | Pantalla completa o minimizar. |
| Alt + Mayús + Espacio | Alternar ventana flotante. |
| Alt + Mayús + R | Recargar la configuración. |
| Alt + Mayús + P | Pausar o reactivar GlazeWM. |

La lista `workspaces` usa nombres entre comillas con el formato `- name: '1'`.
Al añadir o quitar escritorios, actualiza sus atajos en `keybindings`.
El [catálogo de YASB](../yasb/services/WorkspaceCatalog.qml) consulta esa lista
cada cinco segundos y la combina con los escritorios que GlazeWM tiene abiertos.

Los bordes en `window_effects` usan el rosa inicial y el contorno de
[Caelestia.qml](../yasb/settings/Caelestia.qml). GlazeWM lee colores literales.
El selector de acento de YASB cambia los paneles, sin reescribir el YAML.
Para personalizar también los bordes, edita los dos archivos y recarga GlazeWM.
