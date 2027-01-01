#!/usr/bin/env bash
# Debian source packages for the Ubuntu PPA, one per Ubuntu series, all on the same orig tarball.
# Usage: make-source-package.sh <loom-<version>.tar.xz> <output dir> <series>...      e.g. resolute stonking
#   DEB_REVISION=2            a second upload of the same Loom version (default 1)
#   DEB_SIGN_KEY=<fingerprint>  sign for Launchpad; without it the packages are unsigned (local builds)
# Then: dput ppa:<owner>/<ppa> <output dir>/*_source.changes
set -euo pipefail
TARBALL="$(realpath "$1")"
OUT="$(mkdir -p "$2" && cd "$2" && pwd)"
shift 2
HERE="$(cd "$(dirname "$0")" && pwd)"
TAG="$(basename "$TARBALL" .tar.xz)"
TAG="${TAG#loom-}"
VERSION="$(sed -E 's/-(alpha|beta|rc)\./~\1/' <<<"$TAG")"     # 1.0.0-beta.11 -> 1.0.0~beta11, older than 1.0.0
REV="${DEB_REVISION:-1}"
cp "$TARBALL" "$OUT/loom_$VERSION.orig.tar.xz"

if [ -n "${DEB_SIGN_KEY:-}" ]; then sign=("-k$DEB_SIGN_KEY"); else sign=(-us -uc); fi

for series in "$@"; do
    case "$series" in
        resolute) release=26.04 ;;
        stonking) release=26.10 ;;
        *) echo "make-source-package.sh: which Ubuntu version is $series?" >&2; exit 1 ;;
    esac
    src="$OUT/$series/loom-$TAG"
    mkdir -p "$OUT/$series"
    tar -xf "$TARBALL" -C "$OUT/$series"
    ln -f "$OUT/loom_$VERSION.orig.tar.xz" "$OUT/$series/"
    cp -r "$HERE" "$src/debian"
    rm "$src/debian/make-source-package.sh"
    # the fixes this version doesn't have yet
    if compgen -G "$HERE/../patches/*.patch" > /dev/null; then
        mkdir "$src/debian/patches"
        cp "$HERE"/../patches/*.patch "$src/debian/patches/"
        (cd "$src/debian/patches" && ls -- *.patch > series)
    fi
    cat > "$src/debian/changelog" <<EOF
loom ($VERSION-$REV~ubuntu$release.1) $series; urgency=medium

  * Loom $TAG, see
    https://github.com/noas-slopware/loom/releases/tag/v$TAG

 -- $(sed -n 's/^Maintainer: //p' "$HERE/control")  $(date -R)
EOF
    (cd "$src" && dpkg-buildpackage -S -d -nc -sa "${sign[@]}")
    rm -r "$src"
done
