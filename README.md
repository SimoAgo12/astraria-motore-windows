# Motore di Astraria per Windows

Il motore che apre, modifica e salva documenti, fogli di calcolo e presentazioni in **Astraria**, la suite office di **Siderea**. Gira direttamente in Windows: niente WSL, niente server.

Siderea · creato da SimoAgo12 · https://simoago12.it

## Cosa c'è qui
- **Il kit di costruzione** (questa cartella): gli script che scaricano il sorgente ufficiale, applicano il marchio di Astraria e costruiscono il motore. Istruzioni complete in `LEGGIMI.md`.
- **Il motore pronto** nella sezione *Releases*.

## Da dove viene
Il motore è costruito dal codice sorgente open source di **LibreOffice Technology** e **Collabora Online / Collabora Office** (etichetta `cp-26.04.6-4`), con licenza **Mozilla Public License 2.0**:
- sorgente: https://gerrit.collaboraoffice.com/online
- traduzioni: https://gerrit.collaboraoffice.com/translations

Le modifiche di Astraria (nome, marchio, opzioni di costruzione) sono tutte in questo repository, in `modifiche/` e `marchio/`.

## Licenza
Il codice del motore resta sotto **MPL 2.0** (e le licenze delle librerie incluse, elencate nel motore). «Collabora», «Collabora Online» e «LibreOffice» sono marchi dei rispettivi proprietari e non sono usati come nome di questo prodotto.
## Licenza
- Gli script e le modifiche di questo kit (`*.ps1`, `*.sh`, `modifiche/`): **MPL 2.0**, come il motore.
- Il motore costruito resta sotto **MPL 2.0** e le licenze delle librerie incluse (elencate nel motore).
- La cartella **`marchio/`** (logo, icone e nome di Astraria e Siderea) **non** è open source: © 2026 Siderea · SimoAgo12, tutti i diritti riservati. Chi ricostruisce il motore per un altro prodotto deve usare un marchio suo.
- «Collabora», «Collabora Online» e «LibreOffice» sono marchi dei rispettivi proprietari.
