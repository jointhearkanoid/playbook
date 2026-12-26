<#
Revisa si un Playbook de ArkanoidOS se aplicó bien. Solo lee: no cambia nada en Windows.
Ejecútalo en la máquina virtual, como administrador y después de reiniciar.
Deja en el Escritorio un .zip con el resultado y los registros de AME Wizard.
#>
param([string]$Salida = [Environment]::GetFolderPath('Desktop'))
$lineas = New-Object Collections.Generic.List[string]
$fallos = 0
function Add-Linea([string]$texto, [string]$color = 'Gray') { $lineas.Add($texto); Write-Host $texto -ForegroundColor $color }
function Test-Punto([string]$nombre, [scriptblock]$prueba) {
    try { $r = & $prueba } catch { $r = "error: $($_.Exception.Message)" }
    if ($r -eq $true) { Add-Linea "[ OK  ] $nombre" Green }
    else { $script:fallos++; Add-Linea "[FALLA] $nombre$(if ($r) { " ($r)" })" Red }
}
function Add-Dato([string]$nombre, $valor) { Add-Linea "[DATO ] ${nombre}: $valor" }
function Get-Valor([string]$clave, [string]$valor) { (Get-ItemProperty $clave -Name $valor -ErrorAction SilentlyContinue).$valor }

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class LectorSonido {
    [DllImport("kernel32", CharSet = CharSet.Unicode)] static extern IntPtr LoadLibraryEx(string f, IntPtr z, uint m);
    [DllImport("kernel32", CharSet = CharSet.Unicode)] static extern IntPtr FindResourceEx(IntPtr h, string t, IntPtr i, ushort l);
    [DllImport("kernel32")] static extern uint SizeofResource(IntPtr h, IntPtr r);
    [DllImport("kernel32")] static extern IntPtr LoadResource(IntPtr h, IntPtr r);
    [DllImport("kernel32")] static extern IntPtr LockResource(IntPtr r);
    [DllImport("kernel32")] static extern bool FreeLibrary(IntPtr h);
    public static string Leer(string f) {
        IntPtr h = LoadLibraryEx(f, IntPtr.Zero, 2); if (h == IntPtr.Zero) return null;
        try {
            IntPtr r = FindResourceEx(h, "WAVE", (IntPtr)5080, 1033); if (r == IntPtr.Zero) return null;
            byte[] b = new byte[SizeofResource(h, r)]; Marshal.Copy(LockResource(LoadResource(h, r)), b, 0, b.Length);
            return Convert.ToBase64String(b);
        } finally { FreeLibrary(h); }
    }
}
'@

$cv = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$w = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion'
$hub = "$env:SystemDrive\ArkanoidOS Program Hub"
$build = [int](Get-Valor $cv CurrentBuildNumber)
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$modelo = [string](Get-Valor "$w\OEMInformation" Model)
Add-Linea "ArkanoidOS: comprobación del $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
Add-Dato 'Windows' "$(Get-Valor $cv ProductName), compilación $build.$(Get-Valor $cv UBR), $(Get-Valor $cv EditionID)"
Add-Dato 'Modelo' $modelo
if (-not $admin) { Add-Linea '[AVISO] Sin permisos de administrador algunos puntos fallarán.' Yellow }

