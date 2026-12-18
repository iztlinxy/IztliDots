# Instalar YACS en Windows 11 x64

Lleva el archivo `YACS-Setup-v<versión>-x64.exe` a la PC de destino. El EXE
incluye los dots. Para instalar desde ese archivo basta con Windows 11 x64 y
acceso a Internet si faltan dependencias. Git, Python y PowerShell adicional
solo serían necesarios para tareas de desarrollo.

## Primera instalación

1. Abre el EXE con tu cuenta habitual. Es una compilación local sin firma
   digital. Comprueba el origen y la suma SHA-256 antes de ejecutarla.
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

## Retirar YACS

Cierra YASB y GlazeWM. Abre `shell:Programs` y `shell:startup` desde
**Win + R** y quita los accesos de YACS que apunten a esta instalación.
Guarda tus modificaciones antes de retirar la carpeta que elegiste.
Puedes conservar las aplicaciones auxiliares o desinstalarlas desde
**Configuración → Aplicaciones** si ya no las usas.

## Construir y verificar

En Windows, con Git y PowerShell desde la raíz del repositorio, ejecuta

```powershell
.\Scripts\Build-Installer.ps1 -Test
```

El script usa el compilador de .NET Framework de Windows. Toma los archivos
del escritorio registrados en Git y su contenido actual en disco. Los nuevos
módulos deben estar registrados antes de compilar. En `dist\` genera el
instalador, el ZIP y sus sumas SHA-256. Distribuye el EXE y su suma. Los archivos
`TestSetup.exe`, `preview.png` y `BuildInfo.cs` son auxiliares de desarrollo.

Para simular la detección sin instalar ni descargar, usa PowerShell

```powershell
$version = (.\Scripts\Get-DotfilesVersion.ps1).Version
$exe = ".\dist\YACS-Setup-v$version-x64.exe"
Get-FileHash -Algorithm SHA256 -LiteralPath $exe
Get-Content -LiteralPath "$exe.sha256"
& $exe -WhatIf 2>&1 | Out-Host
$LASTEXITCODE
```

El código 0 indica que la comprobación local terminó bien. La simulación
comprueba el destino predeterminado. Para probar las descargas reales por
separado, ejecuta `.\dist\TestSetup.exe --downloads`. Comprueba ambos MSI y
elimina las copias temporales sin ejecutarlos.

Antes de distribuir públicamente, prueba en una máquina limpia el consentimiento
de Windows Installer, los dos asistentes, el primer arranque y el inicio de sesión.

## Publicar una versión

Cambia `version` en `version.json` y, si quieres escribir las notas, incluye
`docs/releases/v<versión>.md` en el mismo cambio. Al llegar a `main`, el
[flujo de publicación](../.github/workflows/release.yml) ejecuta las pruebas,
compila el instalador y crea la etiqueta y la publicación con el EXE, el ZIP
y sus dos sumas. Sin archivo de notas, GitHub genera el resumen de cambios.

Las versiones con sufijo `-beta.N` se marcan como preliminares. El flujo omite
versiones ya publicadas o en borrador y se detiene ante una etiqueta suelta.
Para reintentar una compilación fallida, usa **Actions → Publicar YACS → Run workflow**
en `main` tras corregir el problema.
