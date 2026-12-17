<#
  Second Brain Starter - Einrichtung unter Windows 10/11

  Aufruf (normale PowerShell, NICHT als Administrator):
    powershell -ExecutionPolicy Bypass -File .\setup\setup.ps1 -Name "Max"

  Optionen:
    -VaultPath <Pfad>   Ziel-Ordner des Vaults (Standard: Dokumente\SecondBrain)
    -Name <Text>        dein Vorname, wird in AGENTS.md eingetragen
    -SkipInstall        nichts installieren, nur den Vault anlegen
    -NoApp              die ChatGPT/Codex-Desktop-App nicht installieren
    -NoCli              die Codex CLI (fuer Zeitplaene) nicht installieren

  Das Skript ueberschreibt nie vorhandene Dateien im Vault.
#>
[CmdletBinding()]
param(
  [string]$VaultPath = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SecondBrain'),
  [string]$Name = '',
  [switch]$SkipInstall,
  [switch]$NoApp,
  [switch]$NoCli
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Template = Join-Path $RepoRoot 'vault-template'
if (Test-Path $Template) { $Template = (Resolve-Path -LiteralPath $Template).Path }

function Step($text) { Write-Host "`n==> $text" -ForegroundColor Cyan }
function Ok($text)   { Write-Host "    OK: $text" -ForegroundColor Green }
function Warn($text) { Write-Host "    Hinweis: $text" -ForegroundColor Yellow }

function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
              [Environment]::GetEnvironmentVariable('Path', 'User')
}

function Install-WingetPackage($id, $label, $source = 'winget') {
  Write-Host "    installiere $label ..."
  $wingetArgs = @('install', '--id', $id, '-e', '--source', $source,
                  '--accept-package-agreements', '--accept-source-agreements', '--silent')
  & winget @wingetArgs | Out-Host
  # winget meldet "bereits installiert" mit Exit-Code ungleich 0, das ist in Ordnung
  if ($LASTEXITCODE -ne 0) { Warn "${label}: winget Exit-Code $LASTEXITCODE (oft: schon installiert)" }
  else { Ok $label }
}

if (-not (Test-Path $Template)) {
  throw "Vorlage nicht gefunden: $Template. Skript bitte aus dem entpackten Repo starten."
}

# ------------------------------------------------------------------ 1 Programme
if (-not $SkipInstall) {
  Step 'Programme installieren (winget)'
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'winget fehlt. Im Microsoft Store "App-Installer" installieren oder aktualisieren, dann erneut starten.'
  }
  Install-WingetPackage 'Git.Git' 'Git'
  Install-WingetPackage 'Obsidian.Obsidian' 'Obsidian'
  if (-not $NoCli) { Install-WingetPackage 'OpenJS.NodeJS.LTS' 'Node.js LTS (fuer die Codex CLI)' }
  if (-not $NoApp) { Install-WingetPackage '9PLM9XGG6VKS' 'ChatGPT-Desktop-App mit Codex (Microsoft Store)' 'msstore' }
  Refresh-Path

  if (-not $NoCli) {
    Step 'Codex CLI installieren'
    $policy = Get-ExecutionPolicy -Scope CurrentUser
    if ($policy -in @('Undefined', 'Restricted')) {
      Write-Host '    Setze die PowerShell-Ausfuehrungsrichtlinie fuer deinen Benutzer auf RemoteSigned,'
      Write-Host '    sonst startet der Befehl "codex" nicht (Empfehlung aus der Codex-Doku).'
      try {
        Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force -ErrorAction Stop
      } catch {
        # Beim Start mit -ExecutionPolicy Bypass meldet PowerShell hier einen "Fehler",
        # obwohl die Richtlinie gesetzt wurde (die Prozess-Einstellung hat Vorrang).
      }
      if ((Get-ExecutionPolicy -Scope CurrentUser) -eq 'RemoteSigned') { Ok 'Ausfuehrungsrichtlinie RemoteSigned (nur dein Benutzer)' }
      else { Warn 'Richtlinie nicht gesetzt (evtl. Gruppenrichtlinie). Siehe docs-Fehlerbehebung.md' }
    }
    if (Get-Command npm -ErrorAction SilentlyContinue) {
      & npm install -g '@openai/codex' | Out-Host
      Refresh-Path
      if (Get-Command codex -ErrorAction SilentlyContinue) { Ok 'codex ist verfuegbar' }
      else { Warn 'codex noch nicht im PATH. Neues PowerShell-Fenster oeffnen und "codex --version" testen.' }
    } else {
      Warn 'npm nicht gefunden. Neues PowerShell-Fenster oeffnen und "npm install -g @openai/codex" ausfuehren.'
    }
  }
}

# ------------------------------------------------------------------ 2 Vault
Step "Vault anlegen in $VaultPath"
New-Item -ItemType Directory -Force -Path $VaultPath | Out-Null
$today = Get-Date -Format 'yyyy-MM-dd'
$copied = 0; $skipped = 0
Get-ChildItem -Path $Template -Recurse -Force -File | ForEach-Object {
  $rel = $_.FullName.Substring($Template.Length).TrimStart('\', '/')
  $dest = Join-Path $VaultPath $rel
  if (Test-Path -LiteralPath $dest) { $skipped++; return }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
  Copy-Item -LiteralPath $_.FullName -Destination $dest
  # Startdatum in den Beispielnotizen auf heute setzen (Vorlagen bleiben unveraendert)
  if ($dest -like '*.md' -and $rel -notlike 'Templates*') {
    $text = [IO.File]::ReadAllText($dest, [Text.Encoding]::UTF8)
    $text = $text.Replace('2026-12-17', $today)
    if ($Name -and $rel -eq 'AGENTS.md') { $text = $text.Replace('<DEIN NAME>', $Name) }
    [IO.File]::WriteAllText($dest, $text, (New-Object Text.UTF8Encoding($false)))
  }
  $copied++
}
Ok "$copied Dateien angelegt, $skipped vorhandene unveraendert gelassen"

# ------------------------------------------------------------------ 3 Git im Vault
Step 'Versionsverwaltung (Git) im Vault'
Refresh-Path
if (Get-Command git -ErrorAction SilentlyContinue) {
  if (-not (Test-Path (Join-Path $VaultPath '.git'))) {
    & git -C $VaultPath init -q
    & git -C $VaultPath add -A
    & git -C $VaultPath -c user.name='Second Brain' -c user.email='brain@localhost' commit -q -m 'Second Brain angelegt'
    Ok 'Git-Repo angelegt (jede Aenderung von Codex ist damit rueckgaengig machbar)'
  } else { Ok 'Git-Repo existiert bereits' }
} else {
  Warn 'git nicht gefunden. Neues Fenster oeffnen und das Skript mit -SkipInstall erneut starten.'
}

# ------------------------------------------------------------------ 4 Naechste Schritte
Step 'Fertig. Naechste Schritte:'
Write-Host @"
  1. Obsidian starten -> "Ordner als Vault oeffnen" -> $VaultPath
     Einstellungen -> Community-Plugins -> Dataview installieren und aktivieren.
  2. ChatGPT-Desktop-App starten, anmelden, Codex oeffnen und als Projekt den
     Ordner $VaultPath waehlen. Dann schreiben:  `$start
  3. Fuer Zeitplaene: neues PowerShell-Fenster, dann
       cd "$VaultPath"
       codex
     einmal mit dem ChatGPT-Konto anmelden, mit /quit beenden.
  4. Gmail und Kalender: docs\02-Gmail-und-Kalender.md
  5. Checkliste: docs\05-Checkliste.md
"@
