[YACS](../../README.md#español) · [English](../en/development.md) · [Instalación](installation.md) · [Paneles](yasb.md) · [Ventanas y atajos](glazewm.md)

# Desarrollo y publicaciones

## Estructura del proyecto

| Ruta | Responsabilidad |
| --- | --- |
| [yasb](../../yasb/) | Marco, widgets, servicios y preferencias. Consulta la [arquitectura QML](yasb.md#arquitectura). |
| [glazewm](../../glazewm/) | Mosaico, reglas, atajos, márgenes y escritorios. Consulta [GlazeWM](glazewm.md). |
| [Scripts](../../Scripts/) | Configuración manual, consulta de versión y compilación. |
| [installer/src](../../installer/src/) | `Window.cs` crea el asistente. `Dependencies.cs` comprueba e instala dependencias. `Setup.cs` extrae los archivos, crea accesos e inicia el escritorio. `app.manifest` define el contexto de ejecución y DPI. |
| [installer/tests](../../installer/tests/) | Pruebas de extracción, integridad, accesos, rutas y reversión del instalador. |
| [tests](../../tests/) | Pruebas del escritorio y de la versión. |
| [docs](../) | Guías en [español](installation.md) e [inglés](../en/installation.md), capturas, notas y [licencias](../licenses/notices.md). |
| [.github/workflows](../../.github/workflows/) | Publicación en GitHub Releases. |

## Verificar una copia

Ejecuta estos comandos desde la raíz del repositorio. Las pruebas del
escritorio usan Python, PySide6, PyYAML y los módulos QML de YASB 3. Si lo
instalaste en otra ruta, define `YASB_INSTALL_DIR` con la carpeta que contiene
`core`. La ruta predeterminada es `C:\Program Files\YASB`.

```powershell
python -m pip install -r tests/requirements.txt
python -B tests/test_desktop.py -v
.\tests\test_version.ps1
.\Scripts\Get-DotfilesVersion.ps1
```

Las pruebas verifican el marco, los atajos, la paleta, el lanzador, las preferencias
en memoria y el análisis de QML. Ejecuta `yasbc reload` para comprobar visualmente
cambios en YASB y **Alt + Mayús + R** para recargar GlazeWM.

[version.json](../../version.json) identifica la copia local sin consultar la red.
Acepta tres números sin ceros iniciales, como `0.1.0`, y el sufijo opcional
`-beta.1`. El prefijo `v` solo aparece en la etiqueta y los nombres de distribución.
Para consultar otra copia usa `.\Scripts\Get-DotfilesVersion.ps1 -ConfigRoot 'D:\Mis dots'`.

## Construir y verificar

En Windows, con Git y PowerShell desde la raíz del repositorio, ejecuta

```powershell
.\Scripts\Build-Installer.ps1 -Test
```

El script usa el compilador de .NET Framework de Windows. Empaqueta los archivos
de ejecución y las licencias registrados en Git con su contenido actual en disco.
Excluye los archivos `.env` y sus variantes, registros y herramientas de desarrollo. Los nuevos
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
[flujo de publicación](../../.github/workflows/release.yml) ejecuta las pruebas,
compila el instalador y crea la etiqueta y la publicación con el EXE, el ZIP
y sus dos sumas. Sin archivo de notas, GitHub genera el resumen de cambios.

Las versiones con sufijo `-beta.N` se marcan como preliminares. El flujo omite
versiones ya publicadas o en borrador y se detiene ante una etiqueta suelta.
Para reintentar una compilación fallida, usa **Actions → Publicar YACS → Run workflow**
en `main` tras corregir el problema.
