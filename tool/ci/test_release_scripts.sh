#!/usr/bin/env bash
# Self-test for release_preflight.sh and release_notes.sh on a throwaway
# repository. Run by the CI job "Workflow lint":  bash tool/ci/test_release_scripts.sh
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q -b main
git config user.email t@example.com
git config user.name t
git config commit.gpgsign false
git config tag.gpgsign false

ok=0
check() { # check "name" command...   (stdin passes through to the command)
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then ok=$((ok + 1)); else echo "FAIL: $name" >&2; exit 1; fi
}
refuses() { ! "$@"; }
commit() { git commit -q --allow-empty -m "$1"; }
version() { printf 'name: x\nversion: %s\n' "$1" >pubspec.yaml; git add pubspec.yaml; }

version 1.0.0+1; commit "Today: first page"; git tag -a v1.0.0 -m v1.0.0
git checkout -q -b side; version 1.0.5+9; commit "Practice: on a side branch"; git tag v1.0.5
git checkout -q main
commit "Today: streak card"
commit "Performance of the list"
commit "Docs: how to release"
commit "Backup: restore off the UI isolate"
commit "Release: attach the APK to the draft"
commit "Release: log 1.0.0 (size, tests, commits)"
version 1.1.0+2; commit "Release: 1.1.0 (1.0.0+1 → 1.1.0+2)"; git tag -a v1.1.0 -m v1.1.0
export MAIN_REF=main

pre="$here/release_preflight.sh"
notes="$here/release_notes.sh"
check "preflight accepts v1.0.0" bash "$pre" v1.0.0
check "preflight accepts v1.1.0" bash "$pre" v1.1.0
check "preflight refuses a bad name" refuses bash "$pre" 1.1.0
check "preflight refuses a missing tag" refuses bash "$pre" v9.9.9
check "preflight refuses a tag off main" refuses bash "$pre" v1.0.5
git tag v1.2.0 # on a commit whose pubspec says 1.1.0+2
check "preflight refuses a version mismatch" refuses bash "$pre" v1.2.0
git tag -d v1.2.0 >/dev/null
version 1.0.9+3; commit "Release: 1.0.9"; git tag v1.0.9
check "preflight refuses a tag not newer than the last" refuses bash "$pre" v1.0.9
git tag -d v1.0.9 >/dev/null; git reset -q --hard v1.1.0

out="$(bash "$notes" v1.1.0)"
has() { grep -qF -- "$1" <<<"$out"; }
check "notes show the version" has '`1.1.0+2`'
check "notes list a Today change" has "streak card"
check "notes list a Backup change" has "restore off the UI isolate"
check "notes put Docs under the hood" has "Docs: how to release"
check "notes put a subject without an area under the hood" has "Performance of the list"
check "notes leave out the release.sh bump commit" refuses grep -qF "1.0.0+1 → 1.1.0+2" <<<"$out"
check "notes leave out the release.sh log commit" refuses grep -qF "size, tests, commits" <<<"$out"
check "notes keep other Release work under the hood" has "Release: attach the APK to the draft"
check "notes leave out other branches" refuses grep -qF "side branch" <<<"$out"
check "notes say how to check the APK" has "shasum -a 256 -c stufe-v1.1.0-arm64.apk.sha256"

mkdir -p docs/releases
echo "Your streak now has a rest day." >docs/releases/v1.1.0.md
git add docs/releases; commit "Docs: highlights"; git tag -f -a v1.1.0 -m v1.1.0 >/dev/null
check "notes put the highlights file first" bash -c "bash '$notes' v1.1.0 | grep -q 'rest day'"
check "preview works on a branch" bash -c "bash '$notes' main | grep -q Preview"

echo "release scripts: $ok checks passed"
