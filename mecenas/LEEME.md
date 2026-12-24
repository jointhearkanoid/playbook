# Ediciones VIP

Cada Mecenas recibe su propio Playbook: la edición Plus con sus presets y configuraciones. Git ignora todas las carpetas de aquí salvo la plantilla, así que sus datos no llegan al repositorio público.

1. Copia `_plantilla` con un nombre corto, por ejemplo `mecenas/juan`.
2. Rellénala con lo que te mandó:

| Dónde | Qué va | Qué hace el Playbook |
|---|---|---|
| `mecenas.json` | Su nombre y las opciones que quiere marcadas | Personaliza las pantallas de AME Wizard |
| `Fondos/` | Imágenes `.jpg` o `.png` | Las copia; `Fondo.jpg` queda como fondo de pantalla |
| `Programas/` | Instaladores `.msi` o `.exe` | Los instala. Cada `.exe` necesita un `.txt` con el mismo nombre y sus argumentos silenciosos |
| `Ajustes/` | Archivos `.reg` | Los convierte en acciones de AME; lo de `HKEY_CURRENT_USER` se aplica a todos los usuarios |
| `Archivos/Usuario/` | Presets de programas, con su ruta dentro del perfil. Ejemplo: `Documents/Rainmeter/Skins/MiSkin` | Los copia al perfil de cada usuario |
| `Archivos/Sistema/` | Archivos con su ruta desde `C:\` | Los copia ahí |
| `tareas.yml` | Cualquier otra acción de AME | La ejecuta al final |

3. Constrúyelo con `.\construir.ps1 -Mecenas juan`. Queda en `dist\vip`.

**Revisa lo que te manden antes de construir.** Todo se ejecuta con permisos de TrustedInstaller y sin Defender: un `.exe` o un `.reg` malicioso tendría control total del equipo.
