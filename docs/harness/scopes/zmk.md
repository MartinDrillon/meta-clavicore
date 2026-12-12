# Scope `@zmk` — Clavier split BLE iteMX2 (ZMK)

Dossier : `zmk-config-itemMXdeux/` *(dépôt Git indépendant, ignoré par `.gitignore`
racine — commandes Git via `git -C zmk-config-itemMXdeux ...`)*.

## Contexte

Clavier bureautique ergonomique split Bluetooth **iteMX2** (46 touches = 3×6 + 5
pouces par main, 2× Seeed XIAO BLE, firmware ZMK, disposition BÉPO) qui partage
la même forme physique que la zone centrale/basse du Clavicore.

Le dépôt reste **100 % pur ZMK** pour préserver le workflow GitHub Actions
(`build.yaml` + `config/` à la racine du dépôt) qui compile `diteMX_left`,
`diteMX_right` et `settings_reset` sur `xiao_ble//zmk`.

## Fichiers clés

- `zmk-config-itemMXdeux/config/diteMX.keymap` : couches, behaviors et combos.
- `zmk-config-itemMXdeux/config/keys_bepo.h` : définitions BÉPO.
- `zmk-config-itemMXdeux/config/diteMX.conf`, `mouse.dtsi`, `west.yml`, `build.yaml`.
- `zmk-config-itemMXdeux/readme.md` : présentation du clavier.

## Principe d'isolation (couche de données)

**Aucune note musicale dans ZMK.** L'iteMX2 n'embarque aucune connaissance du
keymap musical du Clavicore ni des sous-couches musicales : modifier
`clavicore/firmware/clavier/src/keymap.c` ou une sous-couche PC ne doit
**jamais** nécessiter de reflasher l'iteMX2.

## Décisions arrêtées (prêtes à implémenter par la chaîne)

- **Variante A — Couche musicale unique (`music_layer`)** dans
  `config/diteMX.keymap` :
  - Émet **45 codes HID simples et uniques** sur les 45 touches de jeu.
  - **Aucun** tap-hold (`&lt` / `&mt`), **aucun** mod-morph (`&AHOH` /
    `&APOGUI`), **aucun** doublon (ex. pas deux `BSPC`), **aucun** `&mo`
    musical : 0 ms de latence sur les 45 touches de jeu.
  - Les sous-couches musicales (armures, altérations, transpositions, rangées
    hautes) vivent côté `@bridge` pour ajustement à chaud sans reflash ZMK.
- **Touche dédiée de bascule `default ↔ music_layer`** :
  - Emplacement : **`ç` (position 11)** dans la numérotation `0..45` de
    `diteMX.keymap`.
  - Comportement : seuil de maintien **`350 ms`**, `flavor = "tap-preferred"`
    en BÉPO (préserve la frappe normale de `ç` au tap ; maintien 350 ms pour
    entrer dans `music_layer` et pour en sortir).
- **Combos bureautiques ZMK** :
  - Les **22 combos bureautiques actifs** de `diteMX.keymap` (dont
    `bt_profile_0` sur `9 10 11`, `bt_profile_1` sur `21 22 23`, `bt_profile_2`
    sur `33 34 35` et `bt_clear` sur `11 23 35`) doivent être restreints aux
    couches bureautiques via `layers = <default lower raise>;`, afin de ne
    jamais se déclencher pendant le jeu dans `music_layer`.

## Contrat transverse (`zmk ↔ bridge`)

- Toute modification de la liste des 45 codes HID de `music_layer`, de la
  touche de bascule (pos 11) ou de la numérotation des positions `0..45`
  impacte `@bridge` (décodage des codes HID et table géométrique `0..45 ↔ 1..84`).
- Vérifier le test de cohérence automatique dans `bridge/` dès qu'il existe.

## Seuil d'ADR et validation

- **Pas d'ADR** requise pour `@zmk` : une **fiche de tâche** suffit.
- **Validation** (voir `docs/harness/niveaux-validation.md`) : contrôle syntaxe
  DTS, vérification des 46 bindings par couche, unicité stricte des 45 codes
  HID de `music_layer`, absence de conflit combos/positions/couches. La
  compilation firmware `.uf2` s'effectue via **GitHub Actions** au push de
  `zmk-config-itemMXdeux/`.
