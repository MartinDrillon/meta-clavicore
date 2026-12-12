---
description: Poser un besoin à l'Architecte sur MetaClavicore (ADR dans clavicore/docs/adr/ si seuil atteint, sinon fiche de tâche puis chaîne automatique)
agent: architecte
---
Traite la demande suivante selon ta procédure MetaClavicore : applique la règle
de périmètre à 3 niveaux (annonce le scope si aucun tag `@clavicore`/`@zmk`/
`@bridge`/`@lilypond`/`@global` n'est donné, et n'ouvre que les fiches
`docs/harness/scopes/*.md` concernées). Présente d'abord en termes concrets ce
que tu constates, ce que tu proposes et ce que ça change pour moi. Applique le
seuil d'ADR (obligatoire pour `@clavicore` structurant et toute évolution du
contrat binaire Raw HID ; fiche de tâche suffisante pour `@zmk`, `@bridge`,
`@lilypond` et tout keycode/combo Clavicore en citant
`clavicore/docs/usage/keycodes.md` et
`clavicore/docs/usage/keycodes-software.md`). Demande ma validation avant de
lancer la chaîne :

$ARGUMENTS
