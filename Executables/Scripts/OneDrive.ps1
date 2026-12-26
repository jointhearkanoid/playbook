# Desinstala OneDrive en todas las cuentas. No toca la carpeta OneDrive del usuario ni sus archivos.
# Derivado del ONED.cmd de ReviOS (Revision Project, CC BY-SA 4.0). Cambios de ArkanoidOS: respeta los argumentos de
# cada desinstalador, evita que se instale en las cuentas nuevas y quita las clases y tareas que quedan huérfanas.
param(
    # Solo para pruebas
    [string[]]$Usuarios = @([Microsoft.Win32.Registry]::Users.GetSubKeyNames() -match '^(S-1-5-21-[\d-]+|AME_UserHive_[^_]+)$' | ForEach-Object { "Registry::HKEY_USERS\$_" }),
    [string]$Perfiles = "$env:SystemDrive\Users",
    [switch]$SoloCuentas
)
$ErrorActionPreference = 'SilentlyContinue'
$desinstalar = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\OneDriveSetup.exe'

if (-not $SoloCuentas) {
    $ordenes = @(@($Usuarios) + 'HKLM:', 'HKLM:\SOFTWARE\WOW6432Node' | ForEach-Object {
        (Get-ItemProperty ("$_\$desinstalar" -replace 'WOW6432Node\\Software', 'WOW6432Node')).UninstallString
    }) + "$env:SystemRoot\System32\OneDriveSetup.exe /uninstall" + "$env:SystemRoot\SysWOW64\OneDriveSetup.exe /uninstall"
    foreach ($orden in $ordenes | Where-Object { $_ } | Select-Object -Unique) {
        if ($orden -notmatch '^"?(.+?\.exe)"?\s*(.*)$') { continue }
        $exe = $Matches[1]; $argumentos = if ($Matches[2]) { $Matches[2] } else { '/uninstall' }
        if (-not (Test-Path -LiteralPath $exe)) { continue }
        Write-Host "Desinstalando OneDrive con $exe"
        $proceso = Start-Process $exe $argumentos -PassThru -WindowStyle Hidden
        if (-not $proceso.WaitForExit(180000)) { $proceso.Kill(); Write-Host '  Tardó demasiado y se cerró' }
    }
    Get-ScheduledTask | Where-Object TaskName -like 'OneDrive*' | Unregister-ScheduledTask -Confirm:$false
    Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\SyncRootManager' |
        Where-Object PSChildName -like 'OneDrive*' | Remove-Item -Recurse -Force
    # Lo quita de la barra lateral del Explorador
    foreach ($clases in 'CLSID', 'WOW6432Node\CLSID') {
        $clave = "Registry::HKEY_CLASSES_ROOT\$clases\{018D5C66-4533-4307-9B53-224DE2ED1FE6}"
        if (Test-Path $clave) { Set-ItemProperty $clave -Name System.IsPinnedToNameSpaceTree -Value 0 -Type DWord }
    }
    Remove-Item "$env:SystemDrive\OneDriveTemp", "$env:ProgramData\Microsoft OneDrive" -Recurse -Force
}

foreach ($usuario in $Usuarios) {
    # OneDriveSetup está en el perfil de las cuentas nuevas y lo instalaría en su primer inicio de sesión
    foreach ($valor in 'OneDrive', 'OneDriveSetup') { Remove-ItemProperty "$usuario\Software\Microsoft\Windows\CurrentVersion\Run" -Name $valor }
    Remove-Item "$usuario\$desinstalar" -Recurse -Force
    Remove-Item "$usuario\Software\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" -Recurse -Force
    # Clases COM que apuntan a los archivos de OneDrive, sin depender de una lista que cambia con cada versión
    foreach ($clases in 'CLSID', 'WOW6432Node\CLSID') {
        foreach ($clase in Get-ChildItem "$usuario\Software\Classes\$clases") {
            foreach ($servidor in 'InprocServer32', 'LocalServer32') {
                if ([string](Get-ItemProperty "$($clase.PSPath)\$servidor").'(default)' -match '\\Microsoft( |\\)OneDrive\\') {
                    Remove-Item $clase.PSPath -Recurse -Force
                    break
                }
            }
        }
    }
}
foreach ($perfil in Get-ChildItem $Perfiles -Directory -Force | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) }) {
    Remove-Item "$($perfil.FullName)\AppData\Local\Microsoft\OneDrive" -Recurse -Force
    Remove-Item "$($perfil.FullName)\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\OneDrive.lnk" -Force
}
exit 0
