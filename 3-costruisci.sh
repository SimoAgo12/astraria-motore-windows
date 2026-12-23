#!/usr/bin/env bash
# =============================================================================
#  Motore di Astraria per Windows (senza WSL) — Siderea · creato da SimoAgo12
#
#  3-costruisci.sh — PASSO 2, da lanciare in «Git Bash»:   /c/astraria/kit/3-costruisci.sh
#
#  Cosa fa, in ordine:
#   1. controlla che ci siano sorgente e strumenti (passi 1 e 1b)
#   2. applica le modifiche di Astraria al sorgente (marchio, nomi) — modifiche/applica.sh
#   3. scrive autogen.input con le opzioni del motore (prodotto, lingue, versione «leggera»)
#   4. prepara la costruzione con lo strumento ufficiale windows/coda/build/autogen.sh
#   5. costruisce tutto con un solo «make»: motore, interfaccia web, programma Windows
#   6. raccoglie il risultato in C:\astraria\uscita (zip pronto per GitHub)
#
#  Si può rilanciare quando si vuole: riparte da dove era arrivato (la costruzione è incrementale).
#  Variabili facoltative: CONFIG (Release), PARALLELI (numero di processori), VERSIONE (2.0.0)
#  Esempio: PARALLELI=8 /c/astraria/kit/3-costruisci.sh
# =============================================================================
set -euo pipefail

# ---------- impostazioni ----------
KIT=$(cd "$(dirname "$0")" && pwd)
SORGENTE=/c/astraria/sorgente
COSTRUZIONE=/c/astraria/costruzione          # fuori dal sorgente (lo strumento ufficiale lo richiede)
USCITA=/c/astraria/uscita
REGISTRO=/c/astraria/costruzione.log
VERSIONE=${VERSIONE:-2.0.0}
CONFIG=${CONFIG:-Release}
PARALLELI=${PARALLELI:-$(nproc 2>/dev/null || echo 8)}

NOME_APP='Astraria Documenti'                # nome del programma del motore (Astraria.exe resta l'app)
FORNITORE='Siderea'
SITO='https://simoago12.it'
# le 30 lingue dell'interfaccia di Astraria (codici del motore)
LINGUE='it en-US ar cs da de el es fi fr he hi hu id ja ko nb nl pl pt pt-BR ro ru sv th tr uk vi zh-CN zh-TW'

UTENTE_WIN=$(cygpath -w "$HOME")             # es. C:\Users\Simone

# ---------- utilità ----------
scrivi() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
errore() { printf '\n\033[1;31mERRORE: %s\033[0m\n' "$*" >&2; exit 1; }

# tutto quello che appare va anche nel registro (da mandare se qualcosa va storto)
mkdir -p /c/astraria
exec > >(tee -a "$REGISTRO") 2>&1
echo "===== $(date '+%d/%m/%Y %H:%M') — costruzione motore $VERSIONE ($CONFIG) ====="
INIZIO=$(date +%s)

# ---------- 1. controlli ----------
scrivi 'Controllo sorgente e strumenti'
command -v cygpath >/dev/null || errore 'lancia questo script da «Git Bash», non da PowerShell.'
[ -f "$SORGENTE/windows/coda/build/autogen.sh" ] || errore "manca il sorgente in $SORGENTE: lancia prima 1-prepara-pc.ps1."
[ -x /c/msys64/usr/bin/bash.exe ] || errore 'manca MSYS2: lancia 1-prepara-pc.ps1 (come amministratore).'
[ -d "$HOME/co/spp" ] || errore 'manca il Perl portatile: lancia 2-prepara-utente.ps1.'
command -v node >/dev/null || errore 'manca Node.js: lancia 1-prepara-pc.ps1.'
export PATH="$HOME/bin:$PATH"                # make, jom, pkgconf messi qui da 2-prepara-utente.ps1
command -v make >/dev/null || errore 'manca make in ~/bin: lancia 2-prepara-utente.ps1.'
libero=$(df -BG --output=avail /c 2>/dev/null | tail -1 | tr -dc 0-9 || echo 0)
[ "${libero:-0}" -ge 40 ] || echo "ATTENZIONE: solo ${libero} GB liberi su C:, ne servono circa 60 per la costruzione."
echo "Processori usati: $PARALLELI · configurazione: $CONFIG"

# ---------- 2. modifiche di Astraria ----------
scrivi 'Applico marchio e nomi di Astraria al sorgente'
bash "$KIT/modifiche/applica.sh" "$SORGENTE" "$KIT"

# «codice versione» dell'interfaccia: deve essere esadecimale (con il sorgente scaricato «corto»
# git a volte non lo dà): lo scrivo io, come nel kit Linux
h=$(git -C "$SORGENTE" rev-parse --short=10 HEAD 2>/dev/null || true)
case "$h" in ""|*[!0-9a-f]*) h=a57a12a260 ;; esac
echo "$h" > "$SORGENTE/dist_git_hash"
echo "Codice versione: $h"

