#!/usr/bin/env bash
# Refuses a release tag that cannot be a Stufe release. Run by the Release
# workflow before it creates the draft; works locally too:
#   bash tool/ci/release_preflight.sh v1.1.0
# MAIN_REF (default origin/main) is the branch the tag must be on.
set -euo pipefail
tag="${1:?usage: release_preflight.sh vX.Y.Z}"
main="${MAIN_REF:-origin/main}"
fail() { echo "release preflight: $*" >&2; exit 1; }

[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "tag must look like vX.Y.Z, got '$tag'"
commit="$(git rev-parse -q --verify "refs/tags/$tag^{commit}")" || fail "no tag $tag in this clone"

version="$(git show "$commit:pubspec.yaml" | sed -n 's/^version: *//p')"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$ ]] || fail "pubspec.yaml version '$version' is not X.Y.Z+N"
[[ "${version%%+*}" == "${tag#v}" ]] || fail "tag $tag but pubspec.yaml at that commit says $version"

git merge-base --is-ancestor "$commit" "$main" || fail "$tag is not on $main"

prev="$(git describe --tags --abbrev=0 --match 'v[0-9]*.[0-9]*.[0-9]*' "$commit^" 2>/dev/null || true)"
if [[ -n "$prev" ]]; then
  [[ "$(printf '%s\n%s\n' "$prev" "$tag" | sort -V | tail -1)" == "$tag" && "$prev" != "$tag" ]] ||
    fail "$tag is not newer than $prev"
fi

echo "release preflight: $tag ok (pubspec $version, on $main${prev:+, after $prev})"
