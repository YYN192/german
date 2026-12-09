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

# release_publish.sh against a stub gh. STUB_RELEASE=1: the draft exists;
# STUB_DIGEST: what GitHub reports for the uploaded APK; STUB_DRAFT: what
# "isDraft" answers (unset = true, empty stays empty); STUB_DRAFT_FAIL: the
# isDraft lookup exits 1; STUB_LOG: calls.
mkdir -p bin build
cat >bin/gh <<'STUB'
#!/usr/bin/env bash
echo "gh $*" >>"$STUB_LOG"
case "$1 $2" in
  "release view")
    if [[ " $* " == *" --json assets "* ]]; then [[ -z "${STUB_FAIL:-}" ]] || exit 1; echo "${STUB_DIGEST:-}"; exit 0; fi
    if [[ " $* " == *" --json isDraft "* ]]; then [[ -z "${STUB_DRAFT_FAIL:-}" ]] || exit 1; echo "${STUB_DRAFT-true}"; exit 0; fi
    if [[ " $* " == *" --json url "* ]]; then echo "https://example.test/release"; exit 0; fi
    [[ "${STUB_RELEASE:-1}" == 1 ]] ;;
esac
STUB
chmod +x bin/gh
echo apk >build/stufe-v1.1.0-arm64.apk
(cd build && { shasum -a 256 stufe-v1.1.0-arm64.apk || sha256sum stufe-v1.1.0-arm64.apk; } >stufe-v1.1.0-arm64.apk.sha256)
good="sha256:$(cut -d' ' -f1 build/stufe-v1.1.0-arm64.apk.sha256)"
pub="$here/release_publish.sh"
publish() { # publish DIGEST [STUB_RELEASE [STUB_DRAFT [STUB_DRAFT_FAIL]]]: gh calls go to ./log, stderr to ./err
  : >log
  env PATH="$PWD/bin:$PATH" STUB_LOG="$PWD/log" STUB_DIGEST="$1" STUB_RELEASE="${2:-1}" \
    STUB_DRAFT="${3-true}" STUB_DRAFT_FAIL="${4:-}" WAIT_TRIES=2 WAIT_SECS=0 bash "$pub" v1.1.0 2>err
}
published() { grep -q "release edit v1.1.0 --draft=false" log; }
uploaded() { grep -q "release upload v1.1.0" log; }
check "publish: matching digest publishes" publish "$good"
check "publish: it uploaded before it published" bash -c "grep 'release upload\|release edit' log | head -1 | grep -q upload"
check "publish: wrong digest stays a draft" refuses publish "sha256:0000"
check "publish: wrong digest never publishes" refuses published
check "publish: no digest stays a draft" refuses publish ""
check "publish: no digest never publishes" refuses published
check "publish: no release uploads nothing" refuses publish "$good" 0
check "publish: no release never uploads" refuses uploaded
check "publish: a published release is refused" refuses publish "$good" 1 false
check "publish: a published release is never clobbered" refuses uploaded
check "publish: a published release is never edited" refuses published
check "publish: an empty draft state is refused" refuses publish "$good" 1 ""
check "publish: an empty draft state is reported as unknown" grep -q "not a draft (isDraft: unknown)" err
check "publish: an empty draft state never uploads" refuses uploaded
check "publish: an empty draft state never publishes" refuses published
check "publish: a failing draft lookup is refused" refuses publish "$good" 1 true 1
check "publish: a failing draft lookup is reported as unknown" grep -q "not a draft (isDraft: unknown)" err
check "publish: a failing draft lookup never uploads" refuses uploaded
check "publish: a failing draft lookup never publishes" refuses published
msg="$(env PATH="$PWD/bin:$PATH" STUB_LOG="$PWD/log" STUB_FAIL=1 WAIT_TRIES=2 WAIT_SECS=0 bash "$pub" v1.1.0 2>&1 || true)"
check "publish: a failing digest lookup still says it stays a draft" grep -q "stays a draft" <<<"$msg"
mv build/stufe-v1.1.0-arm64.apk build/gone.apk
check "publish: a missing APK stops" refuses publish "$good"
mv build/gone.apk build/stufe-v1.1.0-arm64.apk

echo "release scripts: $ok checks passed"
