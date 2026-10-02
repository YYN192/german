#!/usr/bin/env bash
# Cut a release: bump pubspec version, commit, tag, push, then build the
# signed APK for the phone. The tag makes the "Release" workflow publish
# notes, so every build on the phone maps to a tag on GitHub.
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
flutter test

git commit -am "Release $new ($old → $next)"
git tag -a "v$new" -m "Stufe $new"
if [[ "${2:-}" != "--no-push" ]]; then
  git push origin main "v$new"
fi

flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info="build/symbols/v$new"
bash tool/ci/check_release_apk.sh build/app/outputs/flutter-apk/app-release.apk 99
echo
echo "Built v$new. Install with: adb install -r build/app/outputs/flutter-apk/app-release.apk"
echo "Keep build/symbols/v$new: it de-obfuscates crash traces of this build."
