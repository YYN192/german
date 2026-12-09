#!/usr/bin/env bash
# Attach the Mac-signed APK and its SHA-256 to the DRAFT release of tag $1
# and publish it only if GitHub's digest of the upload equals the file built
# here. Called by tool/release.sh. Safe to re-run without rebuilding, for
# example after the Release workflow failed and was fixed:
#   bash tool/ci/release_publish.sh v1.2.0
# Fails closed: on any problem the release stays a draft, and a release that
# is already published is never touched.
# gh finds a draft by its tag from v2.102.0 on (release view, upload and edit
# all use FetchRelease, which looks up drafts by pending tag name).
set -euo pipefail
tag="${1:?usage: release_publish.sh vX.Y.Z}"
asset="build/stufe-$tag-arm64.apk"
name="$(basename "$asset")"
[[ -f "$asset" && -f "$asset.sha256" ]] || {
  echo "Missing $asset or $asset.sha256: build them with tool/release.sh first." >&2
  exit 1
}

# The Release workflow creates the draft from the tag; wait for it.
found=""
for _ in $(seq 1 "${WAIT_TRIES:-36}"); do
  if gh release view "$tag" >/dev/null 2>&1; then found=1; break; fi
  sleep "${WAIT_SECS:-5}"
done
[[ -n "$found" ]] || {
  echo "No release for $tag. If the Release workflow failed, fix the cause and re-run it:" >&2
  echo "  gh workflow run release.yml -f tag=$tag" >&2
  echo "then run this again (no rebuild): bash tool/ci/release_publish.sh $tag" >&2
  exit 1
}

# --clobber deletes an asset before it uploads the new one, so never run it
# on a published release: a failed upload would leave learners without the APK.
state="$(gh release view "$tag" --json isDraft --jq .isDraft 2>/dev/null || true)"
[[ "$state" == true ]] || {
  echo "$tag is not a draft (isDraft: ${state:-unknown}); its files are left as they are." >&2
  exit 1
}
gh release upload "$tag" "$asset" "$asset.sha256" --clobber

# Publish only if GitHub holds exactly the file built here. The digest can
# take a moment to appear, and a failed lookup must not skip the message.
want="$(cut -d' ' -f1 "$asset.sha256")"
got=""
for _ in 1 2 3 4 5 6; do
  got="$(gh release view "$tag" --json assets --jq ".assets[] | select(.name == \"$name\") | .digest" 2>/dev/null || true)"
  [[ -n "$got" ]] && break
  sleep "${WAIT_SECS:-5}"
done
[[ "$got" == "sha256:$want" ]] || {
  echo "GitHub reports '${got:-nothing}' for $name, built here: sha256:$want. $tag stays a draft." >&2
  exit 1
}
gh release edit "$tag" --draft=false
echo "Published $(gh release view "$tag" --json url --jq .url)"
