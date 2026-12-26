# Prepara el menú Inicio de las cuentas nuevas y quita de la barra de tareas los anclajes de apps que ya no están.
# Con -Restablecer también vacía el menú Inicio de las cuentas que ya existen.
# El método para restablecerlo viene del STARTMENU.cmd de ReviOS (Revision Project).
# Desde Windows 11 24H2 no basta: Windows repone sus anclajes (Outlook, LinkedIn, WhatsApp...), así que se fijan
# los de ArkanoidOS con la directiva ConfigureStartPins. "applyOnce" los pone una sola vez y luego se pueden cambiar.
param(
    [switch]$Restablecer,
    # Solo para pruebas
    [string[]]$Usuarios = @([Microsoft.Win32.Registry]::Users.GetSubKeyNames() -match '^(S-1-5-21-[\d-]+|AME_UserHive_[^_]+)$' | ForEach-Object { "Registry::HKEY_USERS\$_" }),
    [string]$PerfilNuevo = "$env:SystemDrive\Users\Default\AppData\Local",
    [int]$Compilacion = [Environment]::OSVersion.Version.Build,
    [string]$Directiva = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer',
    [string]$CarpetaAnclajes = "$env:SystemDrive\ArkanoidOS Program Hub\MENU INICIO"
)
$ErrorActionPreference = 'Stop'
$origen = Join-Path (Split-Path $PSScriptRoot) 'Inicio'
# Si no se puede saber qué apps hay, no se toca ningún anclaje de apps
$paquetes = try { Get-AppxPackage -AllUsers } catch { try { Get-AppxPackage } catch { } }
$familias = @($paquetes | ForEach-Object { $_.PackageFamilyName } | Select-Object -Unique)

# Diseño del menú Inicio, sin las apps que no están instaladas
if ($Compilacion -lt 22000) {
    $nombre = 'LayoutModification.xml'
    $diseño = [IO.File]::ReadAllText("$origen\$nombre")
} else {
    $nombre = 'LayoutModification.json'
    $json = [IO.File]::ReadAllText("$origen\$nombre") | ConvertFrom-Json
    if ($familias) { $json.pinnedList = @($json.pinnedList | Where-Object { -not $_.packagedAppId -or ($_.packagedAppId -split '!')[0] -in $familias }) }
    $diseño = $json | ConvertTo-Json -Depth 5 -Compress
}
function Set-Diseño([string]$local) {
    $carpeta = "$local\Microsoft\Windows\Shell"
    New-Item -ItemType Directory $carpeta -Force | Out-Null
    [IO.File]::WriteAllText("$carpeta\$nombre", $diseño, (New-Object Text.UTF8Encoding($false)))
}

