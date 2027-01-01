#!/usr/bin/env bash
# Commit a Loom version to the openSUSE Build Service, which then builds it for openSUSE (loom.spec) and Debian
# (loom-<OBS repository>.dsc). Needs osc, logged in, and dpkg-dev with debhelper.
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
"$HERE/../debian/make-source-package.sh" loom-*.tar.xz "$WORK/deb" trixie sid
cp "$WORK"/deb/*/*.debian.tar.xz "$WORK"/deb/*.orig.tar.xz .
cp "$WORK"/deb/trixie/*.dsc loom-Debian_13.dsc
cp "$WORK"/deb/sid/*.dsc loom-Debian_Unstable.dsc
osc -A https://api.opensuse.org meta prjconf "$PROJECT" -F "$HERE/obs-prjconf"
osc addremove
osc commit -m "Loom ${TAG#v}"
