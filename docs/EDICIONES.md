# Qué hace cada edición

**Sí** = siempre. **Opción** = el usuario lo elige en AME Wizard; entre paréntesis, si viene marcada.

| | Lite | + (Plus) | Pro | VIP |
|---|---|---|---|---|
| **Quita** | | | | |
| Microsoft Defender | Sí | Sí | Sí | Sí |
| Telemetría y Cortana | Sí | Sí | Sí | Sí |
| Apps preinstaladas | Sí | Sí | Sí | Sí |
| Cámara y Notas rápidas | Opción (sí) | Opción (sí) | Sí | Opción (sí) |
| OneDrive | Opción (sí) | Opción (sí) | Opción (sí) | Opción (sí) |
| Idiomas que nadie usa | Opción (sí) | Opción (sí) | Opción (sí) | Opción (sí) |
| Microsoft Edge | Opción (no) | Opción (no) | Opción (no) | Opción (no) |
| Copilot, Recall y widgets (Windows 11) | Sí | Sí | Sí | Sí |
| Apps de Xbox | Sí | Opción (no) | Sí | Opción (no) |
| Servicios de Xbox | Sí | No | Sí | No |
| Microsoft Store y reproductor multimedia | Sí | No | Sí | No |
| Hyper-V, WSL y Sandbox | Sí | No | Sí | No |
| Servicios de red heredados y de diagnóstico | Sí | No | Sí | No |
| Agregar cuentas de Microsoft nuevas | Sí | No | Sí | No |
| Vaciar el menú Inicio | Opción (sí) | Opción (sí) | Opción (sí) | Opción (sí) |
| Limpieza profunda de componentes (experimental) | Opción (no) | Opción (no) | Opción (no) | Opción (no) |
| **Windows Update** | Desactivado o avisar | Avisar o automático | Desactivado o avisar | Avisar o automático |
| **Añade** | | | | |
| Menú Extendido y Patch My PC | Sí | Sí | Sí | Sí |
| Ajustes de registro de ArkanoidOS | Sí | Sí | Sí | Sí |
| Fondos, sonido de inicio y visualizador clásico | Opción (sí) | Opción (sí) | Opción (sí) | Opción (sí) |
| Plan de energía Ultra Performance | Opción (sí) | Opción (sí) | Opción (sí) | Opción (sí) |
| Compresión de la unidad | Opción (sí) | No | No | No |
| Rainmeter, Lively Wallpaper, Winaero Tweaker | No | Opción (sí) | No | Opción (sí) |
| PowerToys | No | Opción (no) | No | Opción (no) |
| Personalización del Mecenas | No | No | No | Sí |

Todas conservan Bloc de notas, Calculadora, Fotos, Recortes, Paint y Terminal.

Defender lo desactiva AME Wizard, porque los Playbooks lo piden como requisito (`DefenderDisabled`).

## Ediciones VIP

Cada Mecenas recibe un Playbook propio, hecho sobre Plus. Los pasos están en [mecenas/LEEME.md](../mecenas/LEEME.md).

## Reactivar Windows Update

Si elegiste "Desactivado", ejecuta esto en PowerShell como administrador y reinicia:

```powershell
$p = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows'
Remove-ItemProperty "$p\WindowsUpdate" DisableWindowsUpdateAccess -ErrorAction SilentlyContinue
Remove-ItemProperty "$p\DriverSearching" DontSearchWindowsUpdate -ErrorAction SilentlyContinue
Set-ItemProperty "$p\WindowsUpdate\AU" NoAutoUpdate 0
foreach ($s in @{ n = 'wuauserv'; v = 3 }, @{ n = 'UsoSvc'; v = 2 }, @{ n = 'WaaSMedicSvc'; v = 3 }) {
    reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\$($s.n)" /v Start /t REG_DWORD /d $s.v /f
}
```

## Publicar

AME Wizard busca actualizaciones en la primera release del repositorio y espera un solo `.apbx` en ella. Con varias ediciones en el mismo repositorio eso no funciona, así que los `playbook.conf` no llevan `<Git>`. Para tener actualizaciones automáticas, cada edición necesita su propio repositorio.