Add-Linea "`r`nSonido de inicio" Cyan
$archivo = "$env:SystemRoot\SystemResources\imageres.dll.mun"
if (-not (Test-Path $archivo)) { $archivo = "$env:SystemRoot\System32\imageres.dll" }
Add-Dato 'Archivo de sonido' $archivo
Test-Punto 'El archivo de sonido es el que corresponde a esta versión' { ($archivo -like '*.mun') -eq ($build -ge 18362) }
Test-Punto 'Windows contiene el sonido de ArkanoidOS' {
    $wav = "$hub\SONIDO\Inicio.wav"
    if (-not (Test-Path $wav)) { return 'no se copió Inicio.wav al Program Hub' }
    [LectorSonido]::Leer($archivo) -ceq [Convert]::ToBase64String([IO.File]::ReadAllBytes($wav))
}
Test-Punto 'Hay copia del archivo original' { @(Get-ChildItem "$hub\SONIDO\original" -File -ErrorAction SilentlyContinue).Count -gt 0 }
Test-Punto 'El archivo sigue siendo de TrustedInstaller' {
    $dueño = (Get-Acl $archivo).Owner; if ($dueño -eq 'NT SERVICE\TrustedInstaller') { $true } else { $dueño }
}
Test-Punto 'El sonido de inicio está activado' {
    if ($build -ge 22000) { (Get-Valor "$w\EditionOverrides" UserSetting_DisableStartupSound) -eq 0 }
    else { (Get-Valor "$w\Authentication\LogonUI\BootAnimation" DisableStartupSound) -eq 0 }
}
Test-Punto 'El inicio rápido está desactivado' { (Get-Valor 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' HiberbootEnabled) -eq 0 }
$tarea = Get-ScheduledTask -TaskPath '\ArkanoidOS\' -TaskName 'Sonido de inicio' -ErrorAction SilentlyContinue
Test-Punto 'La tarea de reparación existe' { [bool]$tarea }
if ($tarea) {
    Add-Dato 'Cuenta de la tarea' $tarea.Principal.UserId
    $info = $tarea | Get-ScheduledTaskInfo
    # 267011 = aún no se ha ejecutado; 267009 = se está ejecutando
    if ($info.LastTaskResult -in 267011, 267009) { Add-Linea '[AVISO] La tarea aún no ha terminado. Espera tres minutos desde el arranque y repite.' Yellow }
    else { Test-Punto 'La tarea terminó bien' { if ($info.LastTaskResult -eq 0) { $true } else { "código $($info.LastTaskResult)" } } }
}

Add-Linea "`r`nWindows sigue sano" Cyan
foreach ($app in 'Microsoft.Windows.StartMenuExperienceHost', 'Microsoft.Windows.ShellExperienceHost', 'windows.immersivecontrolpanel') {
    if ($build -lt 18362 -and $app -like '*StartMenu*') { continue }   # no existe en 1809
    Test-Punto "Está $app" { [bool](Get-AppxPackage $app) }
}
Test-Punto 'Explorer está en marcha' { [bool](Get-Process explorer -ErrorAction SilentlyContinue) }
Test-Punto 'Hay sonido (servicio Audiosrv)' { (Get-Service Audiosrv).Status -eq 'Running' }

Add-Linea "`r`nRed" Cyan
$tarjetas = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue)
Test-Punto 'Windows ve el adaptador de red' { $tarjetas.Count -gt 0 }
$activas = @($tarjetas | Where-Object Status -eq 'Up')
if ($tarjetas) {
    Test-Punto 'El adaptador tiene señal' {
        if ($activas) { $true } else { "$(($tarjetas | ForEach-Object { "$($_.Name): $($_.Status)" }) -join ', '). En VMware, revisa VMware NAT Service en tu PC" }
    }
}
if ($activas) {
    $puerta = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Select-Object -First 1
    Test-Punto 'Tiene dirección IP y puerta de enlace' { [bool]$puerta }
    Test-Punto 'Resuelve nombres de Internet (DNS)' { [bool](Resolve-DnsName www.microsoft.com -Type A -DnsOnly -QuickTimeout -ErrorAction Stop) }
}
$servicios = @('Dhcp', 'Dnscache', 'netprofm', 'nsi')
if ($build -lt 22000) { $servicios += 'NlaSvc' }   # en Windows 11 puede estar parado
foreach ($s in $servicios) { Test-Punto "Servicio $s en marcha" { (Get-Service $s).Status -eq 'Running' } }

Add-Linea "`r`nArkanoidOS" Cyan
Test-Punto 'La información del sistema dice ArkanoidOS' { $modelo -like 'ArkanoidOS*' }
Test-Punto 'Existe el Menú Extendido' { (Test-Path 'Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\Z002XDV\shell') -and (Test-Path 'Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\Z004BBN\shell\Z007TLG') }
Test-Punto 'Están los iconos del Program Hub' { @(Get-ChildItem "$hub\ICONOS" -Filter *.ico -ErrorAction SilentlyContinue).Count -ge 6 }
Test-Punto 'Se descargó Patch My PC' { (Test-Path "$hub\PROGRAMAS\PatchMyPC.exe") -and (Get-Item "$hub\PROGRAMAS\PatchMyPC.exe").Length -gt 1MB }
Test-Punto 'Está el .NET que necesita Patch My PC' {
    $texto = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes("$hub\PROGRAMAS\PatchMyPC.exe"))
    if ($texto -notmatch '"name":\s*"Microsoft\.WindowsDesktop\.App",\s*"version":\s*"(\d+)\.') { return $true }
    $version = $Matches[1]
    if (Test-Path "$env:ProgramFiles\dotnet\shared\Microsoft.WindowsDesktop.App\$version.*") { $true } else { "falta .NET $version" }
}
$sobran = 'OutlookForWindows|SolitaireCollection|WhatsApp|LinkedIn|AdobeCreativeCloudExpress|WindowsAlarms'
Test-Punto 'No están las apps que se quitan (Outlook, Solitario, WhatsApp...)' {
    $quedan = @(Get-AppxPackage | Where-Object Name -match $sobran | ForEach-Object Name)
    if ($quedan) { "quedan: $($quedan -join ', ')" } else { $true }
}
if ($build -ge 26100 -and (Get-Valor 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer' ConfigureStartPins) -eq 1) {
    Test-Punto 'El menú Inicio no tiene anclajes de esas apps' {
        $copia = Join-Path $env:TEMP "arkanoidos-inicio-$PID.json"
        try { Export-StartLayout -Path $copia; $texto = Get-Content $copia -Raw } finally { Remove-Item $copia -Force -ErrorAction SilentlyContinue }
        $quedan = @([regex]::Matches($texto, $sobran, 'IgnoreCase') | ForEach-Object Value | Select-Object -Unique)
        if ($quedan) { "quedan: $($quedan -join ', ')" } else { $true }
    }
}
Test-Punto 'El archivo hosts tiene el bloque de ArkanoidOS' { (Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" -Raw) -match '>>> ArkanoidOS' }
Test-Punto 'La telemetría está desactivada' { (Get-Valor 'HKLM:\SYSTEM\CurrentControlSet\Services\DiagTrack' Start) -in $null, 4 }

Add-Linea "`r`nSegún las opciones que elegiste" Cyan
$wu = Get-Valor 'HKLM:\SYSTEM\CurrentControlSet\Services\wuauserv' Start
Add-Dato 'Windows Update' $(if ($wu -eq 4) { 'desactivado' } else { 'activo' })
Add-Dato 'Versión fijada' (Get-Valor 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' TargetReleaseVersionInfo)
Add-Dato 'Edge' $(if (Test-Path "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe") { 'instalado' } else { 'no está' })
Add-Dato 'OneDrive' $(if (Test-Path "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe") { 'instalado' } else { 'no está' })
if ($build -ge 26100) {
    $bloqueo = Get-Valor "$cv\Image File Execution Options\CompatTelRunner.exe" Debugger
    Add-Dato 'Limpieza profunda' $(if ($bloqueo) { 'aplicada' } else { 'no se eligió' })
    if ($bloqueo) {
        Test-Punto 'El censo del equipo no se ejecuta' { -not (Get-ScheduledTask -TaskPath '\Microsoft\Windows\Device Information\' -ErrorAction SilentlyContinue | Where-Object State -ne 'Disabled') }
        Test-Punto 'No existe el servicio de telemetría' { -not (Get-Service DiagTrack -ErrorAction SilentlyContinue) }
        $quedan = @('CompatTelRunner.exe', 'DeviceCensus.exe', 'diagtrack.dll', 'appraiser.dll', 'RDXService.dll' | Where-Object { Test-Path "$env:SystemRoot\System32\$_" })
        Add-Dato 'Archivos de telemetría' $(if ($quedan) { "quedan (normal tras sfc /scannow): $($quedan -join ', ')" } else { 'borrados' })
        $pendiente = Get-ScheduledTask -TaskPath '\ArkanoidOS\' -TaskName 'Limpieza profunda' -ErrorAction SilentlyContinue
        Add-Dato 'Compactación del almacén' $(if ($pendiente) { 'pendiente: empieza diez minutos después de arrancar' } else { 'terminada' })
    }
}
Add-Dato 'Plan de energía' ((powercfg.exe /getactivescheme) -join ' ')

Add-Linea "`r`nResultado: $(if ($fallos) { "$fallos punto(s) fallaron" } else { 'todo bien' })" $(if ($fallos) { 'Red' } else { 'Green' })
$carpeta = Join-Path $env:TEMP ('arkanoidos-' + [guid]::NewGuid())
New-Item -ItemType Directory $carpeta | Out-Null
[IO.File]::WriteAllLines("$carpeta\resultado.txt", $lineas, (New-Object Text.UTF8Encoding($true)))
if (Test-Path "$env:ProgramData\AME\Logs") { Copy-Item "$env:ProgramData\AME\Logs" "$carpeta\AME" -Recurse -ErrorAction SilentlyContinue }
$zip = Join-Path $Salida "ArkanoidOS-prueba-$build-$(Get-Date -Format 'yyyyMMdd-HHmm').zip"
Compress-Archive "$carpeta\*" $zip -Force
Remove-Item $carpeta -Recurse -Force
Write-Host "Guardado en $zip"
exit [int]($fallos -gt 0)
