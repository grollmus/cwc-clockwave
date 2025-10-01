# === Parameter ===
$jsonFile     = "../src/manifest.json"
$sourceFolder = "..\src"
$targetFolder   = "C:\Program Files\Siemens\Automation\Portal V19\Data\Hmi\CustomControls"  # Zielverzeichnis (lokal oder Netzlaufwerk)

# === JSON einlesen ===
if (-Not (Test-Path $jsonFile)) {
    Write-Error "Konfigurationsdatei '$jsonFile' nicht gefunden."
    exit 1
}

$jsonContent = Get-Content $jsonFile -Raw | ConvertFrom-Json
$guid = $jsonContent.control.identity.type
$guid = $guid -replace "^guid://", ""

# === Dynamischer filename ===
$filename  = "{${guid}}.zip"
$targetPath   = Join-Path $targetFolder $filename

# === Vorherige temporäre ZIP löschen (falls vorhanden) ===
if (Test-Path $targetPath) {
    Remove-Item $targetPath -Force
}

# === ZIP erstellen ===
if (-Not (Test-Path $sourceFolder)) {
    Write-Error "Quellordner '$sourceFolder' nicht gefunden."
    exit 1
}
Write-Host (Resolve-Path $sourceFolder).Path
Write-Host $targetPath

$zipFilePath = $targetPath

# ZIP-Datei vorbereiten
if (-not (Test-Path $zipFilePath)) {
    # Eine leere ZIP-Datei erzeugen
    
    # Leeren ZIP-Header erzeugen (22 Bytes)
    $zipHeader = [byte[]](0x50,0x4B,0x05,0x06) + (0..17 | ForEach-Object { [byte]0 })
    Set-Content -Path $zipFilePath -Value $zipHeader -Encoding Byte
    Start-Sleep -Milliseconds 500
}

# ZIP-Erstellung mit Shell.Application
$shellApp = New-Object -ComObject Shell.Application
$zip = $shellApp.NameSpace($zipFilePath)
$source = $shellApp.NameSpace((Resolve-Path $sourceFolder).Path)

if ($source -and $zip) {
    $zip.CopyHere($source.Items(), 0x10)  # 0x10 = keine Fortschrittsanzeige
    Start-Sleep -Seconds 2  # Warten, bis Kopiervorgang abgeschlossen ist
} else {
    Write-Error "Fehler beim Zugriff auf Quelle oder Ziel."
}