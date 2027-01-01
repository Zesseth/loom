#!/usr/bin/env bash
# Debian source packages for Ubuntu (PPA) and Debian (OBS), one per series, all on the same orig tarball.
# Usage: make-source-package.sh <loom-<version>.tar.xz> <output dir> <series>...      e.g. resolute stonking, trixie sid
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
    gtk=1
    case "$series" in
        resolute) release="~ubuntu26.04.1" ;;
        stonking) release="~ubuntu26.10.1" ;;
        trixie) release="~deb13.1"; gtk= ;;     # Debian 13 has libadwaita 1.7, loom-gtk needs 1.9: the Flatpak runs there
        sid) release= ;;
        *) echo "make-source-package.sh: which Debian or Ubuntu version is $series?" >&2; exit 1 ;;
    esac
    src="$OUT/$series/loom-$TAG"
    mkdir -p "$OUT/$series"
    tar -xf "$TARBALL" -C "$OUT/$series"
    ln -f "$OUT/loom_$VERSION.orig.tar.xz" "$OUT/$series/"
    cp -r "$HERE" "$src/debian"
    rm "$src/debian/make-source-package.sh"
    if [ -z "$gtk" ]; then      # debian/rules leaves the frontend out when its .install file is gone
        rm "$src/debian/loom-gtk.install"
        sed -i -E '/^ lib(adwaita-1|gtk-4|json-glib|soup-3\.0)-dev/d; /^Package: loom-gtk$/,/^$/d' "$src/debian/control"
    fi
    # the fixes this version doesn't have yet
    if compgen -G "$HERE/../patches/*.patch" > /dev/null; then
        mkdir "$src/debian/patches"
        cp "$HERE"/../patches/*.patch "$src/debian/patches/"
        (cd "$src/debian/patches" && ls -- *.patch > series)
    fi
    cat > "$src/debian/changelog" <<EOF
loom ($VERSION-$REV$release) $series; urgency=medium

  * Loom $TAG, see
    https://github.com/noas-slopware/loom/releases/tag/v$TAG

 -- $(sed -n 's/^Maintainer: //p' "$HERE/control")  $(date -R)
EOF
    (cd "$src" && dpkg-buildpackage -S -d -nc -sa "${sign[@]}")
    rm -r "$src"
done
