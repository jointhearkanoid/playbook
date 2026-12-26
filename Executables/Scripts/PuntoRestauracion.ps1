# Crea un punto de restauración antes de tocar nada. Si no se puede, el Playbook sigue adelante.
$clave = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
try {
    Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction Stop
    # Windows solo permite un punto cada 24 horas salvo que este valor sea 0
    New-ItemProperty -Path $clave -Name SystemRestorePointCreationFrequency -Value 0 -PropertyType DWord -Force | Out-Null
    Checkpoint-Computer -Description 'Antes de ArkanoidOS' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
    Write-Host 'Punto de restauración creado.'
} catch {
    Write-Host "No se pudo crear el punto de restauración: $($_.Exception.Message)"
} finally {
    Remove-ItemProperty -Path $clave -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue
}
