# Scope `@lilypond` — Génération d'annotations `\lyricmode` sur partitions

Dossier : `lilypond/` *(dépôt Git indépendant, ignoré par `.gitignore` racine — commandes Git via `git -C lilypond ...` ; remote `MartinDrillon/lilycore.git` — objectif long terme à couplage léger)*.

## Contexte et rôle

Générer automatiquement des paroles `\lyricmode` placées entre les portées
d'une partition LilyPond afin de remplacer chaque note par sa lettre ou son
symbole court issu de l'iteMX2 (BÉPO), comme aide au déchiffrage alignée sur
le keymap réel du musicien.

## Couche de données dédiée (3e couche)

- **Table d'étiquettes courtes imprimables** (`lilypond/`) : associe chaque
  touche iteMX2 à un glyphe court lisible sur partition (ex. `BSPC` affiché
  `"-"` plutôt que « delete »). Distincte du keymap ZMK et du keymap musical.
- **Règles de sélection musicale** (`lilypond/`) :
  - choix déterministe lorsqu'une même note existe à plusieurs positions dans
    `keymap.c` ;
  - traitement explicite des notes situées hors des 46 touches de base de
    l'iteMX2 ;
  - prise en compte des armures et altérations.

## Contrats en lecture seule (`bridge + clavicore → lilypond`)

- Lit la **table géométrique** `0..45 ↔ 1..84` depuis `bridge/`.
- Lit les **affectations musicales** depuis
  `clavicore/firmware/clavier/src/keymap.c`.
- Ne duplique jamais à la main ni la table géométrique ni le keymap musical.
- Sorties compilées (`*.pdf`, `*.midi`, `*.mid`, `*.ps`) ignorées par
  `.gitignore` racine.

## Seuil d'ADR et validation

- **Pas d'ADR** requise pour `@lilypond` : une **fiche de tâche** suffit.
- **Validation** (voir `docs/harness/niveaux-validation.md`) : tests unitaires
  de génération `\lyricmode` (y compris cas limites : doublons de notes, notes
  hors 46 touches, altérations) + compilation test `lilypond` si l'outil est
  installé sur la machine (sinon signaler explicitement « compilation LilyPond
  non exécutée, binaire absent »).
