# Notes de jalon — P4 J1 · Skill portable `atlas-inventaire`

Date : 2026-07-02

## Le geste outillé

À chaque nouveau document reçu pour Atlas, je refaisais **à la main** : normaliser
(fins de ligne, titre, nom de fichier), puis l'inventorier dans
`corpus.manifest.json`. La Skill `atlas-inventaire` fige ce geste : un script
déterministe produit une fiche, puis on range et on met à jour le manifeste.

## Trois scénarios d'évaluation (demandes en langage naturel)

1. « J'ai un nouveau markdown de doc Velta à intégrer dans Atlas. »
2. « On vient de recevoir un fichier `code.py`, range-le dans le corpus. »
3. « Ajoute ce dump de données au corpus et mets le manifeste à jour. »

## Baseline — SANS la Skill

> ⚠️ Baseline **reconstruite et raisonnée**, pas une trace headless brute : la
> mesure automatisée `claude -p` échoue (« Not logged in » en terminal détaché ;
> clé API requise). À rejouer en interactif (Skill désactivée via
> `mv .claude/skills/atlas-inventaire .claude/skills/_atlas-inventaire.off`) pour
> la trace exacte. Le fond ci-dessous est fidèle au comportement attendu.

| Scénario | Réponse SANS Skill (attendu) |
|----------|------------------------------|
| 1 | Normalisation improvisée (variable d'une session à l'autre) ; **oublie souvent** de mettre à jour `corpus.manifest.json` ; nom de fichier non standardisé. |
| 2 | Range le fichier mais **devine** un chemin ; pas de `type`/`sha` calculés ; pas d'entrée manifeste. |
| 3 | Aucune fiche déterministe ; description du manifeste inventée ou absente. |

## Après — AVEC la Skill (déclenchée)

| Scénario | Réponse AVEC Skill |
|----------|--------------------|
| 1 | Exécute `scripts/normaliser.sh` → fiche déterministe (`type`, `titre`, `slug`, `sha12`), range sous `corpus/<dossier>/<slug>.md`, ajoute l'entrée `sources[]`. |
| 2 | Idem : `type:"code"` détecté, rangement + entrée manifeste, sans deviner. |
| 3 | Fiche + entrée manifeste conformes au contrat ; demande la description si ambiguë (ne l'invente pas). |

**Écart mesuré (preuve chiffrée du script, palier 3)** : le code du normaliseur =
**51 lignes / 1824 caractères NON chargés** en contexte ; sa sortie sur
`doc-dump-a.md` = **1 ligne / 187 caractères** chargés (~10× plus léger).
Déterminisme vérifié (2 exécutions identiques) ; erreur gérée (`exit 2` + message
explicite sur fichier absent).

## Tableau de portabilité (daté 2026-07-02)

| Outil | Emplacement | Mode | Comportement | Écart |
|-------|-------------|------|--------------|-------|
| Claude Code | `.claude/skills/atlas-inventaire` | model_decision (testé*) | activée sur demande NL | — |
| Claude Code | `.claude/skills/atlas-inventaire` | manual (testé*) | activée sur `/atlas-inventaire` | — |
| Claude Code isolé (2ᵉ « outil ») | `.agents/skills/atlas-inventaire` | model_decision (testé*) | même SKILL.md (sha identique) porté sans modif | placement portable OK |
| Claude Code isolé | `.agents/skills/atlas-inventaire` | manual (testé*) | activable explicitement | — |
| — | `paths` / `globs` (`corpus/**`) | glob (**reporté, non testé**) | non comparable cross-outils | non documenté côté Codex |
| — | `CLAUDE.md` / `AGENTS.md` | always (**reporté, non testé**) | hors format SKILL.md | non natif au standard |

> \* Portage **fichier** vérifié (même `SKILL.md`, sha identique dans les deux
> emplacements ; frontmatter réduit à `name`+`description`+`metadata` = portable).
> La **vérification du déclenchement automatique** (l'agent charge la Skill sans
> qu'on la nomme) est une observation **runtime** à confirmer en interactif — je
> ne peux pas la prouver en headless (auth `claude -p`). Faute d'un 2ᵉ agent
> installé en autonomie, le 2ᵉ « outil » est un Claude Code **isolé** avec la
> Skill en `.agents/skills/`, conformément à l'option de repli du lab.

## Version

`metadata.version: "1.0.0"` (SemVer, 1ʳᵉ version stable) dans le frontmatter du
`SKILL.md`. Champ documentaire (suivi humain / git), non lu par l'outillage.
