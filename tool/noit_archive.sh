#!/usr/bin/env bash
# Assembles the НОИТ submission archive (Регламент 2026–2027, Приложение 1)
# in build/noit/<рег. №>/ and build/noit/<рег. №>.zip, without moving
# anything in the repository.
#
#   bash tool/noit_archive.sh <рег. №> [git ref, default HEAD]
#
# The ref must be a branch, a tag or HEAD (git bundle needs a ref name).
#
# Source and text documents come from the commit (git archive), so the
# archive matches that commit exactly and gitignored files (signing
# configuration, local settings) can never be included. Generated binaries
# that are usually not committed come from the working tree:
#   docs/noit/<рег. №>.pdf, docs/user-guide.pdf, presentation/, demo/,
#   and the signed APK that tool/release.sh leaves in build/ (Регламент
#   I.2.1 asks for „изпълними кодове“). Build it from the same commit.
#
# Layout (Flutter needs lib/ and test/, so they are mapped, not renamed):
#   README.md LICENSE CHANGELOG.md SECURITY.md SUPPORT.md
#   src/                 ← lib/
#   tests/test/          ← test/
#   tests/integration_test/, tests/test_driver/
#   assets/              ← assets/
#   docs/*.md            ← the Приложение 1 documents
#   docs/noit/           ← <рег. №>.pdf, ai-declaration.md, ai/, ai-commits.txt
#   presentation/, demo/
#   bin/                 ← build/stufe-v*-arm64.apk and its .sha256 (newest)
#   source/stufe-<commit>.zip   the complete repository at the commit (buildable)
#   source/stufe.bundle         its full git history (git clone stufe.bundle)
#
# Exits 1 if anything the regulation requires is missing; the archive is
# still written so it can be reviewed.
set -euo pipefail

REG="${1:-}"
REF="${2:-HEAD}"
if [[ ! "$REG" =~ ^[A-Za-z0-9_-]+$ ]]; then
  echo "usage: bash tool/noit_archive.sh <registration number> [git ref]" >&2
  echo "The registration number may contain only letters, digits, - and _." >&2
  exit 2
fi

ROOT="$(git -C "$(dirname "$0")/.." rev-parse --show-toplevel)"
cd "$ROOT"
SHA="$(git rev-parse --short "$REF^{commit}")"
OUT="$ROOT/build/noit/$REG"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [[ "$REF" == HEAD && -n "$(git status --porcelain)" ]]; then
  echo "note: the working tree has uncommitted changes; they are NOT in the archive (it is built from $SHA)."
fi

rm -rf "$OUT" "$OUT.zip"
mkdir -p "$OUT" "$OUT/source"
git archive --format=tar "$REF" | tar -x -C "$TMP"

missing=()
copy() { # copy <path in commit> <destination>; records what is missing
  if [[ -e "$TMP/$1" ]]; then
    mkdir -p "$(dirname "$OUT/$2")"
    cp -R "$TMP/$1" "$OUT/$2"
  else
    missing+=("$1 (not in $SHA)")
  fi
}
copy_wt() { # copy from the working tree (generated binaries)
  if [[ -e "$ROOT/$1" ]]; then
    mkdir -p "$(dirname "$OUT/$2")"
    cp -R "$ROOT/$1" "$OUT/$2"
  else
    missing+=("$1 (not in the working tree)")
  fi
}

for f in README.md LICENSE CHANGELOG.md SECURITY.md SUPPORT.md; do copy "$f" "$f"; done
copy lib src
copy test tests/test
copy integration_test tests/integration_test
copy test_driver tests/test_driver
copy assets assets
for f in installation architecture testing security online-addresses third-party-resources user-guide VERSIONS; do
  copy "docs/$f.md" "docs/$f.md"
done
copy docs/noit/ai-declaration.md docs/noit/ai-declaration.md
copy docs/noit/jury-guide.md docs/noit/jury-guide.md
copy docs/noit/ai docs/noit/ai
copy_wt "docs/noit/$REG.pdf" "docs/noit/$REG.pdf"
copy_wt docs/user-guide.pdf docs/user-guide.pdf
copy_wt presentation/presentation.pptx presentation/presentation.pptx
copy_wt presentation/presentation.pdf presentation/presentation.pdf
copy_wt demo/demo-video.mp4 demo/demo-video.mp4
# shortcut: takes the newest release APK in build/; it must match $SHA (checked by hand).
apk="$(ls -t build/stufe-v*-arm64.apk 2>/dev/null | head -n 1 || true)"
if [[ -n "$apk" ]]; then
  copy_wt "$apk" "bin/$(basename "$apk")"
  copy_wt "$apk.sha256" "bin/$(basename "$apk").sha256"
else
  missing+=("build/stufe-v*-arm64.apk (run tool/release.sh, or put the release APK there)")
fi

mkdir -p "$OUT/docs/noit"
# Every commit with an AI co-author trailer, with the files it touched
# (Приложение 5, Раздел В: the full scope of repeated help).
git log "$REF" -i -E --grep='^Co-Authored-By: .*(Claude|anthropic\.com)' \
  --date=short --name-status \
  --format='%n=== %h %ad %an | %s%n%(trailers:key=Co-Authored-By,key=Claude-Session)' \
  > "$OUT/docs/noit/ai-commits.txt"

git archive --format=zip --prefix=stufe/ -o "$OUT/source/stufe-$SHA.zip" "$REF"
git bundle create -q "$OUT/source/stufe.bundle" "$REF" 2>/dev/null ||
  git bundle create "$OUT/source/stufe.bundle" "$REF"

# Self-check: the folders the regulation lists and the full source.
for p in src/main.dart tests/test/helpers assets/content/course.json \
  "source/stufe-$SHA.zip" source/stufe.bundle; do
  [[ -e "$OUT/$p" ]] || missing+=("$p (not assembled)")
done
git bundle verify -q "$OUT/source/stufe.bundle" >/dev/null 2>&1 ||
  missing+=("source/stufe.bundle (does not verify)")
n_ai=$(grep -c '^=== ' "$OUT/docs/noit/ai-commits.txt" || true)

(cd "$ROOT/build/noit" && zip -qr "$REG.zip" "$REG")

echo "Archive: build/noit/$REG/ and build/noit/$REG.zip (commit $SHA)"
echo "AI-co-authored commits listed: $n_ai (docs/noit/ai-commits.txt)"
if ((${#missing[@]})); then
  echo "INCOMPLETE. Missing:"
  printf '  - %s\n' "${missing[@]}"
  exit 1
fi
echo "Complete."
