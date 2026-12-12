# Scope `@clavicore` — Firmware Clavicore (Clavier + Moteur)

Dossier : `clavicore/` *(dépôt Git indépendant, ignoré par `.gitignore` racine — commandes Git via `git -C clavicore ...`)*.

## Contexte

Clavecin automatique en deux sous-systèmes reliés en CAN : une carte **Clavier**
(Pico 2 / RP2350, matrice 80 touches dont 8 switchs de contrôle, 82 touches
câblées sur 84 positions canoniques `1..84`, 30 LED RGB, MIDI USB+DIN, CDC,
Raw HID) et jusqu'à 5 cartes **Moteur** interchangeables (RP2354B, 12 solénoïdes
max chacune via drivers DRV8874, 49 solénoïdes au total) alimentées en 24V/20A.

Source unique du comportement musical : `clavicore/firmware/clavier/src/keymap.c`
(`position Clavicore 1..84 → note/keycode`). Aucun layout BÉPO n'est dupliqué en
C dans le Clavicore.

## Invariants non négociables

Ils priment sur toute optimisation ou suggestion « pratique ». Un agent qui
devrait en enfreindre un s'arrête et demande confirmation humaine. (Dans ce
scope, `docs/adr/` désigne `clavicore/docs/adr/`.)

1. **Pas de remapping automatique.** L'auto-test IPROPI n'est exécuté que sur
   demande explicite (bouton Moteur maintenu 3 s), jamais au boot. Toute
   divergence entre un résultat d'auto-test (ou la liste d'UID présents au
   boot) et la table de commissioning côté Clavier doit être **signalée
   explicitement** (SysEx STATUS, log CDC, refus d'activer le canal concerné).
   Jamais de correction silencieuse.
2. **Les cartes moteur sont anonymes.** Elles exécutent toutes le même
   firmware, s'identifient uniquement par leur UID 64 bits RP2350 et
   n'embarquent aucune connaissance de leur rôle musical. Ce rôle vit
   uniquement dans la table de commissioning (UID → canal → touche) côté
   Clavier.
3. **La table de commissioning est persistante et côté Clavier.** C'est la
   seule source de vérité sur « quel solénoïde joue quelle touche ».
4. **Les limites d'activation des solénoïdes sont celles du profil défini par
   l'humain** (ADR-0014 : toutes les limites sont des données du profil Clavier,
   appliquées par la couche pilote Moteur, jamais figées dans le firmware).
   **Aucun agent n'ajoute, ne durcit ni ne retire une limite électrique de sa
   propre initiative** (bridage, plafond, coupure, budget thermique). En cas de
   doute de sécurité, l'agent le signale à l'humain (« Question sécurité »)
   *avant* de rédiger une ADR ou d'implémenter, et attend sa réponse. Reformulé
   le 2026-10-25 sur demande humaine ; l'ancien texte (fenêtre 2–3 A, dérogations
   MAINTENANCE/HOLD d'ADR-0006/0007) est remplacé par ADR-0014.
5. **Un changement d'interface partagée** (structure d'un message CAN, format
   de la table de commissioning, contrat d'une HAL) nécessite une ADR
   (`docs/adr/`) *avant* l'implémentation. Jamais après, jamais en même temps
   dans le même commit sans référence à l'ADR.
6. **Les positions de keycodes dans le keymap ne sont jamais normatives.**
   Aucune ADR ni test ne fige la position d'un keycode ; elles appartiennent à
   l'humain, qui les modifie à la volée.

## Frontières de modules

```
clavicore/firmware/clavier/   → logique carte Clavier (RP2350)
clavicore/firmware/moteur/    → logique carte Moteur (RP2354B), identique sur les 5 cartes
clavicore/shared/protocol/    → schéma des messages CAN, table de commissioning : SOURCE UNIQUE
clavicore/shared/hal/         → interfaces matérielles réutilisables (si pertinent entre cartes)
```

`clavicore/firmware/clavier/` et `clavicore/firmware/moteur/` ne redéfinissent **jamais** une
structure de message ou un format de table déjà défini dans
`clavicore/shared/protocol/` : ils l'importent. Si le besoin dépasse ce que
`clavicore/shared/protocol/` permet, c'est un signal pour écrire une ADR dans
`clavicore/docs/adr/`, pas pour dupliquer.

## Conventions et règles propres au scope

