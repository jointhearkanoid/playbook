# Reemplaza los fondos de Windows por los de ArkanoidOS y guarda una copia de los originales.
$ErrorActionPreference = 'Stop'
$destino = "$env:SystemRoot\Web"
$respaldo = "$env:SystemDrive\ArkanoidOS Program Hub\RESPALDO\Web"
$origen = (Resolve-Path '.\Web').Path
foreach ($archivo in Get-ChildItem $origen -Recurse -File) {
    $relativa = $archivo.FullName.Substring($origen.Length + 1)
    $final = Join-Path $destino $relativa
    $copia = Join-Path $respaldo $relativa
    # Solo se respalda la primera vez; así una reaplicación no guarda los fondos de ArkanoidOS como originales
    if ((Test-Path $final) -and -not (Test-Path $copia)) {
        New-Item -ItemType Directory (Split-Path $copia) -Force | Out-Null
        Copy-Item $final $copia
    }
    New-Item -ItemType Directory (Split-Path $final) -Force | Out-Null
    Copy-Item $archivo.FullName $final -Force
}
$fondo = "$destino\Wallpaper\Windows\img0.jpg"
foreach ($u in [Microsoft.Win32.Registry]::Users.GetSubKeyNames() -match '^(S-1-5-21-[\d-]+|AME_UserHive_[^_]+)$') {
    $escritorio = "Registry::HKEY_USERS\$u\Control Panel\Desktop"
    if (Test-Path $escritorio) { Set-ItemProperty $escritorio -Name Wallpaper -Value $fondo }
}
# Cachés: Windows las regenera al iniciar sesión
foreach ($perfil in Get-ChildItem "$env:SystemDrive\Users" -Directory -Force) {
    $temas = Join-Path $perfil.FullName 'AppData\Roaming\Microsoft\Windows\Themes'
    Remove-Item "$temas\TranscodedWallpaper", "$temas\CachedFiles" -Recurse -Force -ErrorAction SilentlyContinue
}
Get-ChildItem "$env:ProgramData\Microsoft\Windows\SystemData\*\ReadOnly\LockScreen_*" -Directory -Force -ErrorAction SilentlyContinue |
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
exit 0
