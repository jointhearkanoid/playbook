<#
Pone el sonido de inicio de ArkanoidOS dentro de Windows, igual que Winaero Tweaker pero sin él.
El sonido es el recurso WAVE 5080 de imageres.dll (hasta 1809) o de imageres.dll.mun (desde 1903).
Se modifica una copia del archivo de este mismo equipo y se intercambian los nombres. Así funciona con
el archivo en uso, sin modo seguro, y el original del almacén de componentes (WinSxS) queda intacto.

  -Reparar     lo vuelve a aplicar si una actualización de Windows lo quitó (lo usa la tarea programada)
  -Restaurar   devuelve el sonido original de Windows
  -Archivo     solo para pruebas: trabaja sobre ese archivo y no toca el registro ni las tareas
#>
param([switch]$Reparar, [switch]$Restaurar, [string]$Archivo, [string]$Carpeta = "$env:SystemDrive\ArkanoidOS Program Hub\SONIDO")
$ErrorActionPreference = 'Stop'
$prueba = [bool]$Archivo

Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
public static class SonidoArkanoid {
    const string K = "kernel32.dll", A = "advapi32.dll";
    [DllImport(K, CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr BeginUpdateResource(string f, bool borrar);
    [DllImport(K, CharSet = CharSet.Unicode, SetLastError = true)] static extern bool UpdateResource(IntPtr h, string tipo, IntPtr id, ushort idioma, byte[] datos, uint n);
    [DllImport(K, SetLastError = true)] static extern bool EndUpdateResource(IntPtr h, bool descartar);
    [DllImport(K, CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr LoadLibraryEx(string f, IntPtr z, uint modo);
    [DllImport(K)] static extern bool FreeLibrary(IntPtr h);
    [DllImport(K, CharSet = CharSet.Unicode)] static extern IntPtr FindResourceEx(IntPtr h, string tipo, IntPtr id, ushort idioma);
    [DllImport(K)] static extern uint SizeofResource(IntPtr h, IntPtr r);
    [DllImport(K)] static extern IntPtr LoadResource(IntPtr h, IntPtr r);
    [DllImport(K)] static extern IntPtr LockResource(IntPtr r);
    [DllImport(K, CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateFile(string f, uint acceso, uint compartir, IntPtr s, uint modo, uint opciones, IntPtr t);
    [DllImport(K, SetLastError = true)] static extern bool SetFileInformationByHandle(IntPtr h, int clase, IntPtr datos, uint n);
    [DllImport(K)] static extern bool CloseHandle(IntPtr h);
    [DllImport(K)] static extern IntPtr GetCurrentProcess();
    [DllImport(A, SetLastError = true)] static extern bool OpenProcessToken(IntPtr p, uint acceso, out IntPtr t);
    [DllImport(A, CharSet = CharSet.Unicode, SetLastError = true)] static extern bool LookupPrivilegeValue(string s, string n, out long luid);
    [StructLayout(LayoutKind.Sequential, Pack = 4)] struct Privilegio { public uint Cuantos; public long Luid; public uint Atributos; }
    [DllImport(A, SetLastError = true)] static extern bool AdjustTokenPrivileges(IntPtr t, bool todos, ref Privilegio p, uint n, IntPtr a, IntPtr b);

    static readonly IntPtr Id = (IntPtr)5080;
    const ushort Idioma = 1033;

    // Permite renombrar archivos de TrustedInstaller sin cambiar su propietario ni sus permisos
    public static void Privilegios() {
        IntPtr t; if (!OpenProcessToken(GetCurrentProcess(), 0x28, out t)) return;
        foreach (string n in new[] { "SeRestorePrivilege", "SeBackupPrivilege", "SeTakeOwnershipPrivilege" }) {
            Privilegio p = new Privilegio(); p.Cuantos = 1; p.Atributos = 2;
            if (LookupPrivilegeValue(null, n, out p.Luid)) AdjustTokenPrivileges(t, false, ref p, 0, IntPtr.Zero, IntPtr.Zero);
        }
        CloseHandle(t);
    }
    public static byte[] Leer(string f) {
        IntPtr h = LoadLibraryEx(f, IntPtr.Zero, 2); // solo datos: no ejecuta nada
        if (h == IntPtr.Zero) throw new Win32Exception();
        try {
            IntPtr r = FindResourceEx(h, "WAVE", Id, Idioma);
            if (r == IntPtr.Zero) return null;
            byte[] b = new byte[SizeofResource(h, r)];
            Marshal.Copy(LockResource(LoadResource(h, r)), b, 0, b.Length);
            return b;
        } finally { FreeLibrary(h); }
    }
    public static void Escribir(string f, byte[] wav) {
        IntPtr h = BeginUpdateResource(f, false);
        if (h == IntPtr.Zero) throw new Win32Exception();
        if (!UpdateResource(h, "WAVE", Id, Idioma, wav, (uint)wav.Length)) { Win32Exception e = new Win32Exception(); EndUpdateResource(h, true); throw e; }
        if (!EndUpdateResource(h, false)) throw new Win32Exception();
    }
    public static void Renombrar(string de, string a) {
        IntPtr h = CreateFile(de, 0x00110000, 7, IntPtr.Zero, 3, 0x02000000, IntPtr.Zero); // DELETE | SYNCHRONIZE, con privilegio de restauración
        if (h == (IntPtr)(-1)) throw new Win32Exception();
        byte[] nombre = System.Text.Encoding.Unicode.GetBytes(a);
        int raiz = IntPtr.Size, largo = IntPtr.Size * 2, texto = largo + 4, total = texto + nombre.Length + 2;
        IntPtr p = Marshal.AllocHGlobal(total);
        try {
            for (int i = 0; i < total; i++) Marshal.WriteByte(p, i, 0);
            Marshal.WriteInt32(p, largo, nombre.Length);
            Marshal.Copy(nombre, 0, (IntPtr)(p.ToInt64() + texto), nombre.Length);
            if (!SetFileInformationByHandle(h, 3, p, (uint)total)) throw new Win32Exception();
        } finally { Marshal.FreeHGlobal(p); CloseHandle(h); }
    }
}
'@

function Get-Huella([byte[]]$b) { if ($b) { [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($b)) } }

[SonidoArkanoid]::Privilegios()
if (-not $prueba) {
    $Archivo = "$env:SystemRoot\SystemResources\imageres.dll.mun"
    if (-not (Test-Path $Archivo)) { $Archivo = "$env:SystemRoot\System32\imageres.dll" }
}
$respaldo = Join-Path $Carpeta 'original'
$nombre = Split-Path $Archivo -Leaf
$version = [string](Get-Item $Archivo).VersionInfo.FileVersionRaw
$original = Join-Path $respaldo "$version-$nombre"
$nuevo = Join-Path $respaldo "nuevo-$nombre"   # mismo disco que Windows, para poder intercambiarlos

if (-not $Reparar -and -not $Restaurar) {
    New-Item -ItemType Directory $respaldo -Force | Out-Null
    Copy-Item '.\Sonido\ArkanoidOS_Startup_Sound.wav' "$Carpeta\Inicio.wav" -Force
    Copy-Item $PSCommandPath "$Carpeta\SonidoInicio.ps1" -Force
}

# Deja $nuevo en el lugar de $Archivo y guarda el actual en $destinoActual
function Switch-Archivo([string]$destinoActual) {
    Set-Acl $nuevo (Get-Acl $Archivo)
    [SonidoArkanoid]::Renombrar($Archivo, $destinoActual)
    try { [SonidoArkanoid]::Renombrar($nuevo, $Archivo) }
    catch { [SonidoArkanoid]::Renombrar($destinoActual, $Archivo); throw }
}

try {
    if (Test-Path $nuevo) { Remove-Item $nuevo -Force }
    if ($Restaurar) {
        if (-not (Test-Path $original)) { throw "No hay copia del original para la versión $version. Ejecuta: sfc /scannow" }
        if (-not $prueba) { Unregister-ScheduledTask -TaskPath '\ArkanoidOS\' -TaskName 'Sonido de inicio' -Confirm:$false -ErrorAction SilentlyContinue }
        Copy-Item $original $nuevo
        Switch-Archivo (Join-Path $respaldo ('retirado-{0:yyyyMMddHHmmss}-{1}' -f (Get-Date), $nombre))
        Write-Host 'Sonido original de Windows restaurado.'
        exit 0
    }

    $wav = [IO.File]::ReadAllBytes("$Carpeta\Inicio.wav")
    $actual = [SonidoArkanoid]::Leer($Archivo)
    if (-not $actual) { throw "$Archivo no contiene el sonido de inicio" }
    if ((Get-Huella $actual) -eq (Get-Huella $wav)) {
        Write-Host 'El sonido de ArkanoidOS ya está puesto.'
    } else {
        Copy-Item $Archivo $nuevo
        [SonidoArkanoid]::Escribir($nuevo, $wav)
        if ((Get-Huella ([SonidoArkanoid]::Leer($nuevo))) -ne (Get-Huella $wav)) { throw 'La copia modificada no contiene el sonido correcto' }
        # La misma versión puede repetirse si alguien ejecutó sfc
        $guardar = $original
        if (Test-Path $original) { $guardar = Join-Path $respaldo ('retirado-{0:yyyyMMddHHmmss}-{1}' -f (Get-Date), $nombre) }
        Switch-Archivo $guardar
        Write-Host "Sonido de inicio puesto en $Archivo. Sonará en el próximo arranque."
    }
} catch {
    Write-Host "No se pudo cambiar el sonido de inicio: $($_.Exception.Message)"
    if (Test-Path $nuevo) { Remove-Item $nuevo -Force -ErrorAction SilentlyContinue }
    exit 1
}
# Archivos retirados que ya no están en uso
Get-ChildItem $respaldo -Filter 'retirado-*' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
if ($prueba) { exit 0 }

function Set-Dword([string]$clave, [string]$valor, [int]$dato) {
    if (-not (Test-Path $clave)) { New-Item $clave -Force | Out-Null }
    New-ItemProperty $clave -Name $valor -Value $dato -PropertyType DWord -Force | Out-Null
}
$cv = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion'
Set-Dword "$cv\Authentication\LogonUI\BootAnimation" DisableStartupSound 0           # Windows 10
Set-Dword "$cv\EditionOverrides" UserSetting_DisableStartupSound 0                   # Windows 11
Remove-ItemProperty "$cv\Policies\System" -Name DisableStartupSound -ErrorAction SilentlyContinue
# Con el inicio rápido, Windows reanuda en vez de arrancar y el sonido puede no oírse
Set-Dword 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' HiberbootEnabled 0

if (-not $Reparar) {
    $accion = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Carpeta\SonidoInicio.ps1`" -Reparar"
    $disparador = New-ScheduledTaskTrigger -AtStartup
    $disparador.Delay = 'PT2M'
    $ajustes = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
    # Solo TrustedInstaller puede escribir en SystemResources; SYSTEM queda como alternativa
    foreach ($cuenta in 'NT SERVICE\TrustedInstaller', 'S-1-5-18') {
        try {
            $quien = New-ScheduledTaskPrincipal -UserId $cuenta -LogonType ServiceAccount -RunLevel Highest
            Register-ScheduledTask -TaskPath '\ArkanoidOS\' -TaskName 'Sonido de inicio' -Action $accion -Trigger $disparador -Principal $quien -Settings $ajustes -Force `
                -Description 'Vuelve a poner el sonido de ArkanoidOS si una actualización de Windows lo quita.' -ErrorAction Stop | Out-Null
            Write-Host "Tarea de reparación registrada como $cuenta."
            break
        } catch { Write-Host "No se pudo registrar la tarea como ${cuenta}: $($_.Exception.Message)" }
    }
}
exit 0
