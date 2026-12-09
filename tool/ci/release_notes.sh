#!/usr/bin/env bash
# Markdown notes for release tag $1, written for people who use the app:
# the commits since the previous vX.Y.Z tag, grouped by the "Area:" prefix
# of the subject. Areas a learner can see come first; every other area
# (Docs, CI, Deps, Build, ...) and subjects without an area go into a
# collapsed "Under the hood" list. The two commits tool/release.sh makes
# ("Release: X.Y.Z (...)", "Release: log X.Y.Z ...") are left out. A file
# docs/releases/vX.Y.Z.md (a few sentences for learners) goes on top.
# Used by .github/workflows/release.yml; also works on a branch, for a
# preview of the next release:  bash tool/ci/release_notes.sh origin/main
set -euo pipefail
ref="${1:?usage: release_notes.sh TAG|REF}"
repo="${GITHUB_REPOSITORY:-$(git config --get remote.origin.url 2>/dev/null |
  sed -E 's#^(git@github\.com:|https://github\.com/)##; s#\.git$##' || true)}"

if git rev-parse -q --verify "refs/tags/$ref" >/dev/null; then
  base="$ref^"; is_tag=1
else
  base="$ref"; is_tag=0
fi
prev="$(git describe --tags --abbrev=0 --match 'v[0-9]*.[0-9]*.[0-9]*' "$base" 2>/dev/null || true)"
range="${prev:+$prev..}$ref"

if ((is_tag)); then
  version="$(git show "$ref:pubspec.yaml" | sed -n 's/^version: *//p')"
  echo "**Version** \`$version\` · $(git log -1 --format=%cs "$ref")"
else
  echo "**Preview** · commits on \`$ref\`${prev:+ since \`$prev\`}"
fi
echo
# A hand-written summary for this release, if the tag commit has one.
if ((is_tag)) && git cat-file -e "$ref:docs/releases/$ref.md" 2>/dev/null; then
  git show "$ref:docs/releases/$ref.md"
  echo
fi

git log --no-merges --format='%s%x09%h' "$range" |
  awk -F'\t' '
    BEGIN {
      n = split("Today Practice Learn Library Progress SRS Speech Audio Content Settings Backup Sync Studio Perf", order, " ")
      for (i = 1; i <= n; i++) user[tolower(order[i])] = 1
    }
    {
      subject = $1; sha = $2; area = ""; text = subject
      if (match(subject, /^[A-Za-z0-9][A-Za-z0-9 _\/+.()-]{0,39}: /)) {
        area = substr(subject, 1, RLENGTH - 2); text = substr(subject, RLENGTH + 1)
      }
      key = tolower(area)
      # Only the two commits tool/release.sh makes; other Release: work is listed.
      if (key == "release" && text ~ /^(log )?[0-9]+\.[0-9]+\.[0-9]+( \(|$)/) next
      if (key in user) { shown[key] = shown[key] "- " text " (" sha ")\n"; nuser++ }
      else { hood = hood "- " (area == "" ? "" : area ": ") text " (" sha ")\n"; nhood++ }
    }
    END {
      print "### What'"'"'s new\n"
      if (nuser == 0) print "No changes you can see in the app.\n"
      for (i = 1; i <= n; i++) {
        k = tolower(order[i])
        if (k in shown) printf "#### %s\n%s\n", (k == "perf" ? "Performance" : order[i]), shown[k]
      }
      if (nhood > 0) printf "<details><summary>Under the hood (%d)</summary>\n\n%s\n</details>\n\n", nhood, hood
    }'

if ((is_tag)); then
  echo "### Install"
  echo
  echo "Download \`stufe-$ref-arm64.apk\` (Android, arm64) and \`stufe-$ref-arm64.apk.sha256\` into one folder, then check the file:"
  echo
  echo "    shasum -a 256 -c stufe-$ref-arm64.apk.sha256"
  echo
fi
if [[ -n "$repo" && -n "$prev" ]]; then
  echo "**Full changelog:** https://github.com/$repo/compare/$prev...$ref"
fi
