---
name: chaine
description: Procédure d'orchestration de la chaîne automatique codeur → validateur → doc-aval par sous-agents sur MetaClavicore. À charger par l'Architecte ou le Maître dès qu'une décision (ADR acceptée ou fiche de tâche) doit être réalisée.
---

# Chaîne automatique de réalisation — MetaClavicore

Source unique de la chaîne. Utilisée par `architecte` et `maitre` (même procédure,
seul le modèle diffère). Les sous-agents sont lancés avec l'outil `task` ;
ils ne peuvent **pas** poser de question à l'humain.

## 1. Quand lancer la chaîne

- **Avec ADR** (`@clavicore` au-delà du seuil ou évolution du contrat binaire
  Raw HID) : l'humain a passé l'ADR de `clavicore/docs/adr/` en `Accepted` (ou
  dit explicitement « go » sur l'ADR). Étapes : `codeur → validateur → doc-aval`.
  Si l'ADR est large ou touche `clavicore/shared/protocol/`, plusieurs modules
  ou un contrat transverse, l'orchestrateur inclut directement la liste des
  fichiers et appelants impactés dans la fiche de tâche (via `explorateur`).
- **Sans ADR** (`@zmk`, `@bridge`, `@lilypond`, retouche courante `@clavicore`,
  ajout ou modification de keycode/combo Clavicore) : une **fiche de tâche**
  suffit. Étapes : `codeur → validateur → doc-aval*`. * `doc-aval` est sauté si
  le diff est purement documentaire (N0) et que la fiche nomme déjà le fichier :
  le Codeur écrit la doc.
- Avant tout lancement : l'humain a validé (ADR acceptée ou « go » sur la
  fiche). Une dérogation à un invariant de `docs/harness/scopes/clavicore.md`
  exige une validation humaine explicite, sans exception.

## 2. Fiche de tâche (à écrire avant de lancer)

Dans le prompt du premier sous-agent, pas dans un fichier :

```
SCOPE      : @clavicore | @zmk | @bridge | @lilypond | multi (...)
CONTRATS   : <contrat(s) transverse(s) impacté(s), ou « aucun »>
OBJECTIF   : <1-2 phrases, comportement attendu pour l'humain>
PÉRIMÈTRE  : <fichiers / module ; appelants impactés si ADR large ou transverse>
ADR        : <chemin dans clavicore/docs/adr/ ou « aucune »>
RÉFÉRENCE  : <docs/harness/scopes/<scope>.md, ADR, clavicore/docs/usage/keycodes*.md, ou « aucune »>
NIVEAU MIN : N0 | N1 | N2   (grille : docs/harness/niveaux-validation.md)
HORS PÉRIMÈTRE : <ce qu'on ne touche pas>
TEST HUMAIN ATTENDU : <le plus petit test banc / manuel / CI utile, ou « aucun »>
```

## 3. Séquence d'appels

Chaque sous-agent est lancé avec un prompt **autosuffisant** (fiche + chemins à
lire + rapport du précédent), sans recopier l'historique. Au premier appel son
contexte est vierge ; au 2e tour, reprends la session existante (`task_id`).

1. `codeur` : implémente, rend la liste des fichiers modifiés ;
   l'orchestrateur conserve le `task_id` rendu par l'outil.
2. `validateur` : applique la grille du ou des scopes
   (`docs/harness/niveaux-validation.md`, plancher de la fiche relevé depuis le
   diff réel), rend `OK` ou `ECHEC`.
3. Si `ECHEC` de code : **reprends la session du Codeur** (`task_id`) avec le
   rapport, puis **reprends la session du Validateur** au lieu d'en créer une
   neuve. **Un aller-retour pour N0/N1, deux pour N2 au plus.**
4. Si `OK` : `doc-aval` (sauf diff purement documentaire N0, déjà écrit par le
   Codeur) avec le rapport du Validateur.

## 4. Format de retour des sous-agents (obligatoire, 30 lignes max)

Première ligne : `STATUT: OK | ECHEC | BLOQUE`. Taille : 30 lignes au plus.
Puis : résultat, fichiers concernés, détails dans un fichier si besoin (pas
dans la réponse).
`BLOQUE` = question que le sous-agent ne peut pas trancher (interface
manquante, décision d'architecture, doute de sécurité, information
indisponible) ; le sous-agent écrit la question en une phrase.

## 5. Traitement des retours

- `BLOQUE` : arrête la chaîne, pose la question à l'humain en termes concrets.
  Ne la tranche pas à sa place.
- Interface partagée manquante ou à changer (`clavicore/shared/protocol/` ou
  contrat binaire Raw HID) : nouvelle ADR dans `clavicore/docs/adr/`
  (validation humaine), jamais de contournement.
- Keycode/combo Clavicore : jamais d'ADR. La fiche cite
  `clavicore/docs/usage/keycodes.md` et
  `clavicore/docs/usage/keycodes-software.md` ; `doc-aval` met les deux à jour.
- Doute de sécurité (`@clavicore`) remonté par un sous-agent : **« ⚠ Question
  sécurité »** à l'humain avant toute poursuite.
- Même échec après le nombre d'allers-retours autorisé (1 pour N0/N1, 2 pour
  N2) : arrête-toi. Architecte : demande à l'humain de lancer `/maitre` avec un
  dossier d'incident (scope, symptôme, extrait de log utile, fichiers, ce qui a
  été tenté). Maître : applique son budget (3 tentatives) puis rapporte à
  l'humain.
- Une limite matérielle non prévue (RAM/Flash, timing, charge) remonte comme
  question à l'humain, avec les chiffres.

## 6. Rapport final à l'humain

En termes concrets, pas en jargon d'ADR : **ce qui change pour toi**
(comportement, PuTTY, câblage, compagnon PC, ZMK), **ce qui a été validé**
(scope, niveau, commandes, résultats), **ce qu'il te reste à tester sur banc /
en CI** (liste courte, réversible), **fichiers modifiés**. Rien n'est commité :
l'humain décide. Pour annuler : `git -C clavicore restore …`,
`git -C zmk-config-itemMXdeux restore …` ou `git restore …` selon le dépôt.
Termine en rappelant qu'une nouvelle demande repart d'une **session neuve** :
le contexte de la chaîne ne sera plus utile et reste refacturé à chaque tour.

## 7. Interdits

- Pas d'invention d'interface partagée, pas de modification de
  `clavicore/shared/protocol/` ni du contrat binaire Raw HID sans ADR
  référencée.
- Pas d'ADR pour `@zmk`, `@bridge` (hors Raw HID), `@lilypond`, ni pour un
  keycode ou combo Clavicore (sauf interface partagée, invariant 5).
- **Aucun bridage électrique** (plafond, coupure, budget thermique) ajouté de sa
  propre initiative : invariant 4 de `docs/harness/scopes/clavicore.md`.
- **Aucune attribution à une version de firmware non à jour**, sauf preuve par
  l'identité du firmware dans le journal de boot (ADR-0017).
- Pas de commit, pas de flash de carte, pas de modification de l'environnement
  machine.
