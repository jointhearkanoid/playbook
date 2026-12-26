# Limpieza profunda desde Windows 11 24H2. Borra los archivos y servicios de los paquetes de telemetría, demostración y
# encuestas. El almacén de componentes queda íntegro: "sfc /scannow" repone los archivos si hicieran falta, pero los
# programas siguen bloqueados. Con -Simular solo muestra lo que haría.
param(
    [switch]$Simular,
    # Solo los restos de OneDrive, si se eligió quitarlo
    [switch]$OneDrive,
    # Solo para pruebas
    [string]$Opciones = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'
)
$ErrorActionPreference = 'Stop'
$sistema = "$env:SystemRoot\System32"
function Invoke-Paso([string]$texto, [scriptblock]$accion) {
    if ($Simular) { Write-Host "[Simulado] $texto"; return }
    try { & $accion | Out-Null; Write-Host $texto } catch { Write-Host "No se pudo: $texto ($($_.Exception.Message))" }
}

$pendientes = Add-Type -PassThru -Namespace Arkanoid -Name Archivos -MemberDefinition '[DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern bool MoveFileEx(string origen, IntPtr destino, int modo);'
function Remove-Archivo([string]$ruta) {
    if (-not (Test-Path -LiteralPath $ruta)) { return }
    Invoke-Paso "Borrar $ruta" {
        try { Remove-Item -LiteralPath $ruta -Force -ErrorAction Stop }
        catch {
            # En uso: Windows lo borra al reiniciar
            if (-not $pendientes::MoveFileEx($ruta, [IntPtr]::Zero, 4)) { throw }
        }
    }
}
if ($OneDrive) {
    foreach ($f in 'System32\OneDriveSetup.exe', 'SysWOW64\OneDriveSetup.exe', 'System32\SettingsHandlers_OneDriveBackup.dll') { Remove-Archivo "$env:SystemRoot\$f" }
    exit 0
}

# 1. Los programas que recopilan datos no llegan a abrirse. El bloqueo sigue ahí aunque una actualización los reponga
$programas = 'CompatTelRunner.exe',   # inventario de compatibilidad
    'DeviceCensus.exe',               # censo del equipo
    'aitstatic.exe',                  # análisis de las aplicaciones instaladas
    'wsqmcons.exe',                   # mejora de la experiencia (CEIP)
    'UtcDecoderHost.exe',             # descifra los eventos de telemetría
    'UNPUXHost.exe', 'UNPUXLauncher.exe', 'UNPCampaignManager.exe'   # campañas y avisos de Microsoft
foreach ($p in $programas) {
    if (-not (Test-Path "$sistema\$p") -and -not (Test-Path "$sistema\UNP\$p")) { continue }
    Invoke-Paso "Bloquear $p" {
        if (-not (Test-Path "$Opciones\$p")) { New-Item "$Opciones\$p" -Force }
        New-ItemProperty "$Opciones\$p" -Name Debugger -Value "$sistema\systray.exe" -PropertyType String -Force
    }
}

# 2. Servicios y registros de eventos de la telemetría
foreach ($s in 'DiagTrack', 'dmwappushservice', 'InventorySvc', 'RetailDemo') {
    if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\$s") {
        Invoke-Paso "Desactivar el servicio $s" {
            Stop-Service $s -Force -ErrorAction SilentlyContinue
            Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\$s" -Name Start -Value 4 -Type DWord
        }
    }
}
# DiagTrack, el inventario y la demostración se eliminan. dmwappushservice se queda desactivado: Sysprep lo necesita
foreach ($s in 'DiagTrack', 'InventorySvc', 'RetailDemo') {
    if (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\$s") {
        Invoke-Paso "Eliminar el servicio $s" { & "$sistema\sc.exe" delete $s; if ($LASTEXITCODE -notin 0, 1072) { throw "sc.exe: $LASTEXITCODE" } }
    }
}
foreach ($a in 'AutoLogger-Diagtrack-Listener', 'Diagtrack-Listener', 'SQMLogger', 'SetupPlatformTel') {
    $clave = "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\$a"
    if (Test-Path $clave -ErrorAction SilentlyContinue) { Invoke-Paso "Desactivar el registro $a" { Set-ItemProperty $clave -Name Start -Value 0 -Type DWord } }
}

