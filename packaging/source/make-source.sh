#!/usr/bin/env bash
# The source tarball the distro packages (Fedora COPR, openSUSE OBS, Ubuntu PPA) are built from. Their builders have no
# network, so it holds everything: Loom, its dux-qml-common submodule and raat-endpoint (the commit loomd's PKGBUILD names).
# Usage: make-source.sh <tag> <output dir>     -> <output dir>/loom-<version>.tar.xz
# The same tag always gives the same bytes (Launchpad wants one orig tarball for every Ubuntu series).
set -euo pipefail
TAG="$1"
OUT="$(mkdir -p "$2" && cd "$2" && pwd)"
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
NAME="loom-${TAG#v}"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK:?}"' EXIT

# fetch <url> <commit> <directory>: one commit of another repository
fetch() {
    git init -q "$WORK/git"
    git -C "$WORK/git" fetch -q --depth 1 "$1" "$2"
    mkdir -p "$3"
    git -C "$WORK/git" archive FETCH_HEAD | tar -x -C "$3"
    rm -rf "${WORK:?}/git"
}

mkdir "$WORK/$NAME"
git archive "$TAG" | tar -x -C "$WORK/$NAME"
DUX=third_party/dux-qml-common
fetch "$(git config --blob "$TAG:.gitmodules" "submodule.$DUX.url")" "$(git rev-parse "$TAG:$DUX")" "$WORK/$NAME/$DUX"
RAAT="$(git show "$TAG:packaging/arch/loomd/PKGBUILD" | sed -n 's/^_raatcommit=//p')"
fetch https://github.com/noas-slopware/raat-endpoint.git "$RAAT" "$WORK/$NAME/raat-endpoint"

tar -C "$WORK" --sort=name --mtime="@$(git log -1 --format=%ct "$TAG")" --owner=0 --group=0 --numeric-owner --mode=u=rwX,go=rX \
    --pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime -cf - "$NAME" | xz -T1 -6 > "$OUT/$NAME.tar.xz"
echo "$OUT/$NAME.tar.xz"
