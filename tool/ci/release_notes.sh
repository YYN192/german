#!/usr/bin/env bash
# Markdown notes for tag $1: every commit since the previous v* tag,
# grouped by the "Area:" prefix of the subject (commits without one go
# under "Other"). Used by .github/workflows/release.yml; works locally too.
set -euo pipefail
tag="$1"
prev="$(git describe --tags --abbrev=0 --match 'v*' "${tag}^" 2>/dev/null || true)"
range="${prev:+$prev..}$tag"
version="$(git show "$tag:pubspec.yaml" | sed -n 's/^version: *//p')"

echo "**Version** \`$version\` · **Commits** $(git rev-list --count "$range")${prev:+ since \`$prev\`}"
echo
git log --no-merges --format='%s%x09%h' "$range" |
  awk -F'\t' '{
    subject = $1; sha = $2
    if (match(subject, /^[A-Za-z0-9][A-Za-z0-9 _\/+.()-]{0,39}: /)) {
      area = substr(subject, 1, RLENGTH - 2); text = substr(subject, RLENGTH + 1)
    } else { area = "Other"; text = subject }
    items[area] = items[area] "- " text " (" sha ")\n"
  }
  END { for (a in items) printf "### %s\n%s\n", a, items[a] }'
