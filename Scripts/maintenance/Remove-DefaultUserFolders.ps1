#Requires -Version 5.1
<#
.SYNOPSIS

.EXAMPLE
.\Remove-DefaultUserFolders.ps1
Solicita confirmacion antes de eliminar cada carpeta existente.
.EXAMPLE
.\Remove-DefaultUserFolders.ps1 -PreventRecreation

Elimina las carpetas y crea archivos de bloqueo, previa confirmacion.
Tambien bloquea las rutas donde las carpetas ya no existen.
#>
[CmdletBinding()]
param(
    [switch]$PreventRecreation
)

if ($env:OS -ne 'Windows_NT') {
    throw 'Este script solo se puede ejecutar en Windows.'
}

$profilePath = [Environment]::GetFolderPath('UserProfile')
if ([string]::IsNullOrWhiteSpace($profilePath) -or -not (Test-Path -LiteralPath $profilePath -PathType Container)) {
    throw 'No se pudo encontrar el perfil del usuario actual.'
}

# Windows traduce los nombres visibles, no estos nombres en el disco.
$folderNames = @('Saved Games', 'Contacts', 'Searches', 'Favorites', 'OneDrive', 'Links')

Write-Warning 'La eliminacion es permanente y no utiliza la Papelera de reciclaje.'
Write-Warning 'OneDrive: los borrados pueden sincronizarse con la nube y otros dispositivos. Desvincula este equipo antes de borrar su carpeta si deseas conservar los archivos en la nube.'
if ($PreventRecreation) {
    Write-Warning 'El bloqueo puede provocar errores en juegos, OneDrive y otras aplicaciones. Para revertirlo, elimina los archivos de bloqueo con Remove-Item -LiteralPath <ruta> -Force.'
}

foreach ($folderName in $folderNames) {
    $path = Join-Path -Path $profilePath -ChildPath $folderName

    try {
        $exists = Test-Path -LiteralPath $path -ErrorAction Stop
        if ($exists) {
            $folder = Get-Item -LiteralPath $path -Force -ErrorAction Stop
            if (-not $folder.PSIsContainer) {
                Write-Warning "Se conserva el archivo existente (puede ser un bloqueo anterior): $path"
                continue
            }

            if (($folder.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                Write-Warning "Se omite un enlace, union o punto de reanalisis por seguridad: $path"
                continue
            }
        }
        elseif (-not $PreventRecreation) {
            Write-Verbose "No existe: $path"
            continue
        }

        $action = 'Eliminar permanentemente la carpeta y todo su contenido'
        if ($PreventRecreation) {
            $action = 'Crear un archivo de bloqueo oculto y de solo lectura'
            if ($exists) {
                $action = 'Eliminar permanentemente la carpeta y todo su contenido y crear un archivo de bloqueo'
            }
        }

        if ($PSCmdlet.ShouldContinue("${action}: $path", 'Confirmar operacion')) {
            if ($exists) {
                Remove-Item -LiteralPath $path -Recurse -Force -Confirm:$false -ErrorAction Stop
                Write-Output "Carpeta eliminada: $path"
            }

            if ($PreventRecreation) {
                # CreateNew evita sobrescribir un archivo creado por otro proceso.
                $stream = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
                $stream.Dispose()
                [IO.File]::SetAttributes($path, ([IO.FileAttributes]::Hidden -bor [IO.FileAttributes]::ReadOnly))
                Write-Output "Archivo de bloqueo creado: $path"
            }
        }
    }
    catch {
        Write-Error -Message "No se pudo procesar '${path}': $($_.Exception.Message)" -ErrorAction Continue
    }
}
