# Plan de energía de ArkanoidOS, basado en Máximo rendimiento. Derivado de ReviOS (Revision Project).
$plan = '3ff9831b-6f80-4830-8178-736cd4229e7b'
powercfg.exe /hibernate off
powercfg.exe /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 $plan 2>$null | Out-Null
powercfg.exe /changename $plan 'ArkanoidOS - Ultra Performance' 'Máximo rendimiento con ajustes de ArkanoidOS.'
powercfg.exe /setactive $plan
if ($LASTEXITCODE -ne 0) { Write-Host 'Este equipo no admite el plan Máximo rendimiento.'; exit 0 }
$valores = [ordered]@{ PERFINCPOL = 2; PERFDECPOL = 1; PERFINCTHRESHOLD = 10; PERFDECTHRESHOLD = 8 }
# CPU Intel híbridas (12.ª generación en adelante): deja que Windows reparta entre núcleos P y E
$cpu = @(Get-CimInstance Win32_Processor)[0]
if ($cpu.Manufacturer -eq 'GenuineIntel' -and ($cpu.Name -match 'Core\(TM\) Ultra' -or ($cpu.Name -match '^(\d{2})th Gen' -and [int]$Matches[1] -ge 12))) {
    $valores['HETEROPOLICY'] = 0
    $valores['SCHEDPOLICY'] = 2
}
foreach ($v in $valores.GetEnumerator()) { powercfg.exe /setacvalueindex $plan sub_processor $v.Key $v.Value 2>$null }
powercfg.exe /setactive $plan
bcdedit.exe /set disabledynamictick yes | Out-Null
