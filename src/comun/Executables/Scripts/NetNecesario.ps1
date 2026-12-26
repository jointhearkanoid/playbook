# Instala el .NET que necesita un programa. Lo lee del propio programa: Patch My PC cambia de versión de .NET con el tiempo.
param(
    [string]$Programa = "$env:SystemDrive\ArkanoidOS Program Hub\PROGRAMAS\PatchMyPC.exe",
    [string]$Raiz = "$(if ($env:ProgramW6432) { $env:ProgramW6432 } else { $env:ProgramFiles })\dotnet\shared\Microsoft.WindowsDesktop.App",
    [switch]$SoloDescargar   # para pruebas
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$texto = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($Programa))
$m = [regex]::Match($texto, '"name":\s*"Microsoft\.WindowsDesktop\.App",\s*"version":\s*"(\d+)\.(\d+)\.(\d+)')
$texto = $null
if (-not $m.Success) { Write-Host 'El programa no pide .NET'; exit 0 }
$pide = [version]"$($m.Groups[1].Value).$($m.Groups[2].Value).$($m.Groups[3].Value)"
$hay = Get-ChildItem $Raiz -Directory -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -match '^\d+\.\d+\.\d+$' -and ([version]$_.Name).Major -eq $pide.Major -and [version]$_.Name -ge $pide
}
if ($hay) { Write-Host ".NET $($pide.Major) ya está instalado"; exit 0 }

$instalador = Join-Path $env:TEMP "arkanoidos-dotnet-$($pide.Major).exe"
$url = "https://aka.ms/dotnet/$($pide.Major).$($pide.Minor)/windowsdesktop-runtime-win-x64.exe"
foreach ($intento in 1..3) {
    try { Invoke-WebRequest $url -OutFile $instalador -UseBasicParsing; break }
    catch { if ($intento -eq 3) { Write-Host "No se pudo descargar .NET: $($_.Exception.Message)"; exit 1 }; Start-Sleep 5 }
}
try {
    $firma = Get-AuthenticodeSignature $instalador
    if ($firma.Status -ne 'Valid' -or $firma.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation') { Write-Host "La firma de .NET no es válida: $($firma.Status)"; exit 1 }
    if ($SoloDescargar) { Write-Host "Descargado y firmado: $url"; exit 0 }
    $codigo = (Start-Process $instalador '/install /quiet /norestart' -Wait -PassThru).ExitCode
    # 3010 y 1641: instalado, falta reiniciar. 1638: ya hay una versión más nueva
    if ($codigo -notin 0, 3010, 1641, 1638) { Write-Host "El instalador de .NET terminó con el código $codigo"; exit 1 }
    Write-Host ".NET $($pide.Major) instalado"
} finally { Remove-Item $instalador -Force -ErrorAction SilentlyContinue }
exit 0