- **Langage** : C (Pico SDK), pas de C++ sauf justification dans une ADR.
- **Tests** : toute fonction touchant au CAN, au MIDI, au Raw HID ou aux
  solénoïdes a un test unitaire hôte ou, à défaut, un test manuel documenté
  dans `clavicore/tests/`.
- **Erreurs** : gestion d'erreur explicite (pas de `// TODO handle error`) sur
  tout chemin touchant à l'activation d'un solénoïde ou à la validation de
  commissioning.
- **Langue** : commentaires et noms de fonctions en français ou en anglais,
  **cohérents dans un même fichier**.
- **Keycodes et combos** : jamais d'ADR (seul un changement d'interface
  partagée, invariant 5, reste soumis à ADR). Fiche de tâche citant
  `clavicore/docs/usage/keycodes.md` (comportement musical) et
  `clavicore/docs/usage/keycodes-software.md` (fonctionnement logiciel) ;
  `doc-aval` met les deux fichiers à jour. Aucune position de keycode n'est
  documentée (invariant 6).
- **Lectures coûteuses** : partir de `clavicore/docs/adr/INDEX.md` et n'ouvrir
  que les ADR utiles. Ne jamais lire `clavicore/docs/specs/Detail_architecture.md`
  en entier (33 lignes de ~400 octets) : faire extraire la section utile par
  `explorateur`. Même règle au-delà de ~10 Ko.
- **Identité du firmware** : ne jamais attribuer un symptôme à une carte « pas
  à jour » sans preuve par la ligne d'identité du journal CDC au boot
  (ADR-0017).

## État acquis — Pont USB Raw HID (ADR-0033)

**ADR-0033** (`clavicore/docs/adr/adr-0033-pont-usb-raw-hid-evenements-position-et-mode-clavier-pc.md`,
`Accepted`, `2026-12-12`) est **implémentée, validée en N2 et documentée**
(builds Clavier et Moteur à 0 warning, 2 256 tests hôtes OK ; essais banc
après flash restants) :

- **USB composite simultané** : **MIDI + CDC (PuTTY) + Raw HID** — VID `0xCAFE`,
  PID `0x4012`, Usage Page `0xFF60`, Usage `0x0061`, paquets fixes 64 octets
  IN/OUT, polling `1 ms`.
- **Protocole binaire v1** (en-tête `byte[0] = 0x01`, `byte[1] = msg_type`,
  `byte[2] = payload_len` `0..61`, zéro-paddé) :
  - **OUT (PC → Clavicore)** : `0x01 VIRT_KEY_EVENTS` (1..30 paires
    `[pos 1..84, 0/1]`), `0x02 VIRT_RELEASE_ALL`, `0x03 GET_STATUS`,
    `0x04 SET_HOST_KBD` (`0/1`).
  - **IN (Clavicore → PC)** : `0x81 PHYS_KEY_EVENTS` (scan physique uniquement,
    sans écho des événements virtuels), `0x82 STATUS` (`[flags, 84, virt_held,
    phys_held]`), `0x83 PROTOCOL_ERROR` (`[rejected_type, reason 1..5]`).
- **Arbitre et sécurité musicale** : `effective = phys || virt`, purges
  anti-notes-collées sur déconnexion USB / `VIRT_RELEASE_ALL` / `MAINTENANCE` /
  `HOST_KBD`.
- **Mode Clavier PC** : keycode `host_kbd` (`0x1700`, kind 23, non assigné dans
  `keymap.c`), logs CDC préfixés `[BRIDGE]`.

## Contrats et impacts croisés

- Modifier `clavicore/firmware/clavier/src/keymap.c` impacte le mode nomade
  MIDI de `@bridge` et la génération de paroles de `@lilypond` (invariant 6 :
  positions libres, les consommateurs relisent `keymap.c`).
- Toute évolution du protocole binaire Raw HID exige une **ADR** dans
  `clavicore/docs/adr/` avant implémentation et un contrôle d'impact sur
  `@bridge`.

## Repères build / test / documentation

- Build Clavier : `clavicore/tests/build_clavier_windows.md`
- Build Moteur : `clavicore/tests/build_moteur_windows.md`
- Tests hôtes : `clavicore/tests/host/run_host_tests.ps1`
- Grille de validation : `docs/harness/niveaux-validation.md` (N0 / N1 / N2)
- Caches CMake (`clavicore/build/`) : chemins absolus ; dans un worktree,
  reconfigurer dans un dossier de build propre.
