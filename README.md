# IztliDots

Para configurar las rutas de YASB y GlazeWM, ejecuta en PowerShell:

```powershell
.\Scripts\Set-DotfilesEnvironment.ps1
```

Introduce la carpeta que contiene `yasb` y `glazewm`. Pulsa Enter para usar
la carpeta de este repositorio. Ambas deben contener su archivo `config.yaml`.
El script guarda las variables para tu usuario y la sesion actual de PowerShell.

Tambien puedes indicar la carpeta directamente o revisar los cambios sin aplicarlos:

```powershell
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot 'D:\Mis dotfiles' -WhatIf
.\Scripts\Set-DotfilesEnvironment.ps1 -ConfigRoot 'D:\Mis dotfiles'
```

- `YASB_CONFIG_HOME`: carpeta `yasb`.
- `GLAZEWM_CONFIG_PATH`: archivo `glazewm\config.yaml`.

Reinicia ambas aplicaciones desde esa terminal o desde una terminal nueva para
que reciban las rutas. Las aplicaciones ya abiertas conservan sus variables anteriores.

Referencias: [YASB](https://docs.yasb.dev/preview/types/type-environment) y
[GlazeWM](https://github.com/glzr-io/glazewm#config-documentation).
