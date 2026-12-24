# Sonido de inicio de ArkanoidOS

## Dónde está

Windows guarda su sonido de inicio como el recurso `WAVE 5080`, idioma 1033:

| Windows | Archivo |
|---|---|
| Hasta 1809 (LTSC 2019) | `C:\Windows\System32\imageres.dll` |
| Desde 1903, incluido Windows 11 | `C:\Windows\SystemResources\imageres.dll.mun` |

## Cómo lo cambia el Playbook

`SonidoInicio.ps1` corre como TrustedInstaller, así que no hace falta tomar la propiedad del archivo ni usar el modo seguro:

1. Copia el archivo del propio equipo y cambia solo ese recurso.
2. Comprueba que la copia tiene el sonido correcto.
3. Intercambia los nombres. Windows no deja sobrescribir un archivo en uso, pero sí renombrarlo.
4. Activa el sonido de inicio y desactiva el inicio rápido, que puede impedir que suene.

El original queda en `C:\ArkanoidOS Program Hub\SONIDO\original`.

Una actualización de Windows puede reponer el archivo original. La tarea programada `ArkanoidOS\Sonido de inicio` lo revisa dos minutos después de cada arranque; en ese caso, el sonido de Windows se oye una vez y el de ArkanoidOS vuelve en el arranque siguiente. `sfc /scannow` también lo repone.

## Cambiar el sonido

Reemplaza `src/comun/Executables/Sonido/ArkanoidOS_Startup_Sound.wav` por otro WAV PCM y vuelve a construir.

## Volver al sonido de Windows

`SonidoInicio.ps1 -Restaurar` devuelve el archivo original, pero necesita permisos de TrustedInstaller. Desde PowerShell como administrador es más sencillo:

```powershell
Unregister-ScheduledTask -TaskPath '\ArkanoidOS\' -TaskName 'Sonido de inicio' -Confirm:$false
sfc.exe /scannow
```
