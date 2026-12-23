# Motore di Astraria per Windows (senza WSL) — kit di costruzione

Siderea · creato da SimoAgo12 · versione del kit 2.0.0

Questo kit costruisce **il motore di Astraria come programma Windows vero**, dal codice sorgente
open source: niente WSL, niente server dentro Linux, niente scaricamento da 1,2 GB.
È la stessa base di Collabora Office per desktop (il motore LibreOffice Technology con l'interfaccia
web di Collabora Online, collegati dentro il programma), con **nome e marchio di Astraria/Siderea**.

- Sorgente: `https://gerrit.collaboraoffice.com/online`, etichetta stabile **cp-26.04.6-4**
  (la stessa del motore attuale), più le traduzioni ufficiali della stessa etichetta.
- Prodotto «Astraria», fornitore «Siderea», immagini del marchio in `marchio/`.
- 30 lingue di interfaccia (quelle di Astraria) e i dizionari di ortografia.
- Senza simboli di debug, senza Java, senza database, senza aiuto in linea: più piccolo e più veloce.

> Questa è la **fase 1** del piano: ottenere il motore compilato. Astraria per ora continua a usare
> il motore in WSL; quando questo funziona, nella fase 2 Astraria lo userà al suo posto.

---

## Cosa serve

- Windows 11 a 64 bit, **circa 80 GB liberi** sul disco C: (sorgente, costruzione, strumenti).
- Qualche ora di tempo macchina la prima volta (con un i9 e 64 GB di RAM circa 3–5 ore).
- Connessione a internet (scarica strumenti, sorgente e librerie).

## Passo 1 — Strumenti (una volta sola)

1. Copia la cartella `motore-astraria-windows` in `C:\astraria\kit`
   (il percorso deve essere corto: Windows ha limiti sulla lunghezza dei percorsi).
2. Apri **PowerShell come amministratore** (tasto destro su Start → Terminale (amministratore)) e lancia:

   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass -Force
   C:\astraria\kit\1-prepara-pc.ps1
   ```

   Installa Git, scarica il codice sorgente in `C:\astraria\sorgente`, installa Visual Studio 2026
   (Build Tools con C++ e .NET), MSYS2, Node.js e gli altri strumenti, e attiva i percorsi lunghi e la
   «Modalità sviluppatore». Ci vuole un po' (Visual Studio pesa diversi GB). Alla fine **riavvia il PC**.

3. Dopo il riavvio, apri **PowerShell normale** (non come amministratore) e lancia:

   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass -Force
   C:\astraria\kit\2-prepara-utente.ps1
   ```

   Prepara gli strumenti nella tua cartella utente (make, jom, Perl portatile, pacchetti di MSYS2).

## Passo 2 — Costruire il motore

1. Apri **Git Bash** (dal menu Start).
2. Lancia:

   ```bash
   /c/astraria/kit/3-costruisci.sh
   ```

3. Lascialo andare. Scrive tutto anche in `C:\astraria\costruzione.log`. Alla fine dice
   «Fatto in … minuti» e dove ha messo il risultato.

Se si ferma con un errore: **mandami le ultime 80 righe** di `C:\astraria\costruzione.log`
(o uno screenshot). Poi rilancia lo stesso comando: riparte da dove era arrivato, non da capo.

## Passo 3 — Provare

```powershell
C:\astraria\kit\4-prova.ps1
```

Apre il motore con un documento, un foglio e una presentazione di prova. Controlla che si aprano,
che si possa scrivere e salvare, e che i nomi siano «Astraria» e non «Collabora».

## Passo 4 — Pubblicare su GitHub

Il risultato è in `C:\astraria\uscita\`:

- `motore-astraria-windows-2.0.0.zip` — il motore pronto (la cartella del programma);
- `motore-astraria-windows-2.0.0-LEGGIMI.txt` — licenze e provenienza.

Su GitHub, nel repository **astraria-open-source** (o uno nuovo **astraria-motore**):

1. Carica **questo kit** (la cartella `motore-astraria-windows`): è il «sorgente delle modifiche»
   che chiede la licenza MPL 2.0, insieme al link al sorgente ufficiale.
2. Crea un **nuovo rilascio** (Release) `motore-windows-2.0.0` e allega lo zip del motore.
   (Lo zip supera i 2 GB? GitHub accetta file fino a 2 GB per allegato: in quel caso lo script
   lo divide in parti `.zip.000`, `.zip.001`… e le alleghi tutte.)

---

## Perché niente costruzione automatica su GitHub (per ora)

Con il motore Linux GitHub poteva costruire da solo. Per Windows no: le macchine gratuite di GitHub
si fermano dopo 6 ore e non hanno ancora Visual Studio 2026. Quindi si costruisce sul PC
(che con l'i9 è anche molto più veloce) e su GitHub si caricano kit e risultato.

## Licenze (in breve, non è un parere legale)

- Il motore è software open source: **MPL 2.0** per la maggior parte, alcune parti con licenze
  compatibili (LGPL, Apache, MIT…, l'elenco completo è nel motore: `THIRDPARTYLICENSES`, SBOM).
- Si può distribuire e vendere Astraria con questo motore; il **sorgente** del motore e delle
  modifiche deve restare disponibile: sorgente ufficiale + questo kit in un repository pubblico.
- Le note di copyright dentro il motore restano. Niente nomi o marchi Collabora / LibreOffice per il
  prodotto: «basato su LibreOffice Technology e Collabora Online (MPL 2.0)» nelle licenze è dovuto.

## Cosa cambia il kit rispetto al sorgente ufficiale

- Opzioni di costruzione: `autogen.input` scritto da `3-costruisci.sh` (prodotto, fornitore,
  marchio, lingue, niente simboli).
- Nome del programma e fornitore: `APP_NAME=Astraria Documenti`, `VENDOR=Siderea`,
  pagina di informazioni `https://simoago12.it`.
- `modifiche/applica.sh`: sostituisce le scritte «Collabora Office» rimaste nel programma Windows e
  nell'interfaccia (nome del prodotto, filtri di Windows) con «Astraria», e mette il marchio di Astraria
  al posto di quello di Collabora: icona del programma e della barra delle applicazioni, logo nella barra
  dei documenti, piastrelle dei tipi, logo completo.
- La presentazione di benvenuto di Collabora non viene inclusa (al primo avvio non si apre niente).
- `marchio/`: immagini Siderea al posto di quelle di Collabora (`marchio/coda/` per il programma Windows).
