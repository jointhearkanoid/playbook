# Mantiene la versión de Windows actual: llegan parches, pero no saltos de versión (p. ej. 22H2 a 24H2).
$ErrorActionPreference = 'Stop'
$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$version = $cv.DisplayVersion
if (-not $version) { $version = $cv.ReleaseId }   # Windows 10 2004 y anteriores
$producto = if ([int]$cv.CurrentBuildNumber -ge 22000) { 'Windows 11' } else { 'Windows 10' }
$wu = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
if (-not (Test-Path $wu)) { New-Item -Path $wu -Force | Out-Null }
New-ItemProperty -Path $wu -Name TargetReleaseVersion -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $wu -Name ProductVersion -Value $producto -PropertyType String -Force | Out-Null
New-ItemProperty -Path $wu -Name TargetReleaseVersionInfo -Value $version -PropertyType String -Force | Out-Null
Write-Host "Versión fijada: $producto $version"
