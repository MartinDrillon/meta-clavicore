---
description: Débloquer un incident sur MetaClavicore avec le Maître (diagnostic, ADR si besoin, orchestration de la chaîne)
agent: maitre
---
Reprends la situation décrite ci-dessous (scope, symptôme, logs utiles, fichiers
concernés, tentatives déjà faites). Applique la règle de périmètre à 3 niveaux
et n'ouvre que les `docs/harness/scopes/*.md` concernés. Diagnostique la cause
racine, puis fais corriger par la chaîne (skill `chaine`) ou rédige une ADR dans
`clavicore/docs/adr/` si le seuil est atteint. Un keycode ou combo Clavicore ne
prend jamais d'ADR : fiche de tâche citant `clavicore/docs/usage/keycodes.md`
et `clavicore/docs/usage/keycodes-software.md`. Respecte les invariants et le
budget de trois tentatives, puis rends le rapport final :

$ARGUMENTS
