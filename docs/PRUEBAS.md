# Probar ArkanoidOS Pro en VMware Workstation

Pro se basa en tres versiones de Windows, y LTSC 2019 guarda el sonido de inicio en otro archivo, así que hay que probarlas todas:

| Máquina | Windows | Compilación | Archivo del sonido |
|---|---|---|---|
| A | Windows 10 Enterprise LTSC 2021 | 19044 | `imageres.dll.mun` |
| B | Windows 10 Enterprise LTSC 2019 | 17763 | `imageres.dll` |
| C | Windows 11 Enterprise LTSC 2024 | 26100 | `imageres.dll.mun` |

Los nombres de los menús son los de VMware Workstation Pro 26 en español. Si usas VirtualBox, mira la [tabla de equivalencias](#con-virtualbox).

Haz primero la A completa y después la B. La C se crea como cualquier máquina de Windows 11 (mira el final de esta guía). Con 8 GB de RAM, no enciendas dos a la vez. Cada una ocupa unos 25 GB con su instantánea; si te falta espacio, borra la A antes de crear la B.

## Resultados

| Edición | Windows | Resultado |
|---|---|---|
| Pro 15.0 | LTSC 2019 (17763) | Correcto, 23 de diciembre de 2026 |
| Pro 15.0 | LTSC 2021 (19044), con limpieza profunda | Correcto, 24 de diciembre de 2026 |
| Pro 15.0 | LTSC 2024 (26100) | Correcto, 26 de diciembre de 2026 |
| Lite 15.0 | Windows 10 22H2 (19045) | Correcto, 24 de diciembre de 2026 |
| Plus 15.0 | Windows 10 22H2 (19045) | Correcto, 24 de diciembre de 2026 |
| Lite 15.0 | Windows 11 | Correcto, 26 de diciembre de 2026 |
| Plus 15.0 | Windows 11 (26300) | Correcto, 26 de diciembre de 2026 |

La limpieza del menú Inicio y la barra de tareas está probada en Lite, Plus y Pro (LTSC 2024).

Sin probar todavía: las ediciones VIP.

## 1. Consigue las ISO

- **LTSC 2021:** Microsoft ofrece una evaluación de 90 días en el [Centro de evaluación](https://www.microsoft.com/es-es/evalcenter/evaluate-windows-10-enterprise). Elige **LTSC**, 64 bits y español.
- **LTSC 2019:** usa la ISO original que ya tengas. Puede que Microsoft ya no publique la evaluación. Evita las ISO modificadas: la prueba no serviría.

## 2. Crea la máquina virtual

### Cuánta memoria darle

La máquina virtual y tu PC comparten la misma RAM. Si le das demasiada, tu PC se queda sin memoria y se congela todo, también la máquina.

| RAM de tu PC | Memoria para la máquina |
|---|---|
| 8 GB | **3072 MB** |
| 16 GB o más | 4096 MB |

Antes de encenderla, cierra el navegador y los programas grandes. En el Administrador de tareas de tu PC debería haber unos 3,5 GB disponibles. Si no los hay ni con todo cerrado, reinicia tu PC.

### Máquina nueva

1. **Archivo > Nueva máquina virtual**, tipo **Típica**.
2. Elige instalar el sistema operativo **más adelante**, sin indicar la ISO todavía. Si la indicas aquí, VMware instala Windows por su cuenta, crea el usuario y puede pedirte una clave.
3. Sistema: **Microsoft Windows**, versión **Windows 10 x64**.
4. Disco: **120 GB**, como **archivo único**. No reserves todo el espacio: así crece según lo que use. Con un disco pequeño, una actualización acumulativa puede quedar mal instalada.
5. Abre **VM > Configuración** y ajusta lo siguiente. Después, en **CD/DVD**, elige la ISO y marca **Conectar al encender**.

### Ajustes, también para una máquina que ya tengas

Apágala del todo antes de cambiarlos. Una máquina suspendida no deja.

| En VM > Configuración | Valor |
|---|---|
| Memoria | Según la tabla de arriba |
| Procesadores | 2 en total |
| Procesadores > virtualizar Intel VT-x/EPT | Desmarcado |
| Pantalla > **Acelerar gráficos 3D** | Desmarcado: ahorra memoria y aquí no hace falta |
| **Tarjeta de sonido** | **Conectar al encender** y **Usar tarjeta de sonido predeterminada del host** |

Sin la tarjeta de sonido no oirás nada aunque el Playbook funcione.

Si reutilizas una máquina, tiene que ser un **Windows sin modificar** y de una de las dos compilaciones de la tabla del principio. Compruébalo con `winver`. Si no, crea una nueva.

## 3. Prepara Windows

1. Instala Windows y crea una **cuenta local**. En la red, elige "No tengo Internet" o "Unirse a un dominio".
2. Instala las **VMware Tools**: menú **VM > Instalar VMware Tools**. Si no arranca solo, abre la unidad de CD y ejecuta `setup.exe`. Reinicia.
3. Ejecuta **Windows Update** y reinicia hasta que no quede nada pendiente. AME no empieza con actualizaciones a medias. Las acumulativas tardan bastante: no apagues la máquina mientras se instalan.
4. Comprueba que el audio funciona: reproduce cualquier sonido dentro de la máquina.
5. En **VM > Configuración > Opciones > Carpetas compartidas**, elige **Siempre habilitado** y agrega la carpeta `ArkanoidOS-Playbooks` de tu PC como **Solo lectura**. En la máquina, abre `\\vmware-host\Shared Folders` en el Explorador y copia al escritorio:
   - `dist\ArkanoidOS-Pro-v15.0.apbx`
   - `pruebas\Comprobar.ps1`
6. Descarga AME Wizard desde [ameliorated.io](https://ameliorated.io) y descomprímelo.
7. **Si usas un portátil, enchúfalo.** AME exige corriente, y VMware puede pasarle a la máquina el estado de tu batería.

## 4. Crea la instantánea

Apaga la máquina desde Windows, no la suspendas: así la instantánea no guarda también la memoria y ocupa menos. Ve a **VM > Instantánea > Tomar instantánea** y llámala `Limpio`. Si algo sale mal, vuelves aquí en segundos con **VM > Instantánea > Revertir a instantánea**.

## 5. Aplica el Playbook

1. Abre AME Wizard y arrastra el `.apbx` a la columna izquierda.
2. Sigue los requisitos. AME se encarga de Defender; si Defender lo bloquea, sigue su [guía](https://docs.amelabs.net/using-ame/running-playbook.html).
3. En la primera prueba, **deja las opciones como vienen**. Comprueba que "Usar el sonido de inicio de ArkanoidOS" esté marcada.
4. Espera a que termine y reinicie. No toques nada mientras tanto.

## 6. Escucha

El sonido suena al aparecer la pantalla de bloqueo o de inicio de sesión, no en el escritorio. Prueba las dos formas:

- [ ] Suena al **reiniciar**.
- [ ] Suena al **apagar y volver a encender**.

## 7. Comprueba el resto

Espera tres minutos desde el arranque. Abre PowerShell **como administrador** en la máquina virtual y ejecuta:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\Comprobar.ps1"
```

Muestra cada punto como `OK` o `FALLA` y deja un `.zip` en el escritorio con los registros de AME. Revisa a mano lo que el script no puede ver:

- [ ] El menú Inicio, la búsqueda y Configuración se abren.
- [ ] El clic derecho en el escritorio muestra **ArkanoidOS Program Hub** y **#NaciónArkanoidOS**, con sus iconos.
- [ ] Los enlaces abren el navegador y Patch My PC se inicia.
- [ ] Se ve el fondo de ArkanoidOS.
- [ ] En Windows 11, el menú Inicio solo tiene los anclajes de ArkanoidOS. Si anclas o quitas una app y reinicias, el cambio se conserva.
- [ ] El menú Inicio no tiene mosaicos de apps quitadas, y la barra de tareas no tiene huecos.
- [ ] Hay Internet.

## 8. Simula una actualización de Windows

Una actualización puede devolver el sonido original. Para comprobar que ArkanoidOS lo repone solo, ejecuta como administrador:

```powershell
sfc.exe /scannow
```

1. Reinicia. Se oirá el sonido de Windows, y es lo esperado.
2. Espera tres minutos y vuelve a reiniciar.
3. - [ ] Suena otra vez el de ArkanoidOS.

Si sigue sonando el de Windows, ejecuta `Comprobar.ps1` de nuevo: la línea **Cuenta de la tarea** y el código de la tarea dirán por qué.

## 9. Si algo falla

Copia el `.zip` a tu PC antes de volver a la instantánea, porque al restaurarla se pierde. Puedes arrastrarlo desde la máquina a tu escritorio. Dentro están `resultado.txt` y los registros de AME. Pueden incluir el nombre de usuario de la máquina virtual, así que échales un vistazo antes de publicarlos.

| Síntoma | Qué mirar |
|---|---|
| Tu PC se congela o la máquina va a tirones | Baja la memoria a 3072 MB y cierra programas (paso 2) |
| El escritorio parpadea o se cierra antes de aplicar el Playbook | Una actualización acumulativa mal instalada: reinstala Windows con un disco de 120 GB |
| La red sale con una X roja | El servicio NAT de VMware en tu PC (ver abajo) |
| Ningún sonido, ni el de Windows | La tarjeta de sonido de VMware (paso 2) y el punto "Hay sonido" |
| Suena el de Windows | "Windows contiene el sonido de ArkanoidOS" y los registros de AME |
| Todo está en `OK` pero no suena | Sube el volumen dentro de la máquina, apágala del todo y enciéndela |
| AME rechaza el Playbook | La compilación: ejecuta `winver` y compárala con la tabla del principio |

### X roja en la red

Suele ser VMware, no Windows. Su servicio NAT se ejecuta en **tu PC** y puede fallar; entonces la máquina se queda como si le quitaran el cable. Compruébalo en tu PC:

```powershell
Get-Service "VMware NAT Service", VMnetDHCP
```

Si alguno sale como `Stopped`, abre PowerShell **como administrador** en tu PC, inícialo y reinicia la máquina virtual:

```powershell
Restart-Service "VMware NAT Service", VMnetDHCP
```

Si vuelve a fallar, en **VM > Configuración > Adaptador de red** elige **Puente**, que no usa ese servicio.

## Las demás ediciones

Los pasos son los mismos con `ArkanoidOS-Lite-v15.0.apbx` o `ArkanoidOS-Plus-v15.0.apbx`. Con Windows 11, elige **Windows 11 x64**. VMware pide cifrar la máquina para añadirle el TPM: guarda bien esa contraseña. Windows 11 necesita 4096 MB, demasiado para un PC de 8 GB; pruébalo en uno con más memoria.

## Con VirtualBox

Los pasos son los mismos; solo cambian los nombres. En un PC con 8 GB de RAM va mejor VMware.

| VMware | VirtualBox |
|---|---|
| Instalar el sistema más adelante | Omitir instalación desatendida |
| VMware Tools | Guest Additions, en el menú Dispositivos |
| Tarjeta de sonido | Configuración > Audio > Habilitar salida de audio, con Intel HD Audio |
| Carpetas compartidas en `\\vmware-host\Shared Folders` | Dispositivos > Carpetas compartidas, con automontaje |
| VM > Instantánea | Instantáneas > Tomar |