# 3. Tareas que lanzan el censo o envían el uso de las funciones. Las que activan funciones de Windows no se tocan
$tareas = Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object {
    $_.State -ne 'Disabled' -and (
        $_.TaskPath -in '\Microsoft\Windows\Device Information\', '\Microsoft\Windows\RetailDemo\', '\Microsoft\Windows\UNP\' -or
        ($_.TaskPath -eq '\Microsoft\Windows\Flighting\FeatureConfig\' -and $_.TaskName -like '*Usage*'))
}
foreach ($t in $tareas) { Invoke-Paso "Desactivar la tarea $($t.TaskPath)$($t.TaskName)" { $t | Disable-ScheduledTask } }

# 4. Archivos de esos componentes. Se conservan los que usan otras partes de Windows o los programas: utcapi.dll,
# utcutil.dll, BthTelemetry.dll, sqmapi.dll, gameux.dll, RetailInfo.dll y PlayReady.Appraiser.dll
$archivos = $programas + 'diagtrack.dll', 'dtdump.exe', 'runexehelper.exe', 'diagnosticdataquery.dll', 'AggregatorHost.exe',
    'aeinv.dll', 'devinv.dll', 'invagent.dll', 'InventorySvc.dll', 'win32appinventorycsp.dll',
    'appraiser.dll', 'acmigration.dll', 'generaltel.dll', 'Win32CompatibilityAppraiserCSP.dll',
    'appraiser\Appraiser_Data.ini', 'appraiser\Appraiser_TelemetryRunList.xml',
    'usbceip.dll', 'StringFeedbackEngine.dll', 'SettingsHandlers_SIUF.dll', 'InputCloudStore.dll',
    'RDXService.dll', 'RDXTaskFactory.dll'
foreach ($f in $archivos) { Remove-Archivo "$sistema\$f" }
foreach ($f in 'diagnosticdataquery.dll', 'dtdump.exe', 'usbceip.dll', 'Windows.Services.TargetedContent.dll',
    'Windows.System.Diagnostics.Telemetry.PlatformTelemetryClient.dll') { Remove-Archivo "$env:SystemRoot\SysWOW64\$f" }

# 5. Datos ya recopilados y contenido de demostración
foreach ($carpeta in "$env:SystemRoot\DiagTrack", "$env:ProgramData\Microsoft\Diagnosis", "$env:SystemRoot\appcompat\appraiser", "$env:ProgramData\Microsoft\Windows\RetailDemo") {
    if (Test-Path $carpeta -ErrorAction SilentlyContinue) {
        Invoke-Paso "Vaciar $carpeta" { Get-ChildItem $carpeta -Force | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue }
    }
}

# 6. Compacta el almacén de componentes. Ahora hay cambios pendientes de reiniciar, así que lo hace una tarea a los
# diez minutos del próximo arranque. Se borra al terminar bien, o a los 14 días
Invoke-Paso 'Programar la compactación del almacén de componentes' {
    $orden = 'dism.exe /Online /Cleanup-Image /StartComponentCleanup /ResetBase /Quiet /NoRestart; ' +
        'if ($LASTEXITCODE -in 0, 3010) { Unregister-ScheduledTask -TaskPath ''\ArkanoidOS\'' -TaskName ''Limpieza profunda'' -Confirm:$false }'
    $accion = New-ScheduledTaskAction 'powershell.exe' "-NoProfile -NonInteractive -WindowStyle Hidden -Command `"$orden`""
    $cuando = New-ScheduledTaskTrigger -AtStartup
    $cuando.Delay = 'PT10M'
    $cuando.EndBoundary = (Get-Date).AddDays(14).ToString('s')
    $ajustes = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Hours 3) -DeleteExpiredTaskAfter (New-TimeSpan -Days 1) -Priority 7
    Register-ScheduledTask -TaskPath '\ArkanoidOS\' -TaskName 'Limpieza profunda' -Action $accion -Trigger $cuando -Settings $ajustes -User 'SYSTEM' -RunLevel Highest -Force
}
exit 0
