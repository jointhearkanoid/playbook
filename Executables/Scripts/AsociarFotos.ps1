# Pone el Visualizador de fotos como predeterminado para los usuarios NUEVOS. Windows protege la elección
# de los usuarios existentes, que deben elegirlo ellos en Configuración > Aplicaciones predeterminadas.
$ErrorActionPreference = 'Stop'
$ruta = "$env:SystemRoot\System32\OEMDefaultAssociations.xml"
if (-not (Test-Path $ruta)) { Write-Host 'No existe OEMDefaultAssociations.xml; se omite.'; exit 0 }
$clases = @{ '.bmp' = 'Bitmap'; '.dib' = 'Bitmap'; '.jfif' = 'JFIF'; '.jpe' = 'Jpeg'; '.jpeg' = 'Jpeg'; '.jpg' = 'Jpeg'
    '.jxr' = 'Wdp'; '.png' = 'Png'; '.tif' = 'Tiff'; '.tiff' = 'Tiff'; '.wdp' = 'Wdp' }
$xml = New-Object Xml.XmlDocument
$xml.Load($ruta)
foreach ($ext in $clases.Keys) {
    foreach ($viejo in @($xml.DocumentElement.SelectNodes("Association[@Identifier='$ext']"))) { [void]$xml.DocumentElement.RemoveChild($viejo) }
    $nodo = $xml.CreateElement('Association')
    $nodo.SetAttribute('Identifier', $ext)
    $nodo.SetAttribute('ProgId', "PhotoViewer.FileAssoc.$($clases[$ext])")
    $nodo.SetAttribute('ApplicationName', 'Windows Photo Viewer')
    [void]$xml.DocumentElement.AppendChild($nodo)
}
$xml.Save($ruta)
