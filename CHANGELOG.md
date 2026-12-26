# Cambios

## 15.1 (Canary)

### Nuevo
- La limpieza profunda funciona también en Windows 11 24H2, 25H2 y 26H2, incluida LTSC 2024 en Pro. En esas versiones no quita paquetes, porque Windows los repara: borra los archivos y servicios de telemetría, demostración y encuestas, bloquea sus programas y compacta el almacén de componentes tras reiniciar.
- En Lite, Plus y VIP se puede elegir si quitar Cámara y Notas rápidas. Vienen marcadas.

### Corregido
- OneDrive ya no se instala en las cuentas nuevas. Su desinstalación usa un script nuevo, sin una lista fija de claves que cambiaba con cada versión.
- Un ajuste de Internet Explorer activaba su programa de mejora de la experiencia en lugar de desactivarlo.

### Cambiado
- Los ajustes de Internet Explorer pasan de 58 a 11. Se quitan los del navegador, que ya se desinstala.
- La licencia pasa a CC BY-SA 4.0, la que usa ReviOS desde octubre de 2025. Los créditos están en `CREDITOS.txt`.

## 15.0

Primera versión con todas las ediciones construidas desde un solo código.

### Nuevo
- Compatibilidad con Windows 11 24H2, 25H2 y 26H2, y en Lite también con Windows 10 hasta 22H2.
- Pro admite Windows 11 Enterprise LTSC 2024.
- Se desactivan Copilot, Recall, Click to Do y los widgets, y se quitan las apps nuevas (Teams, Outlook, Dev Home, Copilot...).
- Ediciones VIP: un Playbook aparte por Mecenas, construido con los presets y archivos que envíe.
- Pantallas de opciones en AME Wizard. Las opciones que ya usaba el código (`remove-edge`, `remove-onedrive`, `configure-wallpaper`, `configure-lpv`) no se ofrecían en ninguna pantalla y nunca se ejecutaban.
- Punto de restauración antes de empezar.
- Windows Update a elección, manteniendo siempre la versión actual de Windows.
- Accesos a pantalla, personalización, sonido y aplicaciones en el Program Hub.
- Acceso al grupo de Telegram en #NaciónArkanoidOS.
- Presets originales recuperados: más tareas, servicios, características y apps promocionales. El detalle está en `docs/PRESETS.md`.
- `construir.ps1`, que revisa y empaqueta las ediciones.

### Corregido
- Los `playbook.conf` de Lite y Pro tenían una etiqueta mal cerrada y AME Wizard no los abría. A todos les faltaban campos obligatorios y el nombre no cabía en la ventana. Ahora se llaman "ArkOS Lite", "ArkOS Plus", etc.; el título completo sigue siendo ArkanoidOS.
- Errores de sangría y de comillas en las tareas, que impedían cargarlas.
- Los ajustes en `.bat` y `.reg` solo funcionaban en Windows Home y Pro, y escribían los del usuario en la cuenta equivocada. Ahora son acciones de AME para todos los usuarios.
- Patch My PC no aparecía en el Program Hub y su ruta era incorrecta. Se descarga la versión actual.
- Lite y Pro dejaban Windows Update a medias; Plus lo bloqueaba aunque debía conservarlo.
- Plus quitaba el reproductor multimedia, Xbox y WSL. Todas quitaban Recortes, Paint y Terminal, que según la documentación se conservan.
- La desinstalación de Edge, que desde 24H2 Windows bloqueaba.
- El archivo `hosts` del usuario se reemplazaba. Ahora se añade un bloque y se respetan sus entradas.
- El sonido de inicio de ArkanoidOS nunca se aplicaba: el script saltaba a una etiqueta `:gotAdmin` inexistente y terminaba. Ahora se pone dentro de `imageres.dll.mun` (o `imageres.dll` en 1809) de cada equipo, sin copiar el de otra versión, y se repone solo tras las actualizaciones. Ver `docs/SONIDO.md`.
- El menú Inicio y la barra de tareas conservaban los anclajes de las apps quitadas. El menú Inicio solo se preparaba para las cuentas nuevas; ahora también se vacía el de las que ya existen, si se deja marcada la opción.
- Lively Wallpaper pedía permisos y se abría a mitad de la instalación.
- Patch My PC no abría en equipos sin .NET 10. El Playbook instala ahora el .NET que pida.
- En Windows 11 24H2 y posteriores, el menú Inicio volvía a mostrar los anclajes de Microsoft (Outlook, Solitario, WhatsApp, Adobe Express, LinkedIn, Alarmas). Ahora se fijan una vez los de ArkanoidOS, y cada persona puede cambiarlos después.
- WhatsApp y Adobe Express se añaden a las apps que se quitan.
- Scripts que dependían de `wmic`, que ya no existe en las versiones recientes de Windows.

### Cambiado
- La eliminación de paquetes del sistema es opcional, viene desmarcada y ya no toca directivas de grupo, BitLocker, impresión, Centro de seguridad, .NET ni `sqmapi.dll`, que usa la recuperación de Windows.
- La compresión de memoria solo se apaga con 8 GB de RAM o más.
- Se quitaron ajustes de red contradictorios o sin efecto (`TcpWindowSize`, caché DNS de tamaño 1, MTU fija, `DhcpNameServer` vacío) y la directiva `RestrictCommunication`, que cortaba la comunicación de Windows con Internet.
- Los enlaces apuntan a arkanoidos.com y docs.arkanoidos.com.
