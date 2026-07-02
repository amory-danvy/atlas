---
name: atlas-inventaire
description: Normalise et inventorie de nouveaux documents avant de les ranger dans le corpus Atlas, et met à jour corpus.manifest.json. Utiliser lorsque l'utilisateur mentionne l'ajout, la réception, l'import ou la normalisation de documents (PDF, markdown, code, données) dans Atlas, même s'il ne nomme pas la Skill. Ne pas utiliser pour interroger ou explorer le corpus déjà rangé.
metadata:
  version: "1.0.0"
  changelog: "1.0.0 - inventaire initial : normalisation + fiche déterministe + entrée manifeste"
---

# atlas-inventaire

Transforme un geste répété — normaliser puis inventorier un nouveau document
avant de le ranger dans Atlas — en une procédure fiable et rejouable.

## Quand elle s'applique

Dès qu'un ou plusieurs nouveaux documents doivent entrer dans le corpus Atlas
(réception, ajout, import, normalisation).

## Procédure

1. **Normaliser + fiche d'inventaire** — pour chaque document, exécuter le script
   (ne pas lire son code : seule sa sortie entre en contexte) :

   ```
   scripts/normaliser.sh <chemin-du-document>
   ```

   Il renvoie une fiche JSON déterministe : `type`, `titre`, `slug`, `lignes`,
   `mots`, `octets`, `sha12`.

2. **Ranger** le document sous `corpus/<sous-dossier>/<slug>.<ext>` (jamais à la
   racine du dépôt). Conventions de nommage et de rangement : voir
   [references/conventions-atlas.md](references/conventions-atlas.md).

3. **Inventorier** — ajouter une entrée à `corpus.manifest.json` dans `sources[]`,
   de la forme `{ "type": <type>, "chemin": <chemin_rangé>, "description": <1 ligne> }`,
   en réutilisant `type` et `chemin` de la fiche. Le manifeste est le **seul**
   point d'entrée du corpus : aucun chemin en dur ailleurs.

4. **Ne rien inventer** — si le script renvoie `type: "autre"` ou un titre vide,
   demander la catégorie et la description à l'humain plutôt que de deviner.
