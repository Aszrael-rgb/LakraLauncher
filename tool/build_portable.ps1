# Genera dist\LakraLauncher-Portable-x64.exe: un solo archivo con la app, el
# backend del catalogo y las DLL de Visual C++.
#
#   powershell -ExecutionPolicy Bypass -File tool\build_portable.ps1 -Version 1.0.4
#
# Requiere Flutter, Visual Studio Build Tools (C++), Python con
# backend\requirements.txt y .NET Framework 4 (incluido en Windows 10/11).
param([string]$Version)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root

if (-not $Version) {
    if ((Get-Content pubspec.yaml -Raw) -notmatch '(?m)^version:\s*(\d+\.\d+\.\d+)') {
        throw 'No se pudo leer la version de pubspec.yaml'
    }
    $Version = $Matches[1]
}

function Assert-LastExit([string]$step) {
    if ($LASTEXITCODE -ne 0) { throw "$step fallo con codigo $LASTEXITCODE" }
}

$release = Join-Path $root 'build\windows\x64\runner\Release'
$work = Join-Path $root 'build\portable'
$stage = Join-Path $work 'stage'
$dist = Join-Path $root 'dist'

# Se parte de cero para no empaquetar restos de compilaciones anteriores.
foreach ($directory in $release, $work) {
    if (Test-Path -LiteralPath $directory) { Remove-Item -LiteralPath $directory -Recurse -Force }
}
New-Item -ItemType Directory -Force $stage, $dist | Out-Null

flutter build windows --release "--build-name=$Version" "--dart-define=APP_VERSION=$Version"
Assert-LastExit 'flutter build'

python -m PyInstaller --clean --noconfirm --log-level WARN `
    --distpath "$work\backend-dist" --workpath "$work\backend-work" `
    backend\packaging\corner-catalog-api.spec
Assert-LastExit 'PyInstaller'

Copy-Item -Path "$release\*" -Destination $stage -Recurse -Force
Copy-Item -LiteralPath "$work\backend-dist\corner-catalog-api.exe" -Destination $stage -Force

# DLL de Visual C++, para equipos que no tengan el redistribuible instalado.
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products * -property installationPath
$crt = Get-ChildItem -Path "$vs\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory |
    Sort-Object FullName | Select-Object -Last 1
if (-not $crt) { throw 'No se encontraron las DLL de Visual C++' }
Copy-Item -Path "$($crt.FullName)\*.dll" -Destination $stage -Force

Add-Type -AssemblyName System.IO.Compression.FileSystem
$payload = Join-Path $work 'payload.zip'
[IO.Compression.ZipFile]::CreateFromDirectory($stage, $payload, 'Optimal', $false)
$payloadHash = Join-Path $work 'payload.sha256'
(Get-FileHash -LiteralPath $payload -Algorithm SHA256).Hash | Set-Content -LiteralPath $payloadHash -Encoding ascii

$assemblyInfo = Join-Path $work 'AssemblyInfo.cs'
@"
using System.Reflection;
[assembly: AssemblyTitle("Lakra Launcher")]
[assembly: AssemblyProduct("LakraLauncher")]
[assembly: AssemblyVersion("$Version.0")]
[assembly: AssemblyFileVersion("$Version.0")]
"@ | Set-Content -LiteralPath $assemblyInfo -Encoding utf8

$output = Join-Path $dist 'LakraLauncher-Portable-x64.exe'
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /codepage:65001 /target:winexe /platform:x64 /optimize+ `
    "/out:$output" `
    "/win32icon:windows\runner\resources\app_icon.ico" `
    "/win32manifest:windows\runner\runner.exe.manifest" `
    "/resource:$payload,payload.zip" `
    "/resource:$payloadHash,payload.sha256" `
    /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll /r:System.Windows.Forms.dll `
    tool\portable\LakraPortable.cs $assemblyInfo
Assert-LastExit 'csc'

$hash = (Get-FileHash -LiteralPath $output -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  LakraLauncher-Portable-x64.exe" |
    Set-Content -LiteralPath "$dist\LakraLauncher-Portable-x64.sha256" -Encoding ascii
Write-Host "Listo: $output (version $Version)"
