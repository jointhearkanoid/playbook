# Limpieza final. Derivado del Cleaner.ps1 de ReviOS (Revision Project).
$ErrorActionPreference = 'SilentlyContinue'
$categorias = 'Active Setup Temp Folders', 'BranchCache', 'Delivery Optimization Files', 'Device Driver Packages', 'Downloaded Program Files',
    'Internet Cache Files', 'Offline Pages Files', 'Old ChkDsk Files', 'Setup Log Files', 'System error memory dump files',
    'System error minidump files', 'Temporary Setup Files', 'Temporary Sync Files', 'Update Cleanup', 'Upgrade Discarded Files',
    'Windows Defender', 'Windows Error Reporting Files', 'Windows Reset Log Files', 'Windows Upgrade Log Files'
foreach ($c in $categorias) {
    $clave = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\$c"
    if (Test-Path $clave) { New-ItemProperty $clave -Name StateFlags1337 -Value 2 -PropertyType DWord -Force | Out-Null }
}
Start-Process "$env:SystemRoot\System32\cleanmgr.exe" '/sagerun:1337'
Set-WindowsReservedStorageState -State Disabled | Out-Null

$parados = Get-Service bits, wuauserv, cryptsvc | Where-Object Status -eq 'Running'
$parados | Stop-Service -Force
foreach ($carpeta in 'CbsTemp', 'Logs', 'SoftwareDistribution', 'Temp') {
    Get-ChildItem "$env:SystemRoot\$carpeta" -Force | Where-Object Name -notlike 'AME*' | Remove-Item -Recurse -Force
}
$parados | Start-Service

foreach ($perfil in Get-ChildItem "$env:SystemDrive\Users" -Directory -Force) {
    Get-ChildItem (Join-Path $perfil.FullName 'AppData\Local\Temp') -Force | Where-Object Name -notlike 'AME*' | Remove-Item -Recurse -Force
}
exit 0
