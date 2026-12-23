#!/usr/bin/env bash
# =============================================================================
#  Motore di Astraria per Windows — Siderea · creato da SimoAgo12
#
#  modifiche/applica.sh — le modifiche di Astraria al sorgente ufficiale (MPL 2.0).
#  Uso: applica.sh <cartella-sorgente> <cartella-kit>   (lo lancia 3-costruisci.sh)
#
#  Cambia solo i NOMI che l'utente vede (Windows li mostra nei menu e nelle impostazioni).
#  Le note di copyright restano come sono: la licenza lo chiede.
#  Si può lanciare più volte: se una modifica è già fatta la salta.
# =============================================================================
set -euo pipefail
SORGENTE=$1
KIT=$2

# ---------- sostituisce un testo in un file, una volta sola ----------
sostituisci() {   # file  vecchio  nuovo
    local f="$SORGENTE/$1"
    [ -f "$f" ] || { echo "  (manca $1: salto)"; return 0; }
    if grep -qF -- "$2" "$f"; then
        VECCHIO="$2" NUOVO="$3" perl -0pi -e 's/\Q$ENV{VECCHIO}\E/$ENV{NUOVO}/g' "$f"
        echo "  $1: «$2» → «$3»"
    fi
}

# ---------- nomi dei componenti di Windows (anteprime, proprietà, ricerca) ----------
sostituisci windows/coda/AppxManifest.xml.in 'Collabora Office Thumbnail Handler' 'Astraria Anteprime'
sostituisci windows/coda/AppxManifest.xml.in 'Collabora Office Property Handler'  'Astraria Dettagli'
sostituisci windows/coda/AppxManifest.xml.in 'Collabora Office ODF Filter'        'Astraria Filtro ODF'
sostituisci windows/coda/CODA/CODA.cpp 'Collabora Office ODF IFilter Persistent Handler' 'Astraria ODF IFilter Persistent Handler'

# ---------- nome predefinito del pacchetto (se un giorno si fa l'appx) ----------
sostituisci windows/coda/package_appx.py "'Collabora Office Desktop'" "'Astraria Documenti'"
sostituisci windows/coda/package_appx.py "'Collabora Office.exe'"     "'Astraria Documenti.exe'"

# ---------- nome del prodotto nell'interfaccia (barra, Informazioni, suggerimenti) ----------
sostituisci browser/branding/themes/CODA/branding.js "var brandProductName = 'Collabora Office';" "var brandProductName = 'Astraria';"
sostituisci browser/branding/themes/CODA/branding.js "var brandProductURL = 'https://www.collaboraonline.com/collabora-office/';" "var brandProductURL = 'https://simoago12.it';"
sostituisci browser/branding/themes/CODA/branding.js "var brandWebsiteURL = 'https://collaboraoffice.com/';" "var brandWebsiteURL = 'https://simoago12.it';"

# ---------- immagini del marchio: icona del programma, loghi della barra, piastrelle dei tipi ----------
copia() {   # da (nel kit)  a (nel sorgente)
    if [ -f "$KIT/$1" ] && [ -e "$(dirname "$SORGENTE/$2")" ]; then
        cmp -s "$KIT/$1" "$SORGENTE/$2" || { cp "$KIT/$1" "$SORGENTE/$2"; echo "  $2: marchio di Astraria"; }
    fi
}
copia marchio/coda/CODA.ico windows/coda/CODA/CODA.ico
for f in "$KIT"/marchio/coda/Assets/*.png; do copia "marchio/coda/Assets/$(basename "$f")" "windows/coda/Assets/$(basename "$f")"; done
for f in "$KIT"/marchio/coda/images/*.svg; do
    n=$(basename "$f")
    if [ "$n" = collabora-office-white.svg ]; then copia "marchio/coda/images/$n" "browser/images/$n"
    else copia "marchio/coda/images/$n" "browser/branding/themes/collabora-online-brand/images/$n"; fi
done

# ---------- i messaggi verso un server esterno restano corretti: parlano di Collabora Online,
#            che è davvero il nome di quel server (non si tocca) ----------

echo '  modifiche di Astraria: a posto'
