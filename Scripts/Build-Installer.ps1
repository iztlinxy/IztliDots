#Requires -Version 5.1
<#
.SYNOPSIS
Construye el instalador de YACS para Windows 11 x64 desde el repositorio.
.PARAMETER Test
Ejecuta las pruebas de instalacion en una carpeta temporal aislada.
#>
[CmdletBinding()]
param([switch]$Test)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'installer\src'
$version = (& "$PSScriptRoot\Get-DotfilesVersion.ps1").Version
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$out = Join-Path $root 'dist'
[void][IO.Directory]::CreateDirectory($out)
$zip = Join-Path $out "YACS-v$version.zip"
$setup = Join-Path $out "YACS-Setup-v$version-x64.exe"

# Only tracked runtime files. Never include local .env, logs, or maintenance tools.
$tracked = git -C $root ls-files -- yasb glazewm/config.yaml version.json Scripts LICENSE docs/licenses
if ($LASTEXITCODE -ne 0) { throw 'Se necesita un repositorio Git.' }
$requiredFiles = @(
    'version.json', 'Scripts/Get-DotfilesVersion.ps1', 'Scripts/Set-DotfilesEnvironment.ps1',
    'glazewm/config.yaml', 'yasb/config.yaml', 'yasb/settings/Desktop.qml',
    'yasb/settings/Typography.qml', 'yasb/settings/Symbols.qml',
    'yasb/fonts/GoogleSansFlex/GoogleSansFlex.ttf', 'yasb/fonts/GoogleSansFlex/OFL.txt',
    'yasb/fonts/GoogleSansFlex/TRADEMARKS.md', 'yasb/fonts/Rubik.ttf', 'yasb/fonts/Rubik-OFL.txt',
    'yasb/fonts/CaskaydiaCoveNerdFont-Regular.ttf', 'yasb/fonts/CaskaydiaCove-OFL.txt',
    'yasb/fonts/NerdFonts-LICENSE.txt', 'yasb/fonts/MaterialSymbolsRounded.ttf',
    'yasb/fonts/MaterialSymbolsRounded-LICENSE.txt',
    'LICENSE', 'docs/licenses/GPL-3.0.txt', 'docs/licenses/notices.md'
)
$files = @($tracked | Where-Object {
    if ($_ -match '(^|/)\.env($|\.)') { return $false }
    $_ -cin $requiredFiles -or
    $_ -cmatch '^yasb/(components|layouts|modules|services|settings|themes|widgets)/(.+\.(qml|js|svg)|(.+/)?qmldir)$' -or
    $_ -cmatch '^yasb/services/[^/]+\.ps1$'
})
foreach ($required in $requiredFiles) {
    if ($required -cnotin $files) { throw "Falta $required" }
}

Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$stream = [IO.File]::Open($zip, [IO.FileMode]::Create)
try {
    $archive = [IO.Compression.ZipArchive]::new($stream, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($name in $files) {
            $path = Join-Path $root $name
            if ((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "No se admiten enlaces en el paquete: $name"
            }
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $path, $name)
        }
    } finally { $archive.Dispose() }
} finally { $stream.Dispose() }

$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
$metadata = Join-Path $out 'BuildInfo.cs'
@"
[assembly: System.Reflection.AssemblyProduct("YACS")]
[assembly: System.Reflection.AssemblyInformationalVersion("$version")]
[assembly: System.Reflection.AssemblyTitle("YACS Setup")]
internal static class BuildInfo {
    public const string Version = "$version";
    public const string Hash = "$hash";
}
"@ | Set-Content -LiteralPath $metadata -Encoding UTF8
$common = @('/nologo','/platform:x64','/optimize+','/codepage:65001',
    '/r:System.IO.Compression.dll','/r:System.IO.Compression.FileSystem.dll',
    '/r:System.Web.Extensions.dll','/r:System.Windows.Forms.dll','/r:System.Drawing.dll',
    "/resource:$zip,dots.zip", $metadata, "$source\Setup.cs", "$source\Window.cs",
    "$source\Dependencies.cs", "$source\DependencyInstaller.cs", "$source\Launcher.cs", "$source\Deployment.cs", "$source\Diagnostics.cs")
& $csc /target:winexe "/out:$setup" "/win32manifest:$source\app.manifest" @common
if ($LASTEXITCODE -ne 0) { throw 'No se pudo compilar YACS Setup.' }
foreach ($artifact in $zip, $setup) {
    $digest = (Get-FileHash -LiteralPath $artifact -Algorithm SHA256).Hash
    "$digest  $([IO.Path]::GetFileName($artifact))" | Set-Content -LiteralPath "$artifact.sha256" -Encoding ASCII
}

if ($Test) {
    $runner = Join-Path $out 'TestSetup.exe'
    & $csc /target:exe /main:TestSetup "/out:$runner" @common "$root\installer\tests\TestSetup.cs"
    if ($LASTEXITCODE -ne 0) { throw 'Error al compilar las pruebas.' }
    & $runner $setup
    if ($LASTEXITCODE -ne 0) { throw 'Fallaron las pruebas del instalador.' }
}
Write-Output $setup

