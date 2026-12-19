# Scope `@bridge` — Compagnon PC Windows

Dossier : `bridge/` *(dépôt Git indépendant, ignoré par `.gitignore` racine — commandes Git via `git -C bridge ...` ; remote `MartinDrillon/bridge-.git`)*.

## Contexte et rôle

Logiciel compagnon résidant sur PC Windows (PC toujours allumé) qui fait le
lien entre **iteMX2** (`@zmk`), **Clavicore** (`@clavicore`) et l'usage
musical/pédagogique quotidien.

## Séparation en 3 couches de données (règle fondatrice)

1. **Table géométrique fixe (`bridge/`)** : maintenue à la main, associe
   `position iteMX2 (0..45) ↔ position Clavicore (1..84)`. **Ne contient aucune
   note musicale** et n'évolue que si le matériel change.
2. **Source musicale unique (`clavicore/firmware/clavier/src/keymap.c`)** :
   lue par `bridge/` lorsque nécessaire (mode nomade MIDI, affichage), jamais
   dupliquée à la main.
3. **Sous-couches musicales PC (`bridge/`)** : ajustables à chaud sans reflash
   ZMK, pour exposer armures, altérations, transpositions et rangées hautes du
   Clavicore depuis les 45 touches de jeu de `music_layer`.

## Fonctionnalités visées

- **Court terme (`iteMX2 → Clavicore` et entraînement nomade)** :
  - Intercepter les 45 codes HID uniques émis par `music_layer` de l'iteMX2,
    traduire via la table géométrique (`0..45 → 1..84`) + sous-couches PC, et
    injecter en USB Raw HID (`0x01 VIRT_KEY_EVENTS`, `0x02 VIRT_RELEASE_ALL`)
    vers le Clavicore (ADR-0033).
  - Mode **synthé / clavecin virtuel MIDI nomade** (PC + iteMX2 sans Clavicore
    branché) : lire directement `clavicore/firmware/clavier/src/keymap.c` pour
    reproduire le jeu musical en déplacement.
- **Moyen terme (symétrie bidirectionnelle `Clavicore ↔ PC`)** :
  - **Retour visuel pédagogique temps réel** sur PC à partir des événements
    `0x81 PHYS_KEY_EVENTS` et `0x82 STATUS`.
  - **Mode Clavier PC (`HOST_KBD`)** : quand le Clavicore passe en `HOST_KBD`
    (`0x04 SET_HOST_KBD` ou keycode `host_kbd`), traduire `0x81 PHYS_KEY_EVENTS`
    en frappe bureautique BÉPO fidèle à l'iteMX2 (`diteMX.keymap` et ses combos
    bureautiques), sans dupliquer de layout BÉPO dans le firmware C du Clavicore.

## Contrats transverses

- **`clavicore ↔ bridge`** : protocole USB Raw HID v1 défini par
  `clavicore/docs/adr/adr-0033-pont-usb-raw-hid-evenements-position-et-mode-clavier-pc.md`
  (VID `0xCAFE`, PID `0x4012`, Usage Page `0xFF60`, Usage `0x0061`, paquets
  64 o IN/OUT, types `0x01`..`0x04` et `0x81`..`0x83`, positions `1..84`) +
  lecture de `clavicore/firmware/clavier/src/keymap.c`.
- **`zmk ↔ bridge`** : 45 codes HID uniques de `music_layer` et touche bascule
  (pos 11) dans `zmk-config-itemMXdeux/config/diteMX.keymap`.
- **`bridge + clavicore → lilypond`** : la table géométrique de `bridge/`
  fournit la correspondance `position Clavicore ↔ position iteMX2` exploitée
  plus tard par `@lilypond`.

## Seuil d'ADR et validation

- **Pas d'ADR** pour la logique interne de `bridge/` : une **fiche de tâche**
  suffit. Une **ADR** (dans `clavicore/docs/adr/`) reste obligatoire si une
  évolution modifie le **contrat binaire Raw HID** (ADR-0033).
- **Validation** (voir `docs/harness/niveaux-validation.md`) :
  - Tests unitaires hôte du compagnon (encodage/décodage paquets 64 o,
    sous-couches, arbitre/purges côté hôte, parsing `keymap.c`).
  - **Test de cohérence automatique** vérifiant la table de `bridge/` contre
    `clavicore/firmware/clavier/src/keymap.c` et
    `zmk-config-itemMXdeux/config/diteMX.keymap` (unicité, bornes `0..45` /
    `1..84`, correspondance des 45 codes HID).
