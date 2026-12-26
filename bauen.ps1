# Baut die Release-Dateien der Sprachausgabe aus den Originalquellen nach dist\.
#
#   powershell -ExecutionPolicy Bypass -File bauen.ps1
#
# Lädt Piper (offizielles Windows-Release, unverändert), die Stimme und den Quellcode genau dieser Versionen,
# prüft alle Downloads gegen feste SHA-256-Prüfsummen (soweit die Quelle unveränderlich ist) und packt:
#   dist\stw-geo-map-sprachausgabe-windows-x64.zip   Programm, Stimme, Lizenzen (so liefert STW Geo Map es aus)
#   dist\piper-2023.11.14-2.zip                       Quellcode Piper
#   dist\piper-phonemize-fccd4f33.zip                 Quellcode piper-phonemize
#   dist\espeak-ng-0f65aa30.zip                       Quellcode espeak-ng (GPL-3)
#   dist\SHA256SUMS.txt
# Benötigt Windows 10/11 (PowerShell 5.1, tar.exe).

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Piper = '2023.11.14-2'
$Phonemize = 'fccd4f335aa68ac0b72600822f34d84363daa2bf'
$Espeak = '0f65aa301e0d6bae5e172cc74197d32a6182200f'
$Stimme = 'de_DE-audio_book-medium'

$Downloads = @(
  @{ Url = "https://github.com/rhasspy/piper/releases/download/$Piper/piper_windows_amd64.zip"; Datei = 'piper_windows_amd64.zip'; Sha = 'f3c58906402b24f3a96d92145f58acba6d86c9b5db896d207f78dc80811efcea' },
  @{ Url = "https://huggingface.co/domoskanonos/piper-tts-models-de/resolve/main/$Stimme.onnx"; Datei = "$Stimme.onnx"; Sha = 'e29ad1c45a3159ace16aabcde106b0b1983bcea4cf05034019ff576b4e9e4e51' },
  @{ Url = "https://huggingface.co/domoskanonos/piper-tts-models-de/resolve/main/$Stimme.onnx.json"; Datei = "$Stimme.onnx.json"; Sha = 'c0af958d1117bd84fe746e750d9cb175f4720b1977c7ced7f3402071fd4b4cf3' },
  # Quellcode-Archive erzeugt GitHub bei Bedarf; ihre Prüfsumme ist nicht garantiert stabil, der Inhalt schon
  @{ Url = "https://github.com/rhasspy/piper/archive/refs/tags/$Piper.zip"; Datei = "piper-$Piper.zip"; Sha = $null },
  @{ Url = "https://github.com/rhasspy/piper-phonemize/archive/$Phonemize.zip"; Datei = "piper-phonemize-$($Phonemize.Substring(0, 8)).zip"; Sha = $null },
  @{ Url = "https://github.com/rhasspy/espeak-ng/archive/$Espeak.zip"; Datei = "espeak-ng-$($Espeak.Substring(0, 8)).zip"; Sha = $null }
)

$Hier = Split-Path -Parent $MyInvocation.MyCommand.Path
$Laden = Join-Path $Hier 'dist\downloads'
$Dist = Join-Path $Hier 'dist'
$Paket = Join-Path $Dist 'paket'
$Tar = Join-Path $env:SystemRoot 'System32\tar.exe'
New-Item -ItemType Directory -Force $Laden | Out-Null

function Get-Sha256([string]$Pfad) { (Get-FileHash -Algorithm SHA256 $Pfad).Hash.ToLowerInvariant() }

foreach ($d in $Downloads) {
  $ziel = Join-Path $Laden $d.Datei
  if (-not ((Test-Path $ziel) -and $d.Sha -and (Get-Sha256 $ziel) -eq $d.Sha)) {
    Write-Host "Lade $($d.Url)"
    Invoke-WebRequest -UseBasicParsing -Uri $d.Url -OutFile $ziel
  }
  if ($d.Sha) {
    $ist = Get-Sha256 $ziel
    if ($ist -ne $d.Sha) { throw "Prüfsumme von $($d.Datei) stimmt nicht: $ist statt $($d.Sha)" }
  }
}

# Paket zusammenstellen: piper\ (unverändert), stimme\, lizenzen\, DRITTSOFTWARE.txt, version.json
if (Test-Path $Paket) { Remove-Item -Recurse -Force $Paket }
New-Item -ItemType Directory -Force (Join-Path $Paket 'stimme') | Out-Null
& $Tar -xf (Join-Path $Laden 'piper_windows_amd64.zip') -C $Paket
if ($LASTEXITCODE -ne 0) { throw 'Entpacken von Piper fehlgeschlagen' }
Copy-Item (Join-Path $Laden "$Stimme.onnx"), (Join-Path $Laden "$Stimme.onnx.json") (Join-Path $Paket 'stimme')
Copy-Item -Recurse (Join-Path $Hier 'lizenzen') $Paket
Copy-Item (Join-Path $Hier 'DRITTSOFTWARE.txt') $Paket
$version = [ordered]@{ piper = $Piper; stimme = $Stimme; phonemize = $Phonemize; espeak = $Espeak }
[IO.File]::WriteAllText((Join-Path $Paket 'version.json'), ($version | ConvertTo-Json))

$Zip = Join-Path $Dist 'stw-geo-map-sprachausgabe-windows-x64.zip'
if (Test-Path $Zip) { Remove-Item -Force $Zip }
Push-Location $Paket
try {
  & $Tar -a -cf $Zip piper stimme lizenzen DRITTSOFTWARE.txt version.json
  if ($LASTEXITCODE -ne 0) { throw 'Packen fehlgeschlagen' }
} finally { Pop-Location }

foreach ($d in $Downloads | Select-Object -Skip 3) { Copy-Item -Force (Join-Path $Laden $d.Datei) $Dist }

$summen = Get-ChildItem $Dist -File -Filter *.zip | Sort-Object Name | ForEach-Object { "$(Get-Sha256 $_.FullName)  $($_.Name)" }
[IO.File]::WriteAllText((Join-Path $Dist 'SHA256SUMS.txt'), (($summen -join "`n") + "`n"))
Write-Host ''
Write-Host 'Fertig. Release-Dateien in dist\:'
$summen | ForEach-Object { Write-Host "  $_" }