# Un anclaje está roto si su app no está instalada, si falta su acceso directo o si este apunta a un archivo que ya no existe
function Test-Roto([byte[]]$datos, $accesos) {
    $texto = [Text.Encoding]::Unicode.GetString($datos) + '|' + [Text.Encoding]::Unicode.GetString($datos, 1, $datos.Length - 1)
    if ($texto -match '([\w.-]+_[a-z0-9]{13})![\w.]+') { return ($familias.Count -gt 0 -and $Matches[1] -notin $familias) }
    if ($texto -notmatch '\.lnk') { return $false }
    foreach ($acceso in $accesos) {
        if ($texto.IndexOf($acceso.Name, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
            $destino = $shell.CreateShortcut($acceso.FullName).TargetPath
            return ($destino -match '^[A-Za-z]:\\' -and -not (Test-Path -LiteralPath $destino))
        }
    }
    return $true
}
function Repair-Barra([string]$clave, [string]$roaming) {
    $valores = Get-ItemProperty $clave -ErrorAction SilentlyContinue
    $favoritos = [byte[]]$valores.Favorites
    if (-not $favoritos) { return }
    $anclados = "$roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned"
    if (-not (Test-Path $anclados)) { return }
    $accesos = @(Get-ChildItem $anclados -Filter *.lnk -Recurse -Force)

    # Favorites: por cada anclaje, un byte 0, su tamaño y sus datos; termina en 255
    $entradas = New-Object Collections.Generic.List[byte[]]
    $i = 0
    while ($i -lt $favoritos.Length -and $favoritos[$i] -eq 0) {
        $largo = [BitConverter]::ToInt32($favoritos, $i + 1)
        if ($largo -lt 2 -or $i + 5 + $largo -gt $favoritos.Length) { return }
        $entradas.Add([byte[]]$favoritos[$i..($i + 4 + $largo)])
        $i += 5 + $largo
    }
    if ($i -ge $favoritos.Length -or $favoritos[$i] -ne 255) { return }   # formato desconocido: no se toca

    # FavoritesResolve: lo mismo sin el byte inicial ni el final
    $resolver = [byte[]]$valores.FavoritesResolve
    $pares = New-Object Collections.Generic.List[byte[]]
    $i = 0
    while ($resolver -and $i + 4 -le $resolver.Length) {
        $largo = [BitConverter]::ToInt32($resolver, $i)
        if ($largo -lt 1 -or $i + 4 + $largo -gt $resolver.Length) { break }
        $pares.Add([byte[]]$resolver[$i..($i + 3 + $largo)])
        $i += 4 + $largo
    }

    $sanos = @(0..($entradas.Count - 1) | Where-Object { $entradas.Count -and -not (Test-Roto ([byte[]]$entradas[$_][5..($entradas[$_].Length - 1)]) $accesos) })
    if ($sanos.Count -eq $entradas.Count) { return }
    $nuevo = New-Object Collections.Generic.List[byte]
    foreach ($n in $sanos) { $nuevo.AddRange($entradas[$n]) }
    $nuevo.Add(255)
    Set-ItemProperty $clave -Name Favorites -Value $nuevo.ToArray() -Type Binary
    if ($pares.Count -eq $entradas.Count -and $sanos.Count) {
        $nuevo = New-Object Collections.Generic.List[byte]
        foreach ($n in $sanos) { $nuevo.AddRange($pares[$n]) }
        Set-ItemProperty $clave -Name FavoritesResolve -Value $nuevo.ToArray() -Type Binary
    } else { Remove-ItemProperty $clave -Name FavoritesResolve -ErrorAction SilentlyContinue }
    Write-Host "Barra de tareas: $($entradas.Count - $sanos.Count) anclajes rotos quitados"
}

Set-Diseño $PerfilNuevo
if ($Restablecer -and $Compilacion -ge 26100) {
    # El archivo debe quedarse en el equipo: Windows lo lee cuando cada cuenta inicia sesión
    New-Item -ItemType Directory $CarpetaAnclajes -Force | Out-Null
    $anclajes = [ordered]@{ applyOnce = $true; pinnedList = @($json.pinnedList) } | ConvertTo-Json -Depth 5 -Compress
    [IO.File]::WriteAllText("$CarpetaAnclajes\Anclajes.json", $anclajes, (New-Object Text.UTF8Encoding($false)))
    if (-not (Test-Path $Directiva)) { New-Item $Directiva -Force | Out-Null }
    Set-ItemProperty $Directiva -Name ConfigureStartPins -Value 1 -Type DWord
    Set-ItemProperty $Directiva -Name ConfigureStartPinsJSON -Value "$CarpetaAnclajes\Anclajes.json" -Type ExpandString
    Write-Host 'Anclajes de ArkanoidOS fijados'
}
$shell = New-Object -ComObject WScript.Shell
foreach ($usuario in $Usuarios) {
    $carpetas = Get-ItemProperty "$usuario\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders" -ErrorAction SilentlyContinue
    $local = $carpetas.'Local AppData'
    if (-not $local -or -not (Test-Path $local)) { continue }
    try { Repair-Barra "$usuario\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband" $carpetas.AppData }
    catch { Write-Host "Barra de tareas sin cambios: $($_.Exception.Message)" }
    if (-not $Restablecer) { continue }

    Set-Diseño $local
    $tienda = "$usuario\Software\Microsoft\Windows\CurrentVersion\CloudStore\Store\Cache\DefaultAccount"
    if (Test-Path $tienda) {
        # El nombre de estas claves lleva "$": se borran por su ruta literal
        Get-ChildItem $tienda | Where-Object PSChildName -like '*start.tilegrid*' | ForEach-Object { Remove-Item -LiteralPath $_.PSPath -Recurse -Force }
    }
    Get-ChildItem "$local\Packages\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy\LocalState" -Filter 'start*.bin' -File -Force -ErrorAction SilentlyContinue | Remove-Item -Force
    Remove-ItemProperty "$usuario\Software\Microsoft\Windows\CurrentVersion\Start" -Name Config -ErrorAction SilentlyContinue
    Write-Host 'Menú Inicio restablecido'
}
exit 0
