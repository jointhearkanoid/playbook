# Presets originales de ArkanoidOS

Recuperados del canal de changelogs. Las listas de NTLite y WinToolkit son de Plus, sobre una versión antigua de Windows Enterprise. Las capturas de Sophia Script y Win11Debloat son de Lite.

Aquellas herramientas quitaban componentes de una ISO. Un Playbook trabaja sobre un Windows ya instalado, así que desactiva o desinstala el equivalente cuando existe.

## Aplicado en todas las ediciones

| Preset | Cómo lo hace el Playbook |
|---|---|
| Tareas programadas de Sophia Script | Desactivadas. `XblGameSaveTask` va con las apps de Xbox |
| Grabación de acciones, modo Internet Explorer, Windows Media Player clásico, WordPad | Desinstalados |
| Fax y Scan, visor y escritor XPS, Quick Assist, realidad mixta, MSMQ, servicios TCP/IP simples | Desinstalados |
| Sticky Notes (opción marcada en Lite, Plus y VIP), Paint 3D, Journal, Power BI, app Escritorio remoto y apps promocionales de Win11Debloat | Desinstaladas |
| Office Hub, Solitario, OneNote, Skype, Contactos, Correo, Mapas, Alarmas, Cámara, Grabadora, Tu Teléfono, Zune Video, El Tiempo, Obtener ayuda, Consejos, Comentarios | Desinstaladas |
| Registro remoto, pagos y NFC, PC compartido, acceso asignado, infrarrojos, BranchCache, informe de errores | Servicios desactivados |
| Asistencia remota y servidor de Escritorio remoto | Conexiones entrantes desactivadas |
| Animación de la primera sesión, contraseña de imagen | Desactivadas |
| Windows Defender | Lo quita AME Wizard |
| OneDrive | Opción marcada |

## Pendiente de decidir

Las listas antiguas no coinciden con lo que hoy hace cada edición.

| Preset | Listas antiguas | Playbook actual |
|---|---|---|
| Paint y Terminal en Lite | Se quitan | Se conservan |
| Xbox en Plus | Se quita | Se conserva, con opción de quitarla |
| Recortes en Plus | Se quita | Se conserva |
| WSL en Plus | Se quita | Se conserva |
| DirectPlay y componentes heredados | Se quitan | Se activan, para juegos antiguos |

## No aplicado

| Preset | Motivo |
|---|---|
| Llamada a procedimiento remoto (RPC) | Windows no arranca sin ella |
| BitLocker | Quitarlo con la unidad cifrada puede dejar los datos inaccesibles |
| Windows Hello, servicio biométrico, tarjeta inteligente | Dejaría sin su forma de entrar a quien los usa |
| Teclado en pantalla y componentes de tableta | Hacen falta en equipos táctiles |
| Imprimir en PDF y servicios de impresión | Se usan a diario |
| Capture Picker | Lo usan programas que comparten o graban la pantalla |
| Cliente de Escritorio remoto (`mstsc`), Directorio activo, reconocimiento de voz, códecs Indeo y Cinepak, instalación manual, disquete, punto de servicio, temas adicionales, funciones multimedia, Enviar a, cachés de ayuda y solucionadores | Son paquetes del sistema: solo se quitan bien en frío, sobre la ISO |
| Media Center, Gadgets, SideShow, Virtual PC, juegos de Windows 7, Transferencia fácil, Tablet PC | Ya no existen en las versiones que admiten los Playbooks |
