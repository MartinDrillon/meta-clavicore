# AGENTS.md — MetaClavicore

Aiguilleur racine injecté dans chaque session Kilo (ne le relis pas). En cas de
conflit avec un prompt utilisateur, ce fichier et les invariants du scope
concerné gagnent : signale le conflit plutôt que de l'ignorer.

## Vision (3 couches de données)

**MetaClavicore** unifie le clavecin automatique **Clavicore**, le clavier split
BÉPO **iteMX2** (même géométrie sur 46 touches), le compagnon PC **`bridge/`**
et l'aide au déchiffrage **`lilypond/`** autour de la **position physique
canonique Clavicore (`1..84`)**. Trois sources de vérité strictement séparées :
1) **géométrie** fixe `0..45 ↔ 1..84` dans `bridge/` (zéro note) ;
2) **musical** unique dans `clavicore/firmware/clavier/src/keymap.c` (zéro note
dans ZMK, zéro BÉPO en C dans le Clavicore) ;
3) **affichage partition** (étiquettes courtes + règles de sélection) dans `lilypond/`.

## Carte des 4 scopes

| Tag | Dossier | Git | Référence à lire |
|---|---|---|---|
| `@clavicore` | `clavicore/` | clone indépendant (`git -C clavicore`) | `docs/harness/scopes/clavicore.md` |
| `@zmk` | `zmk-config-itemMXdeux/` | clone indépendant (`git -C zmk-config-itemMXdeux`) | `docs/harness/scopes/zmk.md` |
| `@bridge` | `bridge/` | clone indépendant (`git -C bridge`) | `docs/harness/scopes/bridge.md` |
| `@lilypond` | `lilypond/` | clone indépendant (`git -C lilypond`) | `docs/harness/scopes/lilypond.md` |

**Obligatoire** : dès qu'une tâche touche `clavicore/` ou un contrat lié, lis
`docs/harness/scopes/clavicore.md` **avant toute action** — il porte les **6
invariants non négociables** (dont la sécurité électrique 24V/20A et l'invariant
6 sur les positions libres du keymap).

## Carte des 3 contrats transverses

| Contrat | Interface | Contrôle d'impact croisé |
|---|---|---|
| `clavicore ↔ bridge` | USB Raw HID v1 (ADR-0033, `0xCAFE:0x4012`, 64 o, pos `1..84`) + `keymap.c` | Évolution binaire = ADR obligatoire + mise à jour `bridge/` ; retouche `keymap.c` = vérifier parser/tests `bridge/`. |
| `zmk ↔ bridge` | 45 codes HID uniques `music_layer` + bascule pos 11 (`diteMX.keymap`) + table `0..45 ↔ 1..84` | Tout changement de code HID ou géométrie = mettre à jour `bridge/` et lancer le test de cohérence. |
| `bridge + clavicore → lilypond` | Table géométrique `bridge/` + `keymap.c` → `\lyricmode` | Retouche géométrie ou `keymap.c` = vérifier tests de génération `lilypond/`. |

## Règle de périmètre à 3 niveaux (anti-explosion de contexte)

1. **Tag explicite** (`@clavicore`, `@zmk`, `@bridge`, `@lilypond`,
   `@clavicore+@bridge`, `@global`) : périmètre strictement limité aux dossiers
   nommés et aux contrats qui les relient.
2. **Sans tag** : déduis le(s) scope(s) depuis la carte, n'ouvre que les
   `docs/harness/scopes/*.md` concernés, et **annonce en 1 ligne le périmètre
   retenu avant toute exploration**. Interdiction d'explorer les autres dossiers
   sans lien avec un contrat.
3. **`@global` ou changement de contrat / géométrie matérielle** : vérifie
   explicitement les impacts dans tous les sous-projets reliés.

## Rôles, workflow et commandes

```
Humain ⇄ Architecte ── ADR ? ── validation humaine ──┐
                                                     ▼
   (automatique, sous-agents)  codeur → validateur ⟲ codeur → doc-aval → rapport
     Blocage → l'humain lance /maitre
```

- **Architecte** (`/adr`) : interlocuteur principal, décide, écrit les ADR dans
  `clavicore/docs/adr/` (validation humaine), orchestre la chaîne. Pas de code.
- **Maître** (`/maitre`) : même rôle, modèle le plus puissant (`claude-opus-5.5`),
  diagnostic en profondeur et terminal ; lancé en cas de blocage.
- **Sous-agents de chaîne** (lancés par `task`, aussi invocables à la main) :
  **Codeur** (`/implementer`), **Validateur** (`/valider`, grille
  `docs/harness/niveaux-validation.md`), **doc-aval** (`/documenter-aval`, sauté
  pour un diff N0 purement documentaire), **Explorateur** (`/explorer`, lecture
  seule). Retour obligatoire : `STATUT: OK|ECHEC|BLOQUE` (≤ 30 lignes) ; aucun
  sous-agent n'interroge l'humain (`BLOQUE` relayé par l'orchestrateur).
- **Hors chaîne** : **Harness** (`/harness`, modifie uniquement `.kilo/`,
  `AGENTS.md`, `kilo.json`, `docs/harness/`) et **Structurateur** (`/structurer`,
  `mistral-large-4`, clarté du dépôt et doc sans changement de comportement ;
  maintient liens/chemins sans jamais toucher aux règles, invariants, modèles,
  permissions ou décisions d'ADR).

**Seuil d'ADR** : obligatoire pour `@clavicore` (architecture firmware,
`clavicore/shared/protocol/`, fonction majeure, dérogation à un invariant) et
toute évolution du **contrat binaire Raw HID**. **Fiche de tâche suffisante**
pour `@zmk`, `@bridge`, `@lilypond`, ainsi que pour tout keycode/combo Clavicore
(hors interface partagée).

**Hygiène** : source unique de chaîne dans `.kilo/skill/chaine/SKILL.md`, carte
doc dans `docs/harness/README.md`. Chercher avant de lire, déléguer les
recherches à `explorateur`, rediriger les logs volumineux vers un fichier.
Aucun commit ni flash automatique. **Une session = une demande** (repartir
d'une session neuve après le rapport final).
