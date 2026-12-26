# Quita capacidades opcionales por su nombre, sin la versión. Las que no están instaladas se omiten.
param([string[]]$Quitar = @())
$instaladas = Get-WindowsCapability -Online | Where-Object { $_.State -eq 'Installed' }
foreach ($c in $instaladas) {
    if (($c.Name -split '~')[0] -in $Quitar) {
        Write-Host "Quitando $($c.Name)"
        try { Remove-WindowsCapability -Online -Name $c.Name -ErrorAction Stop | Out-Null } catch { Write-Host "  No se pudo: $($_.Exception.Message)" }
    }
}
exit 0
