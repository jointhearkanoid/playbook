# Activa y desactiva características opcionales. Las que no existen en esta versión de Windows se omiten.
param([string[]]$Activar = @(), [string[]]$Desactivar = @())
$todas = @{}
Get-WindowsOptionalFeature -Online | ForEach-Object { $todas[$_.FeatureName] = [string]$_.State }
foreach ($nombre in $Activar) {
    if ($todas.ContainsKey($nombre) -and $todas[$nombre] -notlike 'Enable*') {
        Write-Host "Activando $nombre"
        Enable-WindowsOptionalFeature -Online -FeatureName $nombre -All -NoRestart -WarningAction SilentlyContinue | Out-Null
    }
}
foreach ($nombre in $Desactivar) {
    if ($todas.ContainsKey($nombre) -and $todas[$nombre] -like 'Enable*') {
        Write-Host "Desactivando $nombre"
        Disable-WindowsOptionalFeature -Online -FeatureName $nombre -NoRestart -WarningAction SilentlyContinue | Out-Null
    }
}
