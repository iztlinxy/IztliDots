# Tareas de YACS

Trabajamos en una tarea a la vez. Al terminar cada una, esperamos la indicación
de continuar antes de empezar la siguiente.

## Actualizaciones e instalación de los dots

- [x] **01. Identificar la versión local.** Leer y validar la versión de una copia de YACS sin depender de Git, de Internet ni de una sesión de escritorio.
- [x] **02. Preparar el paquete de instalación.** El [instalador](instalador.md) incluye un ZIP versionado, `version.json` y verificación SHA-256. Las pruebas comprueban la extracción y excluyen archivos personales y scripts de mantenimiento.
- [x] **03. Automatizar las publicaciones.** [GitHub Actions](../.github/workflows/release.yml) valida la versión en `main`, ejecuta pruebas y publica la etiqueta, las notas y los archivos en GitHub Releases. Las versiones beta se marcan como preliminares.
- [x] **04. Instalar los dots en Windows.** Asistente x64 con detección y descarga de dependencias, carpeta nueva, simulación `-WhatIf` y lanzador con rutas aisladas. La prueba en Windows limpio queda en la tarea 09.
- [ ] **05. Detectar actualizaciones.** Comparar versiones por componentes, consultar el canal elegido y manejar errores de red. Probar que `0.10.0` sea posterior a `0.9.0`.
- [ ] **06. Preparar la recuperación.** Respaldar archivos y rutas antes de cambiarlos. Probar la restauración sin perder preferencias, fondos ni cambios locales.
- [ ] **07. Aplicar una actualización.** Validar la descarga, distinguir una instalación desde ZIP de un clon de Git, recargar el escritorio y restaurar el respaldo si falla la actualización.
- [ ] **08. Integrar Settings → Updates.** Mostrar versión, novedades y progreso. Permitir buscar actualizaciones, configurar avisos y confirmar la instalación.
- [ ] **09. Validar el ciclo completo.** Probar instalación limpia, actualización entre dos versiones y recuperación ante fallos. Documentar el proceso para usuarios y mantenedores.

## Marco del escritorio

- [ ] **10. Verificar el espacio reservado.** Probar mosaico, maximización y pantalla completa en varios monitores y escalas sin duplicar márgenes.
- [ ] **11. Integrar Settings → Panels.** Permitir ajustar los bordes y márgenes, guardar las preferencias y restaurar los valores iniciales.

## 01 · Consultar la versión local

Cada copia contiene un [version.json](../version.json) en la raíz. El campo
`version` usa tres números sin ceros iniciales, por ejemplo `0.1.0`. Para una
beta se añade un sufijo como `-beta.1`. El canal se deduce de ese sufijo.
El prefijo `v` se reserva para los tags de Git. La versión local puede existir
antes de que se publique el paquete.

Desde la raíz de la copia que quieres consultar, ejecuta en PowerShell

```powershell
.\Scripts\Get-DotfilesVersion.ps1
.\Scripts\Get-DotfilesVersion.ps1 -ConfigRoot 'D:\Mis dots'
```

El primer comando lee la copia que contiene el script. El segundo consulta
otra carpeta. Si falta el archivo o la versión es inválida, la consulta falla
sin modificar los dots.

Para verificar la lectura de versiones estables y beta y el rechazo de
manifiestos inválidos, ejecuta `.\tests\test_version.ps1`.
