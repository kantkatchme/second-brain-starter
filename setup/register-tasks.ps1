<#
  Legt in der Windows-Aufgabenplanung drei Routinen an:
    SecondBrain-Morgen  taeglich  (Standard 07:00)  -> Skill $start
    SecondBrain-Abend   taeglich  (Standard 21:30)  -> Skill $ende
    SecondBrain-Woche   sonntags  (Standard 18:00)  -> Skill $rueckblick

  Aufruf (normale PowerShell):
    powershell -ExecutionPolicy Bypass -File .\setup\register-tasks.ps1
    powershell -ExecutionPolicy Bypass -File .\setup\register-tasks.ps1 -Morgen 06:30 -Abend 22:00
    powershell -ExecutionPolicy Bypass -File .\setup\register-tasks.ps1 -Remove

  Voraussetzung: Codex CLI installiert und einmal angemeldet ("codex" im Vault starten).
  Die Aufgaben laufen nur, wenn du am PC angemeldet bist (gesperrter Bildschirm ist ok).
  Verpasste Laeufe (PC aus) werden nachgeholt, sobald der PC wieder laeuft.
#>
[CmdletBinding()]
param(
  [string]$VaultPath = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SecondBrain'),
  [string]$Morgen = '07:00',
  [string]$Abend = '21:30',
  [string]$Woche = '18:00',
  [switch]$Remove
)

$ErrorActionPreference = 'Stop'
$Prefix = 'SecondBrain-'
$Runner = Join-Path $PSScriptRoot 'run-routine.ps1'

if ($Remove) {
  Get-ScheduledTask -TaskName "$Prefix*" -ErrorAction SilentlyContinue |
    Unregister-ScheduledTask -Confirm:$false
  Write-Host 'Alle SecondBrain-Aufgaben entfernt.' -ForegroundColor Green
  return
}

if (-not (Test-Path $VaultPath)) { throw "Vault nicht gefunden: $VaultPath (erst setup.ps1 ausfuehren)" }
if (-not (Get-Command codex -ErrorAction SilentlyContinue)) {
  Write-Host 'Hinweis: "codex" ist in diesem Fenster nicht verfuegbar. Aufgaben werden trotzdem angelegt.' -ForegroundColor Yellow
}

# Runner neben den Vault kopieren, damit die Aufgaben nicht vom Download-Ordner abhaengen
$RunnerDest = Join-Path $VaultPath '.automatik\run-routine.ps1'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $RunnerDest) | Out-Null
Copy-Item -LiteralPath $Runner -Destination $RunnerDest -Force

$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -WakeToRun `
  -ExecutionTimeLimit (New-TimeSpan -Minutes 30) -MultipleInstances IgnoreNew

function Add-Routine($name, $routine, $trigger, $description) {
  $arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$RunnerDest`" -Routine $routine -VaultPath `"$VaultPath`""
  $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg -WorkingDirectory $VaultPath
  Register-ScheduledTask -TaskName "$Prefix$name" -Action $action -Trigger $trigger `
    -Settings $settings -Description $description -Force | Out-Null
  Write-Host "  angelegt: $Prefix$name" -ForegroundColor Green
}

Add-Routine 'Morgen' 'morgen' (New-ScheduledTaskTrigger -Daily -At $Morgen) 'Second Brain: Tagesstart ($start)'
Add-Routine 'Abend'  'abend'  (New-ScheduledTaskTrigger -Daily -At $Abend)  'Second Brain: Tagesabschluss ($ende)'
Add-Routine 'Woche'  'woche'  (New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At $Woche) 'Second Brain: Wochenrueckblick ($rueckblick)'

Write-Host @"

Fertig. Testen:
  Start-ScheduledTask -TaskName '${Prefix}Morgen'
  Get-Content "$VaultPath\AI\Logs\Automatik\laeufe.log" -Tail 5
Anzeigen: Aufgabenplanung (taskschd.msc) -> Aufgabenplanungsbibliothek -> Eintraege ${Prefix}*
"@
