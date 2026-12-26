# stw-geo-map-sprachausgabe

Sprachausgabe für die Bahnsteigansagen von **STW Geo Map**: [Piper](https://github.com/rhasspy/piper) 2023.11.14-2
mit der deutschen Stimme „Audio Book – German (DE) Medium“, dazu Lizenztexte und der vollständige Quellcode
genau der ausgelieferten Versionen.

Piper enthält [espeak-ng](https://github.com/rhasspy/espeak-ng), das unter der **GNU GPL Version 3** steht. Dieses
Repository stellt den zugehörigen Quellcode bereit (GPL-3 § 6) und dokumentiert, woraus das Paket besteht und wie
es entsteht.

## Wie STW Geo Map die Sprachausgabe nutzt

Die Sprachausgabe ist ein **eigenständiges Programm**. STW Geo Map startet `piper.exe` als separaten Prozess,
übergibt ihm über die Standardeingabe nur den Ansagetext und liest die erzeugte WAV-Datei. Es wird nichts davon in
STW Geo Map gelinkt oder eingebunden, und die Dateien sind unverändert. Das entspricht einer „Zusammenstellung“
(aggregate) im Sinne von GPL-3 § 5; die Lizenz von STW Geo Map selbst wird davon nicht berührt.

## Inhalt

| Bestandteil | Version | Lizenz |
|---|---|---|
| Piper (`piper.exe`) | [2023.11.14-2](https://github.com/rhasspy/piper/releases/tag/2023.11.14-2), offizielles Windows-Release, unverändert | MIT |
| piper-phonemize | Commit [`fccd4f33`](https://github.com/rhasspy/piper-phonemize/tree/fccd4f335aa68ac0b72600822f34d84363daa2bf) (2023-11-14) | MIT |
| espeak-ng (rhasspy-Fork) mit `espeak-ng-data` | Commit [`0f65aa30`](https://github.com/rhasspy/espeak-ng/tree/0f65aa301e0d6bae5e172cc74197d32a6182200f) (2023-09-13) | **GPL-3.0** |
| onnxruntime | 1.14.1 | MIT |
| libtashkeel (`libtashkeel_model.ort`) | aus dem Piper-Release | MIT |
| Stimme `de_DE-audio_book-medium` | von [domoskanonos](https://huggingface.co/domoskanonos/piper-tts-models-de), Grundlage [Thorsten-Voice/Piper](https://huggingface.co/Thorsten-Voice/Piper) | MIT |

Die Lizenztexte liegen in [`lizenzen/`](lizenzen), die Übersicht in [`DRITTSOFTWARE.txt`](DRITTSOFTWARE.txt).
Die Datei [`LICENSE`](LICENSE) (GPL-3.0) gilt für die Inhalte dieses Repositorys selbst (Skript, Texte).

## Release-Dateien

Unter [Releases](https://github.com/nkoepke/stw-geo-map-sprachausgabe/releases):

| Datei | Inhalt |
|---|---|
| `stw-geo-map-sprachausgabe-windows-x64.zip` | `piper/`, `stimme/`, `lizenzen/`, `DRITTSOFTWARE.txt`, `version.json` – so liefert STW Geo Map es unter `resources/piper` aus |
| `piper-2023.11.14-2.zip` | Quellcode Piper |
| `piper-phonemize-fccd4f33.zip` | Quellcode piper-phonemize |
| `espeak-ng-0f65aa30.zip` | Quellcode espeak-ng (GPL-3) |
| `SHA256SUMS.txt` | Prüfsummen der Dateien |

## Selbst bauen

Unter Windows 10/11:

```powershell
powershell -ExecutionPolicy Bypass -File bauen.ps1
```

Das Skript lädt alles aus den Originalquellen, prüft Piper und die Stimme gegen feste SHA-256-Prüfsummen und legt
die Release-Dateien in `dist\` ab:

| Download | SHA-256 |
|---|---|
| `piper_windows_amd64.zip` (2023.11.14-2) | `f3c58906402b24f3a96d92145f58acba6d86c9b5db896d207f78dc80811efcea` |
| `de_DE-audio_book-medium.onnx` | `e29ad1c45a3159ace16aabcde106b0b1983bcea4cf05034019ff576b4e9e4e51` |
| `de_DE-audio_book-medium.onnx.json` | `c0af958d1117bd84fe746e750d9cb175f4720b1977c7ced7f3402071fd4b4cf3` |

Die Quellcode-Archive erzeugt GitHub bei Bedarf aus den genannten Tags und Commits; ihr Inhalt ist fest, die
Prüfsumme des Archivs nicht garantiert. Das gepackte Paket kann sich je nach Packzeitpunkt in der Prüfsumme
unterscheiden, sein Inhalt ist derselbe.

## Ohne STW Geo Map verwenden

```powershell
echo "Auf Gleis eins fährt ein. Der ICE sechshundertzehn nach Düsseldorf." |
  .\piper\piper.exe --model .\stimme\de_DE-audio_book-medium.onnx --output_file ansage.wav
```
