# Copia el Program Hub a la raíz del disco y lo deja de solo lectura para usuarios estándar:
# el menú contextual lanza programas desde aquí, así que nadie sin permisos debe poder cambiarlos.
$ErrorActionPreference = 'Stop'
$hub = "$env:SystemDrive\ArkanoidOS Program Hub"
New-Item -ItemType Directory -Path "$hub\PROGRAMAS" -Force | Out-Null
Copy-Item -Path '.\ArkanoidOS Program Hub\*' -Destination $hub -Recurse -Force
# SID: S-1-5-18 SYSTEM, S-1-5-32-544 Administradores, S-1-5-32-545 Usuarios
& icacls.exe $hub /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' | Out-Null
if ($LASTEXITCODE -ne 0) { throw "icacls terminó con el código $LASTEXITCODE" }
