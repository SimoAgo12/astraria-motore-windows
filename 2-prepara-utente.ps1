# =============================================================================
#  Motore di Astraria per Windows — Siderea · creato da SimoAgo12
#
#  2-prepara-utente.ps1 — PASSO 1b, in PowerShell NORMALE (non come amministratore), dopo il riavvio.
#  Applica la configurazione ufficiale «user_steps» del sorgente: mette make, jom, clang-format e
#  pkgconf in %USERPROFILE%\bin, estrae il Perl portatile in %USERPROFILE%\co\spp, prepara la cartella
#  dei pacchetti scaricati e installa in MSYS2 i pacchetti che servono (autotools, bison, flex, python…).
# =============================================================================

$ErrorActionPreference = 'Stop'
$Sorgente = 'C:\astraria\sorgente'
function Scrivi($t) { Write-Host "`n==> $t" -ForegroundColor Cyan }

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($admin) { Write-Host 'Questo passo va lanciato in PowerShell NORMALE, non come amministratore.' -ForegroundColor Red; exit 1 }
if (-not (Test-Path "$Sorgente\windows\.config\user_steps.winget")) { Write-Host 'Non trovo il sorgente: lancia prima 1-prepara-pc.ps1 (come amministratore).' -ForegroundColor Red; exit 1 }

Scrivi 'Preparo gli strumenti nella tua cartella utente e i pacchetti di MSYS2'
winget configure -f "$Sorgente\windows\.config\user_steps.winget" --accept-configuration-agreements --disable-interactivity

# la cartella dove la costruzione tiene le librerie scaricate (riusate alle costruzioni successive)
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\co\co-externaltar" | Out-Null

# controllo finale
$manca = @()
foreach ($f in @("$env:USERPROFILE\bin\make.exe", "$env:USERPROFILE\co\spp", 'C:\msys64\usr\bin\bash.exe')) { if (-not (Test-Path $f)) { $manca += $f } }
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { $manca += 'Node.js' }
if ($manca.Count) { Write-Host "Manca ancora: $($manca -join ', ')" -ForegroundColor Red; exit 1 }

Write-Host "`nTutto pronto. Ora apri «Git Bash» dal menu Start e lancia:" -ForegroundColor Green
Write-Host '   /c/astraria/kit/3-costruisci.sh' -ForegroundColor Green
