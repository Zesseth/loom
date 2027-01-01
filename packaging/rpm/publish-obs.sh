#!/usr/bin/env bash
# Commit a Loom version to the openSUSE Build Service, which then builds it. Needs osc, logged in.
# Usage: publish-obs.sh <tag> <project>      e.g. v1.0.0-beta.12 home:someone:loom
set -euo pipefail
TAG="$1"
PROJECT="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK:?}"' EXIT
cd "$WORK"
osc -A https://api.opensuse.org checkout -o loom "$PROJECT" loom
cd loom
find . -maxdepth 1 -type f ! -name '.*' -delete
"$HERE/../source/make-source.sh" "$TAG" .
cp "$HERE/loom.spec" "$HERE/_constraints" .
cp "$HERE"/../patches/*.patch . 2>/dev/null || true
osc addremove
osc commit -m "Loom ${TAG#v}"
