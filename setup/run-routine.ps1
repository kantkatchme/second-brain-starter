<#
  Fuehrt eine Routine ohne Oberflaeche aus (codex exec). Wird von der
  Windows-Aufgabenplanung gestartet (siehe register-tasks.ps1), laesst sich
  aber auch von Hand testen:

    powershell -ExecutionPolicy Bypass -File .\setup\run-routine.ps1 -Routine morgen

  Ausgabe: <Vault>\AI\Logs\Automatik\JJJJ-MM-TT_<routine>.txt
  Kurzprotokoll: <Vault>\AI\Logs\Automatik\laeufe.log
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)][ValidateSet('morgen', 'abend', 'woche')][string]$Routine,
  [string]$VaultPath = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SecondBrain')
)

$ErrorActionPreference = 'Continue'
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')

$logDir = Join-Path $VaultPath 'AI\Logs\Automatik'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$stamp = Get-Date -Format 'yyyy-MM-dd'
$out = Join-Path $logDir "${stamp}_$Routine.txt"
$summary = Join-Path $logDir 'laeufe.log'

# Einfache Anfuehrungszeichen: $start usw. bleiben woertlich stehen (Skill-Aufruf in Codex)
$prompts = @{
  morgen = 'Automatik-Modus (AGENTS.md, Abschnitt 10). Fuehre den Skill $start aus. Schreibe alles in die heutige Daily. Keine Rueckfragen, nichts senden.'
  abend  = 'Automatik-Modus (AGENTS.md, Abschnitt 10). Fuehre den Skill $ende aus: Daily ergaenzen, offene Punkte auf morgen uebertragen, Handoff aktualisieren. Keine Rueckfragen, nichts senden.'
  woche  = 'Automatik-Modus (AGENTS.md, Abschnitt 10). Fuehre den Skill $rueckblick aus. Keine Rueckfragen, nichts senden.'
}

$codex = Get-Command codex.cmd -ErrorAction SilentlyContinue
if (-not $codex) { $codex = Get-Command codex -ErrorAction SilentlyContinue }
if (-not $codex) {
  Add-Content -Path $summary -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm') | $Routine | FEHLER | codex nicht gefunden (npm install -g @openai/codex)"
  exit 1
}

$execArgs = @('exec', '--sandbox', 'workspace-write')
if (-not (Test-Path (Join-Path $VaultPath '.git'))) { $execArgs += '--skip-git-repo-check' }
$execArgs += $prompts[$Routine]

# Stand vor und nach dem Lauf in Git sichern (Codex selbst darf .git nicht beschreiben)
function Save-Snapshot($message) {
  if ((Get-Command git -ErrorAction SilentlyContinue) -and (Test-Path (Join-Path $VaultPath '.git'))) {
    & git -C $VaultPath add -A 2>$null
    & git -C $VaultPath -c user.name='Second Brain' -c user.email='brain@localhost' commit -q -m $message 2>$null | Out-Null
  }
}

Set-Location -LiteralPath $VaultPath
Save-Snapshot "Stand vor Routine $Routine ($stamp)"
"=== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | $Routine ===" | Out-File -FilePath $out -Append -Encoding utf8
& $codex.Source @execArgs *>&1 | Out-File -FilePath $out -Append -Encoding utf8
$code = $LASTEXITCODE
Save-Snapshot "Routine $Routine ($stamp)"
$status = if ($code -eq 0) { 'ok' } else { "FEHLER (Exit $code)" }
Add-Content -Path $summary -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm') | $Routine | $status | $out"
exit $code
