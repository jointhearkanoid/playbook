# Desinstala Edge con su propio instalador. WebView2 no se toca: Lively, Widgets y otras apps lo necesitan.
$ErrorActionPreference = 'Stop'
$wow = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft'
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application"
if (-not (Test-Path "$wow\EdgeUpdateDev")) { New-Item -Path "$wow\EdgeUpdateDev" -Force | Out-Null }
New-ItemProperty -Path "$wow\EdgeUpdateDev" -Name AllowUninstall -Value 1 -PropertyType DWord -Force | Out-Null
$ficha = "$wow\Windows\CurrentVersion\Uninstall\Microsoft Edge"
if (Test-Path $ficha) { Remove-ItemProperty -Path $ficha -Name NoRemove -ErrorAction SilentlyContinue }
$setup = Get-ChildItem "$edge\*\Installer\setup.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $setup) { Write-Host 'Edge no está instalado.'; exit 0 }
$argumentos = '--uninstall --msedge --channel=stable --force-uninstall --system-level --delete-profile'
$p = Start-Process $setup.FullName $argumentos -Wait -PassThru
if (Test-Path "$edge\msedge.exe") {
    # Desde 24H2 el desinstalador solo responde si lo abre Configuración y si existe el Edge antiguo.
    # Técnica usada también por ReviOS (Revision Project).
    $antiguo = "$env:SystemRoot\SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe"
    if (-not (Test-Path "$antiguo\MicrosoftEdge.exe")) {
        New-Item -ItemType Directory $antiguo -Force | Out-Null
        New-Item -ItemType File "$antiguo\MicrosoftEdge.exe" | Out-Null
    }
    $lanzador = "$env:SystemRoot\ImmersiveControlPanel\sihost.exe"
    Copy-Item "$env:SystemRoot\System32\cmd.exe" $lanzador -Force
    try {
        # Las comillas exteriores son necesarias: cmd /c quita el primer par
        $p = Start-Process $lanzador "/c `"`"$($setup.FullName)`" $argumentos`"" -Wait -PassThru -WindowStyle Hidden
    } finally { Remove-Item $lanzador -Force -ErrorAction SilentlyContinue }
}
if (Test-Path "$edge\msedge.exe") {
    Write-Host "Windows no permitió desinstalar Edge (código $($p.ExitCode))."
    exit 1
}
# Accesos directos que el desinstalador deja en los perfiles
$restos = @(
    'Desktop\Microsoft Edge.lnk',
    'AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\Microsoft Edge.lnk',
    'AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\Microsoft Edge.lnk'
)
foreach ($perfil in Get-ChildItem "$env:SystemDrive\Users" -Directory -Force) {
    foreach ($resto in $restos) { Remove-Item (Join-Path $perfil.FullName $resto) -Force -ErrorAction SilentlyContinue }
}
# Evita que Edge vuelva por su actualizador. No afecta a WebView2.
$politica = 'HKLM:\SOFTWARE\Policies\Microsoft\EdgeUpdate'
if (-not (Test-Path $politica)) { New-Item -Path $politica -Force | Out-Null }
New-ItemProperty -Path $politica -Name 'Install{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}' -Value 0 -PropertyType DWord -Force | Out-Null
exit 0
