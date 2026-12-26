# Quita las características de idioma que no usa nadie. Conserva el idioma del sistema, el de
# instalación, en-US y todos los idiomas que cualquier usuario tenga en su lista.
$ErrorActionPreference = 'Stop'
$conservar = @('en-US', (Get-Culture).Name, (Get-UICulture).Name, [Globalization.CultureInfo]::InstalledUICulture.Name)
try { $conservar += (Get-WinSystemLocale).Name } catch { }
foreach ($usuario in [Microsoft.Win32.Registry]::Users.GetSubKeyNames() -match '^(S-1-5-21-[\d-]+|AME_UserHive_[^_]+)$') {
    foreach ($clave in 'Control Panel\International\User Profile', 'Control Panel\Desktop') {
        $datos = Get-ItemProperty "Registry::HKEY_USERS\$usuario\$clave" -ErrorAction SilentlyContinue
        if ($datos) { $conservar += @($datos.Languages) + @($datos.PreferredUILanguages) }
    }
}
$conservar = @($conservar | Where-Object { $_ } | Sort-Object -Unique)
# Se compara solo el idioma (es, en...) para no romper variantes como es-CO y es-MX
$raices = @($conservar | ForEach-Object { ($_ -split '-')[0].ToLower() } | Sort-Object -Unique)
Write-Host "Idiomas que se conservan: $($raices -join ', ')"
$instalados = Get-WindowsCapability -Online | Where-Object { $_.State -eq 'Installed' -and $_.Name -like 'Language.*' }
foreach ($c in $instalados) {
    # Formato del nombre: Language.Basic~~~es-MX~0.0.1.0
    $codigo = ($c.Name -split '~')[3]
    if ($codigo -and ($codigo -split '-')[0].ToLower() -notin $raices) {
        Write-Host "Quitando $($c.Name)"
        try { Remove-WindowsCapability -Online -Name $c.Name | Out-Null } catch { Write-Host "  No se pudo: $($_.Exception.Message)" }
    }
}
