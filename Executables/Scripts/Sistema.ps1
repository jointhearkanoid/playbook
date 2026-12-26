# Ajustes finales. Derivado del FINALIZE.cmd de ReviOS (Revision Project).
$ram = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory

# Herramientas de actualización forzada de Microsoft
foreach ($msi in '{43D501A5-E5E3-46EC-8F33-9E15D2A2CBD5}', '{804A0628-543B-4984-896C-F58BF6A54832}') {
    Start-Process msiexec.exe "/X$msi /qn /norestart" -Wait
}
$asistente = "${env:ProgramFiles(x86)}\WindowsInstallationAssistant\Windows10UpgraderApp.exe"
if (Test-Path $asistente) { Start-Process $asistente '/SunValley /ForceUninstall' -Wait }

# Arranque y NTFS
bcdedit.exe /deletevalue useplatformclock 2>$null | Out-Null
bcdedit.exe /set bootmenupolicy Legacy | Out-Null
fsutil.exe behavior set disableLastAccess 1 | Out-Null
fsutil.exe behavior set disable8dot3 1 | Out-Null

# Registros de diagnóstico de energía
foreach ($log in 'SleepStudy', 'Kernel-Processor-Power', 'UserModePowerService') {
    wevtutil.exe sl "Microsoft-Windows-$log/Diagnostic" /q:false 2>$null
}

# La compresión de memoria ayuda en equipos con poca RAM: solo se apaga con 8 GB o más
if ($ram -ge 7.5GB) { Disable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue }

# Con menos de 8 GB se apagan transparencias y animaciones de ventana en todos los usuarios
if ($ram -lt 7.5GB) {
    foreach ($u in [Microsoft.Win32.Registry]::Users.GetSubKeyNames() -match '^(S-1-5-21-[\d-]+|AME_UserHive_[^_]+)$') {
        $raiz = "Registry::HKEY_USERS\$u"
        $tema = "$raiz\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
        if (-not (Test-Path $tema)) { New-Item $tema -Force | Out-Null }
        New-ItemProperty $tema -Name EnableTransparency -Value 0 -PropertyType DWord -Force | Out-Null
        $ventana = "$raiz\Control Panel\Desktop\WindowMetrics"
        if (Test-Path $ventana) { New-ItemProperty $ventana -Name MinAnimate -Value '0' -PropertyType String -Force | Out-Null }
    }
}

# Valorant (Vanguard) necesita CFG
Set-ProcessMitigation -Name vgc.exe -Enable CFG
[Environment]::SetEnvironmentVariable('DOTNET_CLI_TELEMETRY_OPTOUT', '1', 'Machine')
[Environment]::SetEnvironmentVariable('POWERSHELL_TELEMETRY_OPTOUT', '1', 'Machine')
& net.exe accounts /maxpwage:unlimited | Out-Null

# Certificados raíz de Microsoft: sin ellos fallan webs e instaladores en Windows antiguos
$sst = Join-Path $env:TEMP 'arkanoidos-raices.sst'
certutil.exe -generateSSTFromWU $sst | Out-Null
if ((Test-Path $sst) -and (Get-Item $sst).Length -gt 0) {
    Import-Certificate -FilePath $sst -CertStoreLocation 'Cert:\LocalMachine\AuthRoot' | Out-Null
}
Remove-Item $sst -Force -ErrorAction SilentlyContinue
exit 0
