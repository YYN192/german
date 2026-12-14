#!/usr/bin/env bash
# One-time setup per clone: use the hooks in tool/githooks and fetch a
# pinned gitleaks into tools/ in the common git dir (.git/tools in the main
# checkout: never committed, survives `flutter clean`, nothing installed globally).
#   bash tool/githooks/install.sh
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
GITLEAKS_VERSION=8.30.1
# --git-common-dir: in a worktree, .git is a file; pre-commit looks here too.
tools="$(git rev-parse --path-format=absolute --git-common-dir)/tools"

git config core.hooksPath tool/githooks
chmod +x tool/githooks/pre-commit tool/githooks/pre-push tool/githooks/commit-msg

os="$(uname -s | tr '[:upper:]' '[:lower:]')"
arch="$(uname -m)"; [[ "$arch" == x86_64 ]] && arch=x64; [[ "$arch" == aarch64 ]] && arch=arm64
mkdir -p "$tools"
if ! "$tools/gitleaks" version 2>/dev/null | grep -q "$GITLEAKS_VERSION"; then
  curl -sSL "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_${os}_${arch}.tar.gz" \
    | tar xz -C "$tools" gitleaks
fi
echo "hooks: tool/githooks · gitleaks $("$tools/gitleaks" version)"
