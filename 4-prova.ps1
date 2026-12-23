# =============================================================================
#  Motore di Astraria per Windows — Siderea · creato da SimoAgo12
#
#  4-prova.ps1 — PASSO 3, in PowerShell normale, dopo 3-costruisci.sh.
#  Apre il motore appena costruito con un documento, un foglio e una presentazione di prova
#  (copiati in una cartella temporanea, così gli originali del kit restano puliti).
#  Controlla tu: si aprono? si può scrivere e salvare? si vede «Astraria» e non «Collabora»?
# =============================================================================

$ErrorActionPreference = 'Stop'
$Config    = if ($env:CONFIG) { $env:CONFIG } else { 'Release' }
$Programma = "C:\astraria\costruzione\online\windows\coda\x64\$Config\program"
$Kit       = Split-Path -Parent $MyInvocation.MyCommand.Path

# ---------- trova il programma ----------
if (-not (Test-Path $Programma)) { Write-Host "Non trovo $Programma : lancia prima 3-costruisci.sh in Git Bash." -ForegroundColor Red; exit 1 }
$exe = Get-ChildItem $Programma -Filter *.exe | Where-Object { $_.Name -notmatch 'COConvert|PrintPDF|soffice' } | Select-Object -First 1
if (-not $exe) { Write-Host "Nessun programma .exe in $Programma" -ForegroundColor Red; exit 1 }
Write-Host "Programma: $($exe.FullName)" -ForegroundColor Cyan

# ---------- copia i file di prova ----------
$tmp = Join-Path $env:TEMP 'prova-motore-astraria'
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
Copy-Item "$Kit\prove\*" $tmp -Force

# ---------- dimensioni: quanto pesa il motore ----------
$mb = [math]::Round(((Get-ChildItem $Programma -Recurse -File | Measure-Object Length -Sum).Sum) / 1MB)
Write-Host "Peso del motore: $mb MB" -ForegroundColor Cyan

# ---------- apre i tre file e misura memoria e avvio ----------
$t = [Diagnostics.Stopwatch]::StartNew()
$p = Start-Process -FilePath $exe.FullName -ArgumentList "`"$tmp\prova.docx`"" -PassThru
Start-Sleep -Seconds 4
Start-Process -FilePath $exe.FullName -ArgumentList "`"$tmp\prova.xlsx`""
Start-Process -FilePath $exe.FullName -ArgumentList "`"$tmp\prova.pptx`""
Start-Sleep -Seconds 8
$ram = [math]::Round(((Get-Process -Name $exe.BaseName -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum) / 1MB)
Write-Host "Avviato in circa $([math]::Round($t.Elapsed.TotalSeconds)) secondi · memoria usata con 3 file aperti: $ram MB" -ForegroundColor Green
Write-Host ''
Write-Host 'Controlla nelle tre finestre:' -ForegroundColor Yellow
Write-Host '  1. il testo, la somma (=55 nella cella B2) e la diapositiva si vedono'
Write-Host '  2. puoi scrivere e salvare (Ctrl+S)'
Write-Host '  3. i nomi sono «Astraria», non «Collabora»'
Write-Host 'Mandami uno screenshot e questi numeri (peso, avvio, memoria): servono per la fase 2.'
