# Añade el bloqueo de telemetría al archivo hosts sin borrar las entradas del usuario.
$ErrorActionPreference = 'Stop'
$ruta = "$env:SystemRoot\System32\drivers\etc\hosts"
$inicio = '# >>> ArkanoidOS: bloqueo de telemetria'
$fin = '# <<< ArkanoidOS'
$actual = ''
if (Test-Path $ruta) { $actual = [IO.File]::ReadAllText($ruta) }
# Quita el bloque de una aplicación anterior para no duplicarlo
$patron = '(?s)\r?\n?' + [regex]::Escape($inicio) + '.*?' + [regex]::Escape($fin) + '\r?\n?'
$limpio = [regex]::Replace($actual, $patron, '').TrimEnd()
$bloque = (@($inicio) + (Get-Content '.\hosts-arkanoidos.txt') + $fin) -join "`r`n"
[IO.File]::WriteAllText($ruta, "$limpio`r`n`r`n$bloque`r`n", [Text.Encoding]::ASCII)
& ipconfig.exe /flushdns | Out-Null
