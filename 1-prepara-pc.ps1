# =============================================================================
#  Motore di Astraria per Windows — Siderea · creato da SimoAgo12
#
#  1-prepara-pc.ps1 — PASSO 1, da lanciare in PowerShell COME AMMINISTRATORE (una volta sola).
#   1. attiva i percorsi lunghi di Windows (il sorgente ha percorsi molto profondi)
#   2. installa Git, se manca
#   3. scarica il codice sorgente ufficiale (etichetta stabile) in C:\astraria\sorgente
#   4. installa con WinGet gli strumenti indicati dal sorgente stesso (windows\.config):
#      Visual Studio 2026 con C++ e .NET, MSYS2, Node.js, make, jom, Perl portatile…
#  Alla fine: riavvia il PC, poi lancia 2-prepara-utente.ps1 (NON come amministratore).
# =============================================================================

$ErrorActionPreference = 'Stop'
$Etichetta = 'cp-26.04.6-4'
$Radice    = 'C:\astraria'
$Sorgente  = Join-Path $Radice 'sorgente'

# ---------- controlli ----------
function Scrivi($t) { Write-Host "`n==> $t" -ForegroundColor Cyan }
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Write-Host 'Lancia questo script in PowerShell COME AMMINISTRATORE.' -ForegroundColor Red; exit 1 }
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Write-Host 'Manca WinGet (App Installer). Aggiorna «Programma di installazione app» dal Microsoft Store e riprova.' -ForegroundColor Red; exit 1 }
$libero = [math]::Round((Get-PSDrive C).Free / 1GB)
if ($libero -lt 80) { Write-Host "ATTENZIONE: sul disco C: ci sono $libero GB liberi, ne servono circa 80." -ForegroundColor Yellow }

# ---------- 1. percorsi lunghi ----------
Scrivi 'Attivo i percorsi lunghi di Windows'
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name 'LongPathsEnabled' -Value 1 -PropertyType DWORD -Force | Out-Null

# ---------- 2. Git ----------
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Scrivi 'Installo Git'
    winget install --id Git.Git -e --accept-package-agreements --accept-source-agreements --disable-interactivity
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
git config --global core.longpaths true
git config --global core.autocrlf false
git config --global protocol.version 2

# ---------- 3. sorgente ----------
New-Item -ItemType Directory -Force -Path $Radice | Out-Null
if (-not (Test-Path (Join-Path $Sorgente '.git'))) {
    Scrivi "Scarico il codice sorgente ($Etichetta): qualche minuto"
    git clone --depth=1 --branch $Etichetta --config core.autocrlf=false https://gerrit.collaboraoffice.com/online $Sorgente
} else { Scrivi 'Il codice sorgente c''è già' }
$traduzioni = Join-Path $Sorgente 'engine\translations'
if (-not (Test-Path (Join-Path $traduzioni '.git'))) {
    Scrivi 'Scarico le traduzioni ufficiali'
    git clone --depth=1 --branch $Etichetta --config core.autocrlf=false https://gerrit.collaboraoffice.com/translations $traduzioni
}

# ---------- 4. strumenti (le configurazioni ufficiali del sorgente) ----------
$conf = Join-Path $Sorgente 'windows\.config'
Scrivi 'Installo Visual Studio 2026 (C++ e .NET): è la parte più lunga'
winget configure -f (Join-Path $conf 'configuration.winget') --accept-configuration-agreements --disable-interactivity
Scrivi 'Installo MSYS2, Node.js, make, jom, Perl portatile e attivo la Modalità sviluppatore'
winget configure -f (Join-Path $conf 'admin_deps.winget') --accept-configuration-agreements --disable-interactivity

Write-Host "`nFatto. Ora RIAVVIA il PC, poi lancia (PowerShell normale, non amministratore):" -ForegroundColor Green
Write-Host '   C:\astraria\kit\2-prepara-utente.ps1' -ForegroundColor Green
