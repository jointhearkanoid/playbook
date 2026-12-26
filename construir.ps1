<#
.SYNOPSIS
    Construye los Playbooks de ArkanoidOS (.apbx) para AME Wizard.
.EXAMPLE
    .\construir.ps1                       # Lite, Plus y Pro
    .\construir.ps1 -Edicion lite, pro    # solo Lite y Pro
    .\construir.ps1 -Mecenas juan         # la VIP de mecenas\juan, en dist\vip
#>
[CmdletBinding()]
param(
    [ValidateSet('lite', 'plus', 'pro')][string[]]$Edicion = @('lite', 'plus', 'pro'),
    [ValidatePattern('^\d+(\.\d+){0,2}$')][string]$Version = '15.1',
    [ValidatePattern('^[\w-]+$')][string]$Mecenas,
    [string]$SieteZip = "$env:ProgramFiles\7-Zip\7z.exe"
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase
$nombres = @{ lite = 'Lite'; plus = '+ (Plus)'; pro = 'Pro'; vip = 'VIP' }
$archivos = @{ lite = 'Lite'; plus = 'Plus'; pro = 'Pro'; vip = 'VIP' }
$src = Join-Path $PSScriptRoot 'src'
$salida = Join-Path $PSScriptRoot 'dist'
$utf8 = New-Object Text.UTF8Encoding($false)
if (-not (Test-Path $SieteZip)) { throw "No se encontró 7-Zip en '$SieteZip'. Instálalo o indica la ruta con -SieteZip." }

# Convierte un archivo .reg en acciones de AME, que aplican HKEY_CURRENT_USER a todos los usuarios
function ConvertFrom-Reg([string]$ruta) {
    $comillas = { param($t) "'" + $t.Replace("'", "''") + "'" }
    $sinEscape = { param($t) [regex]::Replace($t, '\\(["\\])', '$1') }
    $raices = @{ HKEY_LOCAL_MACHINE = 'HKLM'; HKEY_CURRENT_USER = 'HKCU'; HKEY_CLASSES_ROOT = 'HKCR'; HKEY_USERS = 'HKU' }
    $texto = [regex]::Replace([IO.File]::ReadAllText($ruta), '\\\r?\n\s*', '')
    $clave = $null
    foreach ($linea in $texto -split '\r?\n') {
        $linea = $linea.Trim()
        if (-not $linea -or $linea.StartsWith(';') -or $linea -match '^(Windows Registry Editor|REGEDIT4)') { continue }
        if ($linea -match '^\[(-?)(HKEY_[A-Z_]+)(.*)\]$') {
            $borrar = $Matches[1]; $raizReg = $Matches[2]; $resto = $Matches[3]
            if (-not $raices[$raizReg]) { throw "$(Split-Path $ruta -Leaf): no se admite $raizReg" }
            $clave = & $comillas ($raices[$raizReg] + $resto)
            "  - !registryKey: {path: $clave, operation: $(if ($borrar) { 'delete' } else { 'add' })}"
            continue
        }
        if ($clave -and $linea -match '^(@|"((?:[^"\\]|\\.)*)")\s*=\s*(.*)$') {
            $nombre = if ($Matches[1] -eq '@') { "''" } else { & $comillas (& $sinEscape $Matches[2]) }
            $dato = $Matches[3]
            $inicio = "  - !registryValue: {path: $clave, value: $nombre"
            if ($dato -eq '-') { "$inicio, operation: delete}"; continue }
            if ($dato -match '^"(.*)"$') { "$inicio, type: REG_SZ, data: $(& $comillas (& $sinEscape $Matches[1]))}"; continue }
            if ($dato -match '^dword:([0-9a-f]{1,8})$') { "$inicio, type: REG_DWORD, data: '$([Convert]::ToUInt32($Matches[1], 16))'}"; continue }
            if ($dato -match '^hex(?:\(([0-9a-f]+)\))?:([0-9a-f, ]*)$') {
                $tipo = $Matches[1]; $hex = $Matches[2] -replace '[, ]', ''
                $bytes = [byte[]]@(for ($i = 0; $i -lt $hex.Length; $i += 2) { [Convert]::ToByte($hex.Substring($i, 2), 16) })
                if (-not $tipo -or $tipo -eq '3') { "$inicio, type: REG_BINARY, data: '$($hex.ToUpper())'}"; continue }
                if ($tipo -eq '2') { "$inicio, type: REG_EXPAND_SZ, data: $(& $comillas ([Text.Encoding]::Unicode.GetString($bytes).TrimEnd([char]0)))}"; continue }
                if ($tipo -eq '7') { "$inicio, type: REG_MULTI_SZ, data: $(& $comillas ([Text.Encoding]::Unicode.GetString($bytes).TrimEnd([char]0).Replace([string][char]0, '\0')))}"; continue }
                if ($tipo -eq 'b') { "$inicio, type: REG_QWORD, data: '$([BitConverter]::ToUInt64($bytes, 0))'}"; continue }
            }
        }
        throw "$(Split-Path $ruta -Leaf): no se entiende la línea '$linea'"
    }
}

# Añade a la obra lo que mandó el Mecenas y devuelve las marcas que se reemplazan en los textos
function Add-Mecenas([string]$carpeta, [string]$raiz) {
    $datos = [IO.File]::ReadAllText("$carpeta\mecenas.json") | ConvertFrom-Json
    if (-not $datos.nombre) { throw 'A mecenas.json le falta el nombre.' }
    foreach ($sub in 'Fondos', 'Programas', 'Archivos') {
        if (Get-ChildItem "$carpeta\$sub" -Recurse -File -ErrorAction SilentlyContinue | Where-Object Name -ne '.gitkeep') {
            New-Item -ItemType Directory "$raiz\Executables\VIP" -Force | Out-Null
            Copy-Item "$carpeta\$sub" "$raiz\Executables\VIP" -Recurse
        }
    }
    Get-ChildItem "$raiz\Executables" -Recurse -Force -Filter .gitkeep | Remove-Item -Force
    foreach ($exe in Get-ChildItem "$carpeta\Programas" -Filter *.exe -ErrorAction SilentlyContinue) {
        if (-not (Test-Path ([IO.Path]::ChangeExtension($exe.FullName, '.txt')))) { throw "Falta el .txt con los argumentos silenciosos de $($exe.Name)." }
    }
    $yml = @('---', 'title: Ajustes del Mecenas', 'description: Generado a partir de sus archivos .reg', 'privilege: TrustedInstaller', 'actions:',
        "  - !writeStatus: {status: 'Aplicando tus ajustes'}")
    foreach ($reg in Get-ChildItem "$carpeta\Ajustes" -Filter *.reg -ErrorAction SilentlyContinue) { $yml += "  # $($reg.Name)"; $yml += ConvertFrom-Reg $reg.FullName }
    [IO.File]::WriteAllLines("$raiz\Configuration\Tasks\vip-ajustes.yml", [string[]]$yml, $utf8)
    Copy-Item "$carpeta\tareas.yml" "$raiz\Configuration\Tasks\vip-tareas.yml"

    $conf = New-Object Xml.XmlDocument
    $conf.PreserveWhitespace = $true
    $conf.Load("$raiz\playbook.conf")
    foreach ($cambio in @{ lista = $datos.marcar; valor = 'true' }, @{ lista = $datos.desmarcar; valor = 'false' }) {
        foreach ($o in $cambio.lista) {
            $nodo = $conf.SelectSingleNode("//CheckboxOption[Name='$o']")
            if (-not $nodo) { throw "mecenas.json menciona la opción '$o', que no existe." }
            $nodo.SetAttribute('IsChecked', $cambio.valor)
        }
    }
    if ($datos.actualizaciones) {
        if (-not $conf.SelectSingleNode("//RadioOption[Name='$($datos.actualizaciones)']")) { throw "mecenas.json pide '$($datos.actualizaciones)', que no existe." }
        $conf.SelectSingleNode('//RadioPage').SetAttribute('DefaultOption', $datos.actualizaciones)
    }
    $conf.Save("$raiz\playbook.conf")
    # Identificador propio y estable, para que AME no confunda las VIP entre sí
    $md5 = [Security.Cryptography.MD5]::Create()
    $id = New-Object Guid (, $md5.ComputeHash([Text.Encoding]::UTF8.GetBytes('ArkanoidOS-VIP-' + (Split-Path $carpeta -Leaf).ToLower())))
    return @{ '{{MECENAS}}' = [Security.SecurityElement]::Escape($datos.nombre); '{{ID}}' = [string]$id }
}

# Sin estas apps fallan el menú Inicio, el inicio de sesión, la búsqueda o Configuración
$esenciales = 'MicrosoftWindows.Client.CBS', 'MicrosoftWindows.Client.Core', 'MicrosoftWindows.Client.FileExp', 'MicrosoftWindows.Client.OOBE',
    'MicrosoftWindows.Client.Photon', 'MicrosoftWindows.UndockedDevKit', 'Microsoft.Windows.StartMenuExperienceHost',
    'Microsoft.Windows.ShellExperienceHost', 'Microsoft.Windows.Search', 'Microsoft.Windows.CloudExperienceHost', 'Microsoft.AAD.BrokerPlugin',
    'Microsoft.AccountsControl', 'Microsoft.LockApp', 'Microsoft.CredDialogHost', 'windows.immersivecontrolpanel', 'Windows.PrintDialog',
    'Windows.CBSPreview', 'Microsoft.UI.Xaml.CBS', 'Microsoft.WindowsAppRuntime.CBS', 'Microsoft.VCLibs.140.00', 'Microsoft.DesktopAppInstaller'

function Test-Playbook([string]$raiz) {
    $errores = New-Object Collections.Generic.List[string]
    $xml = New-Object Xml.XmlDocument
    $xml.Load("$raiz\playbook.conf")
    $opciones = @($xml.SelectNodes('//Options/*/Name') | ForEach-Object { $_.InnerText })
    # AME Wizard rechaza el Playbook si estos textos no caben en su ventana (Segoe UI)
    foreach ($limite in @{ Campo = 'Name'; Letra = 14.5; Ancho = 97 }, @{ Campo = 'Username'; Letra = 13; Ancho = 100 }) {
        $texto = $xml.SelectSingleNode("/Playbook/$($limite.Campo)").InnerText
        $medida = New-Object Windows.Media.FormattedText($texto, [Globalization.CultureInfo]::InvariantCulture, 'LeftToRight',
            (New-Object Windows.Media.Typeface('Segoe UI')), $limite.Letra, [Windows.Media.Brushes]::Black)
        if ($medida.Width -gt $limite.Ancho) { $errores.Add("$($limite.Campo) '$texto' es demasiado largo para AME Wizard") }
    }
    $usadas = @{}
    $vistos = @{}
    $cola = New-Object Collections.Queue
    $cola.Enqueue('main.yml')
    while ($cola.Count) {
        $relativa = $cola.Dequeue()
        if ($vistos[$relativa]) { continue }
        $vistos[$relativa] = $true
        $ruta = "$raiz\Configuration\$relativa"
        if (-not (Test-Path -LiteralPath $ruta)) { $errores.Add("Falta la tarea $relativa"); continue }
        $n = 0
        foreach ($linea in [IO.File]::ReadAllLines($ruta)) {
            $n++
            if ($linea -match '^\s*#') { continue }
            $donde = "${relativa}:$n"
            if ($linea -match "!task: \{path: '([^']+)'") { $cola.Enqueue($Matches[1]) }
            foreach ($m in [regex]::Matches($linea, "\boption: ['""]([^'""]+)['""]")) {
                $o = $m.Groups[1].Value.TrimStart('!'); $usadas[$o] = $true
                if ($o -notin $opciones) { $errores.Add("$donde usa la opción '$o', que playbook.conf no ofrece") }
            }
            if ($linea -match 'REG_DWORD' -and $linea -notmatch "data: '\d+'") { $errores.Add("$donde tiene un REG_DWORD que no es decimal") }
            if ($linea -match "!appx: \{.*name: '([^']+)'" -and $linea -notmatch 'operation: clearCache') {
                $patron = $linea -replace ".*name: '([^']+)'.*", '$1'
                foreach ($app in $esenciales) { if ($app -like $patron) { $errores.Add("$donde quitaría $app, que Windows necesita") } }
            }
            if ($linea -match "value: '@'") { $errores.Add("$donde usa '@'; el valor predeterminado se escribe value: ''") }
            foreach ($m in [regex]::Matches($linea, '\.\\(Scripts\\\w+\.ps1)')) {
                if (-not (Test-Path "$raiz\Executables\$($m.Groups[1].Value)")) { $errores.Add("$donde llama a $($m.Groups[1].Value), que no existe") }
            }
            if ($linea -match '\{\{\w+\}\}') { $errores.Add("$donde tiene una marca sin reemplazar") }
        }
    }
    foreach ($o in $opciones) { if (-not $usadas[$o] -and $o -ne 'updates-auto') { $errores.Add("La opción '$o' no hace nada") } }
    foreach ($s in Get-ChildItem "$raiz\Executables" -Recurse -Filter *.ps1) {
        $fallos = $null
        [void][Management.Automation.Language.Parser]::ParseFile($s.FullName, [ref]$null, [ref]$fallos)
        foreach ($f in $fallos) { $errores.Add("$($s.Name):$($f.Extent.StartLineNumber) $($f.Message)") }
    }
    # Las tareas que esta edición no usa no se empaquetan
    Get-ChildItem "$raiz\Configuration" -Recurse -Filter *.yml |
        Where-Object { -not $vistos[$_.FullName.Substring("$raiz\Configuration\".Length)] } | Remove-Item
    return , $errores
}

New-Item -ItemType Directory $salida -Force | Out-Null
if ($Mecenas) {
    $carpetaMecenas = Join-Path $PSScriptRoot "mecenas\$Mecenas"
    if (-not (Test-Path "$carpetaMecenas\mecenas.json")) { throw "No existe mecenas\$Mecenas\mecenas.json. Copia mecenas\_plantilla con ese nombre." }
    $Edicion = @()
}
$ediciones = @($Edicion) + @(if ($Mecenas) { 'vip' })
foreach ($e in $ediciones) {
    $raiz = Join-Path $salida "obra\$e"
    if (Test-Path $raiz) { Remove-Item $raiz -Recurse -Force }
    New-Item -ItemType Directory $raiz -Force | Out-Null
    Copy-Item "$src\comun\*" $raiz -Recurse -Force
    Copy-Item "$src\ediciones\$e\*" $raiz -Recurse -Force
    Copy-Item "$PSScriptRoot\LICENSE-CC-BY-SA", "$PSScriptRoot\CREDITOS.txt" $raiz
    $marcas = @{ '{{EDICION}}' = $nombres[$e]; '{{VERSION}}' = $Version }
    if ($e -eq 'vip') { (Add-Mecenas $carpetaMecenas $raiz).GetEnumerator() | ForEach-Object { $marcas[$_.Key] = $_.Value } }
    foreach ($f in @(Get-ChildItem "$raiz\Configuration" -Recurse -Filter *.yml) + (Get-Item "$raiz\playbook.conf")) {
        $t = [IO.File]::ReadAllText($f.FullName)
        foreach ($m in $marcas.GetEnumerator()) { $t = $t.Replace($m.Key, $m.Value) }
        [IO.File]::WriteAllText($f.FullName, $t, $utf8)
    }
    $errores = Test-Playbook $raiz
    if ($errores.Count) { $errores | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }; throw "ArkanoidOS $($nombres[$e]) tiene $($errores.Count) error(es)." }

    $apbx = Join-Path $salida "ArkanoidOS-$($archivos[$e])-v$Version.apbx"
    if ($e -eq 'vip') {
        New-Item -ItemType Directory "$salida\vip" -Force | Out-Null
        $apbx = Join-Path $salida "vip\ArkanoidOS-VIP-v$Version-$Mecenas.apbx"
    }
    if (Test-Path $apbx) { Remove-Item $apbx }
    Push-Location $raiz
    try {
        # 'malte' es la contraseña que AME Wizard espera en todos los Playbooks
        & $SieteZip a -t7z -mx=7 -mhe=on -pmalte -bso0 -bsp0 $apbx '*'
        if ($LASTEXITCODE -ne 0) { throw "7-Zip terminó con el código $LASTEXITCODE" }
    } finally { Pop-Location }
    $hash = (Get-FileHash $apbx -Algorithm SHA256).Hash
    Write-Host ('{0,-34} {1,6:N1} MB  SHA256 {2}' -f (Split-Path $apbx -Leaf), ((Get-Item $apbx).Length / 1MB), $hash)
}