# ---------- 3. opzioni del motore ----------
# La base è la configurazione ufficiale CODAWindows (motore per il desktop, già senza Java e database);
# le righe dopo la sostituiscono dove serve: le opzioni scritte dopo vincono.
scrivi 'Scrivo le opzioni del motore (autogen.input)'
mkdir -p "$COSTRUZIONE"
cat > "$COSTRUZIONE/autogen.input.nuovo" <<EOF
--with-distro=CODAWindows
--host=x86_64-pc-cygwin
--with-visual-studio=2026
--with-strawberry-perl-portable=$UTENTE_WIN\\co\\spp
--with-external-tar=$UTENTE_WIN\\co\\co-externaltar
--with-parallelism=$PARALLELI
--with-product-name=Astraria
--with-vendor=$FORNITORE
--with-branding=$(cygpath -m "$KIT/marchio")
--with-lang=$LINGUE
--disable-symbols
--disable-sbom
--without-help
--without-helppack-integration
EOF
# lo sostituisco solo se è cambiato, così una nuova esecuzione non ricomincia da capo
if ! cmp -s "$COSTRUZIONE/autogen.input.nuovo" "$COSTRUZIONE/autogen.input" 2>/dev/null; then
    mv "$COSTRUZIONE/autogen.input.nuovo" "$COSTRUZIONE/autogen.input"
    rm -f "$COSTRUZIONE/Makefile"            # opzioni nuove: rifaccio anche il passo 4
else
    rm -f "$COSTRUZIONE/autogen.input.nuovo"
fi
cat "$COSTRUZIONE/autogen.input"

# ---------- 4. preparazione (strumento ufficiale) ----------
cd "$COSTRUZIONE"
if [ ! -f Makefile ] || [ ! -f engine/config_host.mk ]; then
    scrivi 'Preparo la costruzione (configure del motore): 10-20 minuti'
    "$SORGENTE/windows/coda/build/autogen.sh"
else
    scrivi 'Costruzione già preparata: proseguo'
fi

# ---------- 5. costruzione ----------
scrivi "Costruisco motore, interfaccia e programma (la prima volta: alcune ore)"
make -j1 CONFIG="$CONFIG" APP_NAME="$NOME_APP" VENDOR="$FORNITORE" INFO_URL="$SITO" \
     ONLINE_CONFIGURE_ARGS='--disable-tests'
# -j1 qui sopra è solo per l'ordine dei 4 passi: dentro ogni passo il motore usa $PARALLELI processori

# ---------- 6. risultato ----------
PROGRAMMA="$COSTRUZIONE/online/windows/coda/x64/$CONFIG/program"
[ -d "$PROGRAMMA" ] || errore "la costruzione è finita ma non trovo $PROGRAMMA"
exe=$(ls "$PROGRAMMA"/*.exe 2>/dev/null | grep -v -i -E 'coconvert|printpdf|soffice' | head -1 || true)
[ -n "$exe" ] || errore "non trovo il programma .exe in $PROGRAMMA"
echo "Programma: $exe"

# niente presentazione di benvenuto di Collabora al primo avvio (il programma la apre solo se il file c'è)
find "$(dirname "$PROGRAMMA")" -name 'welcome-slideshow*.odp' -delete 2>/dev/null || true

scrivi 'Preparo lo zip per GitHub'
mkdir -p "$USCITA"
NOME_ZIP="motore-astraria-windows-$VERSIONE"
rm -rf "${USCITA:?}/$NOME_ZIP" "$USCITA/$NOME_ZIP.zip"*
# tutta la cartella della configurazione: il programma (program) e, accanto, l'interfaccia (cool)
cp -r "$(dirname "$PROGRAMMA")" "$USCITA/$NOME_ZIP"
# niente file di debug: non servono per usarlo e pesano
find "$USCITA/$NOME_ZIP" \( -name '*.pdb' -o -name '*.lib' -o -name '*.exp' -o -name '*.ilk' \) -delete
cp "$KIT/LICENZE-MOTORE.txt" "$USCITA/$NOME_ZIP/LEGGIMI-LICENZE.txt"
# tar di Windows crea zip veri (più veloce di Compress-Archive e senza limiti di dimensione)
(cd "$USCITA" && /c/Windows/System32/tar.exe -a -c -f "$NOME_ZIP.zip" "$NOME_ZIP")
dimensione=$(stat -c %s "$USCITA/$NOME_ZIP.zip")
# GitHub accetta allegati fino a 2 GB: se è più grande lo divido in parti
if [ "$dimensione" -gt 2000000000 ]; then
    (cd "$USCITA" && split -b 1900m -d -a 3 "$NOME_ZIP.zip" "$NOME_ZIP.zip." && rm "$NOME_ZIP.zip")
    echo 'Zip più grande di 2 GB: diviso in parti (.zip.000, .zip.001, …). Per riunirle: copy /b parte1+parte2 motore.zip'
fi
cp "$KIT/LICENZE-MOTORE.txt" "$USCITA/$NOME_ZIP-LEGGIMI.txt"

DURATA=$(( ($(date +%s) - INIZIO) / 60 ))
printf '\n\033[1;32mFatto in %s minuti.\033[0m\n' "$DURATA"
echo "Motore:   $(cygpath -w "$PROGRAMMA")"
echo "Per GitHub: $(cygpath -w "$USCITA")"
echo 'Ora prova con:  C:\astraria\kit\4-prova.ps1   (in PowerShell)'
