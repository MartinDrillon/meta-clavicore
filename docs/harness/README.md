# docs/harness/ — carte de la documentation MetaClavicore

Cette page dit **où chercher quoi** et **qui écrit quoi** à l'échelle du
méta-projet **MetaClavicore**.

| Dossier | Contenu | Écrit par |
|---|---|---|
| `docs/harness/` | La **méthode de travail des agents** et les 4 fiches de scope (`scopes/{clavicore,zmk,bridge,lilypond}.md`). | Harness ; le Structurateur n'y met à jour que liens, noms et références. |
| `clavicore/docs/specs/` | Le **produit Clavicore** : architecture firmware (`CAN.md`, `profil-solenoides.md`, `Detail_architecture.md`, `features.md`, `setup-build-flash.md`, pinmaps…), plus `historique/`. | Structurateur ; `doc-aval` le met en phase après un lot validé. |
| `clavicore/docs/usage/` | L'**usage quotidien Clavicore** : `README.md`, `keycodes.md`, `keycodes-software.md`, `combos.md`, `clavier_keymap.json`, `LAYOUT DE LA MATRICE.txt`, `commandes-putty.md`, `procedure-profil-solenoides.md`. | Structurateur ; `doc-aval` met à jour `keycodes*.md` après un lot validé. |
| `clavicore/docs/adr/` | Les **décisions** (`adr-NNNN-*.md`, `INDEX.md`, `ARCHITECTURE_CURRENT.md`) : emplacement unique des ADR (`@clavicore` + contrat binaire Raw HID). | Architecte / Maître ; statuts et archivage validés par l'humain. Liens/chemins corrigeables par le Structurateur. |
| `bridge/*.md`, `lilypond/*.md`, `zmk-config-itemMXdeux/readme.md`, `README.md` | Documentation propre aux sous-projets et présentation racine. | Structurateur ; `doc-aval` les met en phase après un lot validé. |

## Ce dossier (`docs/harness/`)

| Fichier | Rôle | Lu par |
|---|---|---|
| `scopes/clavicore.md` | Contexte `@clavicore`, **6 invariants non négociables**, frontières, état ADR-0033. | Obligatoire dès qu'une tâche touche `clavicore/` ou un contrat lié. |
| `scopes/zmk.md` | Contexte `@zmk` (iteMX2), décisions Variante A (`music_layer`, bascule pos 11, combos). | Tout agent sur `@zmk` ou contrat `zmk ↔ bridge`. |
| `scopes/bridge.md` | Contexte `@bridge`, séparation 3 couches, table géométrique, contrats Raw HID/ZMK/keymap. | Tout agent sur `@bridge` ou contrat lié. |
| `scopes/lilypond.md` | Contexte `@lilypond`, étiquettes courtes `\lyricmode`, règles de sélection. | Tout agent sur `@lilypond` ou contrat lié. |
| `niveaux-validation.md` | Source unique de la grille de validation par sous-projet (N0/N1/N2). | Architecte, Maître, Validateur. |
| `adr-template.md` | Gabarit de rédaction d'une ADR (à copier dans `clavicore/docs/adr/`). | Architecte, Maître (uniquement lors de la rédaction d'une ADR). |
| `README.md` | Cette carte. | Tous. |

Ne recopie pas le contenu de ces fichiers dans un agent ou une commande :
renvoie-y (source unique).

## Où sont les sources uniques

- **Aiguilleur racine, scopes, contrats, rôles, workflow** : `AGENTS.md`.
- **Invariants non négociables Clavicore** : `docs/harness/scopes/clavicore.md`.
- **Procédure de chaîne** (`codeur → validateur → doc-aval`) :
  `.kilo/skill/chaine/SKILL.md`.
- **Grille de validation** : `docs/harness/niveaux-validation.md`.
- **Gabarit d'ADR** : `docs/harness/adr-template.md`.
- **Configuration Kilo** : `kilo.json` (si présent) ; agents `.kilo/agent/`,
  commandes `.kilo/command/`, skills `.kilo/skill/`.
- **Initialisation des worktrees** : `.kilo/setup-script.ps1` (PowerShell ; poste Windows uniquement, pas d'équivalent Linux versionné à ce jour).

## Règles de propriété

- Le **Harness** écrit uniquement dans `.kilo/`, `AGENTS.md`, `kilo.json`/
  `kilo.jsonc` et `docs/harness/` ; il ne touche jamais à `clavicore/`,
  `zmk-config-itemMXdeux/`, `bridge/` ni `lilypond/`.
- Le **Structurateur** rédige la documentation produit/usage et maintient les
  liens/références de `AGENTS.md`, `docs/harness/`, `clavicore/docs/adr/` et
  `.kilo/` ; dans `.kilo/` et `docs/harness/`, il ne touche qu'aux chemins,
  liens et noms de fichiers (jamais aux invariants, règles de chaîne, modèles,
  permissions ou critères de validation) et, dans `clavicore/docs/adr/`, ne
  change ni décision, ni titre, ni numéro, ni statut, ni date, ni archivage.
- L'**Architecte** (et le **Maître**) écrit les ADR dans `clavicore/docs/adr/`
  (ADR, `INDEX.md`, `ARCHITECTURE_CURRENT.md`) ; statut et archivage sont
  validés par l'humain.
- `doc-aval` met la documentation existante en phase avec ce qui a été validé ;
  il ne réécrit pas la méthode du harness.
