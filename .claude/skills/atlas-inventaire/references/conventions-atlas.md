# Conventions de rangement du corpus Atlas

Détail volumineux déporté hors du `SKILL.md` (palier 3 : chargé seulement si la
tâche l'exige).

## Emplacement des documents

- Tout document du corpus vit sous `corpus/<sous-dossier>/`, **jamais** à la
  racine du dépôt (la racine est réservée à la config d'agent : `.claude/`,
  `.agents/`, `CLAUDE.md`, `notes-jalon.md`).
- `corpus/raw/` est l'état brut de départ : **ne pas le supprimer** (référence
  avant/après pour le module 2).

## Nommage des fichiers

- Nom de fichier = `slug` (kebab-case, minuscules, sans accents ni espaces),
  produit par `scripts/normaliser.sh`.
- Extension conservée d'après le type réel du contenu.

## Types de sources reconnus

`documentation` · `code` · `data` · `index` (cf. `contrat_substitution.types_sources_reconnus`
dans `corpus.manifest.json`). Le type `autre` renvoyé par le script signale un
cas ambigu : demander à l'humain, ne pas ranger à l'aveugle.

## Entrée dans le manifeste

Chaque document rangé ajoute **une** entrée à `corpus.manifest.json` → `sources[]` :

```json
{ "type": "documentation", "chemin": "corpus/<dossier>/<slug>.md", "description": "une ligne" }
```

- Le manifeste est le **seul** point d'entrée du corpus : aucune Skill ni script
  ne code un chemin de corpus en dur (contrat de substitution).
- `champs_obligatoires` d'une source : `type`, `chemin` (+ `description` recommandée).

## Idempotence

Avant d'ajouter une source, vérifier que le `chemin` n'existe pas déjà dans
`sources[]` (ré-inventorier un document ne doit pas créer de doublon). Le `sha12`
de la fiche permet de détecter un contenu identique rangé sous un autre nom.
