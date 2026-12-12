# Niveaux de validation (N0 / N1 / N2) par sous-projet

Source unique de la profondeur de validation. Lue par l'Architecte et le Maître
(qui fixent un plancher dans la fiche de tâche) et par le Validateur (qui
recalcule le niveau depuis le diff du ou des dépôts touchés).

## 1. Scope `@clavicore` (`clavicore/`, diff via `git -C clavicore diff`)

| Niveau | Déclencheur (contenu du diff) | Ce que fait le Validateur (dans `clavicore/`) |
|---|---|---|
| **N0** | Constantes, textes de log, commentaires, noms, doc embarquée. Aucune logique modifiée. | Build de la **carte concernée** + `clavicore/tests/host/run_host_tests.ps1`. |
| **N1** | Logique firmware **sans** `clavicore/shared/protocol/`, sans pilote solénoïde, sans CAN, sans ISR/PIO/DMA, sans persistance flash. | Build **Clavier et Moteur** + `clavicore/tests/host/run_host_tests.ps1` complet. |
| **N2** | Tout diff touchant `clavicore/shared/protocol/`, le protocole binaire Raw HID, le pilote solénoïde (activation, profil, PWM, IPROPI), le CAN (`can2040`, trames), une ISR/PIO/DMA, la persistance flash, ou le partage Core 0 / Core 1. | N1 + résumé de taille des régions mémoire (RAM/Flash) + **liste courte de tests banc** à faire par l'humain (quoi, où, résultat attendu). |

- **Keycode/combo Clavicore** : N1 dès qu'un comportement change (logique
  Clavier) ; N0 si seule une position du keymap change (données, aucun code).
  Un diff qui touche `clavicore/shared/protocol/` reste N2.
- Si `clavicore/firmware/clavier/src/keymap.c` change et que `bridge/` ou
  `lilypond/` possèdent des tests de cohérence/parsing, les exécuter aussi.

## 2. Scope `@zmk` (`zmk-config-itemMXdeux/`, diff via `git -C zmk-config-itemMXdeux diff`)

| Niveau | Déclencheur (contenu du diff) | Ce que fait le Validateur |
|---|---|---|
| **N0** | Documentation (`readme.md`), commentaires DTS uniquement. | Relecture ciblée, vérification absence de modification fonctionnelle. |
| **N1** | Modification de `config/diteMX.keymap`, `config/keys_bepo.h`, `config/diteMX.conf`, `config/mouse.dtsi`, `build.yaml`. | Contrôle syntaxe DTS (accolades, `#define`, labels, comptage exact de 46 bindings par couche), unicité stricte des 45 codes HID sur `music_layer`, vérification des `layers = <...>` sur les combos et absence de conflit positions/combos + test de cohérence `bridge/` s'il existe. |

- La compilation firmware `.uf2` (`diteMX_left`, `diteMX_right`) s'effectue par
  **GitHub Actions** au push de `zmk-config-itemMXdeux/` : le Validateur le
  rappelle explicitement comme vérification restant à faire au push/flash.

## 3. Scope `@bridge` (`bridge/`, diff dans le dépôt racine `MetaClavicore/`)

| Niveau | Déclencheur (contenu du diff) | Ce que fait le Validateur |
|---|---|---|
| **N0** | Documentation, commentaires, renommage interne sans impact logique. | Relecture / lint éventuel + suite de tests existante si rapide. |
| **N1** | Logique compagnon PC (sous-couches, mode nomade MIDI, affichage, émulation BÉPO, parsing `keymap.c`). | Tests unitaires hôte complets de `bridge/` + **test de cohérence automatique** contre `clavicore/firmware/clavier/src/keymap.c` et `zmk-config-itemMXdeux/config/diteMX.keymap`. |
| **N2** | Modification du protocole Raw HID côté hôte ou de la table géométrique fixe `0..45 ↔ 1..84`. | N1 + **liste courte de tests manuels** sur matériel réel (iteMX2 + Clavicore branché en USB Raw HID) à faire par l'humain. |

## 4. Scope `@lilypond` (`lilypond/`, diff dans le dépôt racine `MetaClavicore/`)

| Niveau | Déclencheur (contenu du diff) | Ce que fait le Validateur |
|---|---|---|
| **N0** | Documentation, commentaires, fichiers de partition sans changement de script. | Relecture / compilation test `lilypond` si disponible. |
| **N1** | Script de génération `\lyricmode`, table d'étiquettes courtes, règles de sélection musicale. | Tests unitaires de génération `\lyricmode` (doublons, notes hors 46 touches, altérations) + compilation test `lilypond` si le binaire est disponible sur la machine (sinon le signaler explicitement). |

## 5. Règles communes (tous scopes et `@global`)

1. L'Architecte (ou le Maître) fixe un **plancher** dans la fiche de tâche.
2. Le Validateur **recalcule** le niveau depuis le diff réel de chaque dépôt
   touché (`git -C clavicore diff --stat`, `git -C zmk-config-itemMXdeux diff --stat`,
   `git diff --stat` racine) et retient **le plus élevé** des deux. Il peut
   monter, jamais descendre.
3. En cas de diff **multi-scope** ou touchant un **contrat transverse**,
   appliquer la validation de chaque scope impacté et exécuter les tests de
   cohérence croisée.
4. En cas d'hésitation entre deux niveaux, prendre le plus élevé.
5. Le niveau réellement appliqué figure sur la deuxième ligne du rapport
   (`NIVEAU: N0 | N1 | N2 (...)`).
6. Les tests banc / manuels de N2 sont **minimaux, lisibles par un humain et
   réversibles** (un flag à retirer, aucun état flash modifié durablement).
7. Le Validateur ne conclut jamais « mettez à jour vos cartes » sans preuve :
   l'identité du firmware Clavicore au boot figure dans le journal CDC
   (ADR-0017), c'est la seule preuve admise.
