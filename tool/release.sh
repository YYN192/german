#!/usr/bin/env bash
# Cut a release: bump pubspec version, commit, tag, push, build the signed
# APK on this Mac and publish it on GitHub. The tag makes the "Release"
# workflow create a DRAFT release with the notes; the APK (signed with
# Yavor's key, which never leaves the Mac) is uploaded from here with its
# SHA-256, and the draft is published only when GitHub's digest of the
# upload equals the APK built here. If anything fails, the draft stays a
# draft.
#
#   tool/release.sh 1.1.0          # version 1.1.0, build number +1
#   tool/release.sh 1.1.0 --no-push
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

new="${1:?usage: tool/release.sh X.Y.Z [--no-push]}"
[[ "$new" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "version must be X.Y.Z"; exit 1; }
[[ "$(git branch --show-current)" == main ]] || { echo "release from main"; exit 1; }
[[ -z "$(git status --porcelain)" ]] || { echo "working tree not clean"; exit 1; }
git rev-parse -q --verify "refs/tags/v$new" >/dev/null && { echo "tag v$new exists"; exit 1; }

old="$(sed -n 's/^version: *//p' pubspec.yaml)"
build="${old##*+}"
next="$new+$((build + 1))"
sed -i '' "s/^version: .*/version: $next/" pubspec.yaml

dart format --output=none --set-exit-if-changed lib test integration_test test_driver tool
flutter analyze --fatal-infos
summary="$(flutter test 2>&1 | tee /dev/stderr | tail -1)"
passed="$(sed -nE 's/.*\+([0-9]+).*/\1/p' <<<"$summary")"
skipped="$(sed -nE 's/.*~([0-9]+).*/\1/p' <<<"$summary")"

git commit -am "Release: $new ($old → $next)"
git tag -a "v$new" -m "Stufe $new"
if [[ "${2:-}" != "--no-push" ]]; then
  git push origin main "v$new"
fi

flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info="build/symbols/v$new" \
  --extra-gen-snapshot-options=--strip
bash tool/ci/check_release_apk.sh build/app/outputs/flutter-apk/app-release.apk 99
asset="build/stufe-v$new-arm64.apk"
cp build/app/outputs/flutter-apk/app-release.apk "$asset"
(cd build && shasum -a 256 "stufe-v$new-arm64.apk" > "stufe-v$new-arm64.apk.sha256")

if [[ "${2:-}" != "--no-push" ]]; then
  # The Release workflow creates the draft from the tag; wait for it.
  for _ in $(seq 1 36); do gh release view "v$new" >/dev/null 2>&1 && break; sleep 5; done
  gh release view "v$new" >/dev/null 2>&1 || {
    echo "No release for v$new after 3 minutes. Look at: gh run list --workflow=release.yml"
    echo "Then: gh workflow run release.yml -f tag=v$new, and run this script's upload and publish steps by hand:"
    echo "  gh release upload v$new $asset $asset.sha256 && gh release edit v$new --draft=false"
    exit 1
  }
  gh release upload "v$new" "$asset" "$asset.sha256" --clobber
  # Publish only if GitHub holds exactly the file built here.
  want="$(cut -d' ' -f1 "$asset.sha256")"
  for _ in 1 2 3 4 5 6; do
    got="$(gh release view "v$new" --json assets --jq ".assets[] | select(.name == \"$(basename "$asset")\") | .digest")"
    [[ -n "$got" ]] && break
    sleep 5
  done
  [[ "$got" == "sha256:$want" ]] || {
    echo "GitHub has $got for $(basename "$asset"), built here: sha256:$want. v$new stays a draft."
    exit 1
  }
  gh release edit "v$new" --draft=false
  echo "Published $(gh release view "v$new" --json url --jq .url)"
fi

# Per-version record for the final performance report (docs/VERSIONS.md).
python3 tool/release_log.py "$new" "$asset" "${passed:-0}" "${skipped:-0}"
git add docs/VERSIONS.md
git commit -m "Release: log $new (size, tests, commits)"
if [[ "${2:-}" != "--no-push" ]]; then
  git push origin main
fi

echo
echo "Built v$new. Install with: adb install -r $asset"
echo "Keep build/symbols/v$new: it de-obfuscates crash traces of this build"
echo "(README → Release builds → Crash traces)."
