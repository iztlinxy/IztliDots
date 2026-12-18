[YACS](../../README.md#español) · [English](../en/installation.md) · [Paneles](yasb.md) · [Ventanas y atajos](glazewm.md) · [Desarrollo](development.md)

# Instalar YACS en Windows 11 x64

## Verificar el instalador

En [GitHub Releases](https://github.com/iztlinxy/IztliDots/releases/latest), guarda
el EXE y su archivo `.sha256` en la misma carpeta. El EXE incluye los dots.
Abre PowerShell en esa carpeta y ajusta el nombre a la versión descargada.

```powershell
$exe = '.\YACS-Setup-v0.1.1-x64.exe'
$expected = ((Get-Content -LiteralPath "$exe.sha256" -Raw).Trim() -split '\s+')[0]
(Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -eq $expected
```

Si devuelve `False`, detente y comprueba que ambos archivos sean de la misma
versión. La suma comprueba la integridad del archivo. El instalador aún no
tiene firma digital.

## Primera instalación

1. Abre el EXE con tu cuenta habitual. Necesitas Internet si faltan dependencias.
2. Elige una **carpeta nueva**. La ruta predeterminada es
   `%LOCALAPPDATA%\YACS`. El botón **Elegir** añade la subcarpeta `YACS` a la
   ubicación seleccionada. Un destino o acceso directo existente detiene la instalación.
3. Si quieres que YACS se abra al iniciar sesión, marca esa opción. Evita
   activar además el inicio automático independiente de YASB o GlazeWM.
4. Pulsa **Instalar YACS**. Si falta una aplicación, completa su asistente con
   la ubicación predeterminada. Windows puede solicitar permisos de administrador.
   Si cancelas, las dependencias ya instaladas permanecen en el equipo.
5. Cierra las instancias de YASB y GlazeWM que se hayan abierto por separado.
   Pulsa **Abrir YACS** o usa **Inicio → YACS**. Comprueba el marco,
   **Alt + B** para el panel superior y **Alt + 2** para cambiar de escritorio.

El lanzador configura `YASB_CONFIG_HOME`, `GLAZEWM_CONFIG_PATH` y `PATH` para
sus procesos. Las variables de usuario se conservan. Las preferencias siguen
en `%LOCALAPPDATA%\YASB\data\IztliDots`. Para usar los dots desde un clon de
desarrollo sigue disponible `Scripts\Set-DotfilesEnvironment.ps1`, que sí cambia
las variables de usuario. No hace falta ejecutarlo para el instalador.

## Componentes

- [YASB 3 Dev](https://github.com/amnweb/yasb/releases/tag/dev) con QML.
  El instalador requiere una publicación de la rama 3 y valida el SHA-256
  del MSI x64 contra los metadatos de GitHub. El canal Dev cambia con el tiempo.
  Si tienes YASB 2, el asistente se detiene para que puedas conservar tus ajustes
  antes de migrar.
- [GlazeWM 3.10.1](https://github.com/glzr-io/glazewm/releases/tag/v3.10.1)
  independiente, con SHA-256 fijado en el código. Se reutiliza una instalación
  compatible de la rama 3 a partir de esa versión.
- OBS, sensores de hardware y fondos personales son opcionales y quedan fuera del paquete.

## Instalación manual desde GitHub o ZIP

Clona el repositorio según la [guía rápida](../../README.md#español) o extrae
`YACS-v…zip` en una carpeta permanente. Instala las dos aplicaciones indicadas
arriba. Si ya usas variables de configuración personalizadas, guarda sus
valores antes de cambiarlos. Cierra ambas aplicaciones y abre PowerShell en
la carpeta que contiene `yasb`, `glazewm` y `Scripts`. Si ya ejecutaste el bloque
del README, omite estos comandos.

```powershell
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot . -WhatIf
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot .
yasbc --config
yasbc start
glazewm start
```

`-WhatIf` muestra las rutas sin guardarlas. El segundo comando las aplica a tu
cuenta y a la terminal actual. `yasbc --config` debe señalar la carpeta `yasb`
de esta copia. Para iniciar el escritorio en otra sesión, ejecuta los dos
comandos de arranque desde una terminal nueva. El método manual no crea accesos directos.

## Problemas frecuentes

| Síntoma | Qué revisar |
| --- | --- |
| El asistente detecta una carpeta o un acceso existente | Elige una carpeta nueva y comprueba el destino de los accesos antes de retirarlos. |
| Falta una aplicación tras instalarla | Revisa la ruta predeterminada o el `PATH`, reinicia si Windows lo pide y vuelve a abrir el asistente. |
| No aparece el panel | Cierra instancias abiertas por separado. Vuelve a abrir YACS y consulta `yasbc log`. |
| No cambia el escritorio | Comprueba `glazewm query monitors` y recarga con **Alt + Mayús + R**. |

## Retirar YACS

**Instalación manual.** Restaura los valores anteriores de `YASB_CONFIG_HOME` y
`GLAZEWM_CONFIG_PATH` en las variables de usuario de Windows. Si no existían, quita
solo las que apuntan a esta copia. Cierra las aplicaciones antes de mover los dots.

**Instalación con asistente.**

Cierra YASB y GlazeWM. Abre `shell:Programs` y `shell:startup` desde
**Win + R** y quita los accesos de YACS que apunten a esta instalación.
Guarda tus modificaciones antes de retirar la carpeta que elegiste.
Puedes conservar las aplicaciones auxiliares o desinstalarlas desde
**Configuración → Aplicaciones** si ya no las usas.
