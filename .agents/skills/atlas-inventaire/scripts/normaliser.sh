#!/usr/bin/env bash
# normaliser.sh — produit une FICHE D'INVENTAIRE déterministe pour un document,
# prête à être ajoutée à corpus.manifest.json (sources[]).
# Sortie : une seule ligne JSON compacte. Le code source NE doit PAS être lu par
# l'agent — seule cette sortie entre en contexte (palier 3 du chargement progressif).
# Déterministe : même fichier -> même sortie, toujours. Gère ses erreurs (exit 2).
set -euo pipefail

f="${1:-}"
if [ -z "$f" ]; then
  echo "ERREUR: usage: normaliser.sh <chemin-du-document>" >&2
  exit 2
fi
if [ ! -f "$f" ]; then
  echo "ERREUR: fichier introuvable: $f" >&2
  exit 2
fi

# Type déduit de l'extension (aligné sur types_sources_reconnus du manifeste).
ext="${f##*.}"
case "$ext" in
  md|markdown|txt|rst)          type="documentation" ;;
  py|js|ts|go|rs|java|rb|sh)    type="code" ;;
  json|csv|tsv|yaml|yml)        type="data" ;;
  *)                            type="autre" ;;
esac

# Titre : premier "# " pour un markdown, sinon nom de base sans extension.
titre=""
if [ "$type" = "documentation" ]; then
  titre="$(grep -m1 '^# ' "$f" | sed 's/^# *//' || true)"
fi
if [ -z "$titre" ]; then
  base="$(basename "$f")"
  titre="${base%.*}"
fi

# Slug kebab-case déterministe.
slug="$(printf '%s' "$titre" | tr '[:upper:]' '[:lower:]' \
  | sed 's/[^a-z0-9]\{1,\}/-/g; s/^-//; s/-$//')"

lignes="$(wc -l < "$f" | tr -d ' ')"
mots="$(wc -w < "$f" | tr -d ' ')"
octets="$(wc -c < "$f" | tr -d ' ')"
sha12="$(sha256sum "$f" | cut -c1-12)"

# Échappement JSON minimal du titre (backslash puis guillemet).
esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

printf '{"chemin":"%s","type":"%s","titre":"%s","slug":"%s","lignes":%s,"mots":%s,"octets":%s,"sha12":"%s"}\n' \
  "$(esc "$f")" "$type" "$(esc "$titre")" "$slug" "$lignes" "$mots" "$octets" "$sha12"
