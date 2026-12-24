# Aplica los fondos, archivos y programas de este Mecenas (carpeta Executables\VIP).
$ErrorActionPreference = 'Stop'
$destino = "$env:SystemRoot\Web\Wallpaper\ArkanoidOS VIP"
$fondos = @(Get-ChildItem '.\VIP\Fondos' -File -ErrorAction SilentlyContinue | Where-Object Extension -in '.jpg', '.jpeg', '.png')
if ($fondos) {
    New-Item -ItemType Directory $destino -Force | Out-Null
    $fondos | Copy-Item -Destination $destino -Force
}
if (Test-Path "$destino\Fondo.jpg") {
    foreach ($u in [Microsoft.Win32.Registry]::Users.GetSubKeyNames() -match '^(S-1-5-21-[\d-]+|AME_UserHive_[^_]+)$') {
        $escritorio = "Registry::HKEY_USERS\$u\Control Panel\Desktop"
        if (Test-Path $escritorio) { Set-ItemProperty $escritorio -Name Wallpaper -Value "$destino\Fondo.jpg" }
    }
}
$fallos = 0
# Programas antes que archivos, para que un instalador no pise la configuración del Mecenas
foreach ($p in Get-ChildItem '.\VIP\Programas' -File -ErrorAction SilentlyContinue | Where-Object Extension -in '.msi', '.exe') {
    if ($p.Extension -eq '.msi') {
        $proceso = Start-Process msiexec.exe "/i `"$($p.FullName)`" /qn /norestart" -Wait -PassThru
    } else {
        $argumentos = [IO.Path]::ChangeExtension($p.FullName, '.txt')
        if (-not (Test-Path $argumentos)) { Write-Host "Se omite $($p.Name): falta $([IO.Path]::GetFileName($argumentos))"; $fallos++; continue }
        $proceso = Start-Process $p.FullName ([IO.File]::ReadAllText($argumentos).Trim()) -Wait -PassThru
    }
    if ($proceso.ExitCode -notin 0, 3010) { Write-Host "$($p.Name) terminó con el código $($proceso.ExitCode)"; $fallos++ }
}
# Archivos\Sistema se copia a la raíz del disco y Archivos\Usuario a cada perfil, incluidos los futuros
if (Test-Path '.\VIP\Archivos\Sistema') { Copy-Item '.\VIP\Archivos\Sistema\*' "$env:SystemDrive\" -Recurse -Force }
if (Test-Path '.\VIP\Archivos\Usuario') {
    foreach ($perfil in Get-ChildItem "$env:SystemDrive\Users" -Directory -Force | Where-Object { $_.Name -eq 'Default' -or (Test-Path "$($_.FullName)\NTUSER.DAT") }) {
        if ($perfil.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        Copy-Item '.\VIP\Archivos\Usuario\*' $perfil.FullName -Recurse -Force
    }
}
exit [int]($fallos -gt 0)
