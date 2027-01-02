#!/usr/bin/env bash
# Build Loom RPM packages for Fedora.
# Usage: ./build-in-mock.sh [package ...]
#        ./build-in-mock.sh --print-version   # show the computed RPM version and exit
#   With no package arguments, builds all packages.
#   Run on Fedora (or in a fedora:latest container) with rpm-build installed.
#   Build dependencies are installed automatically via 'dnf builddep'
#   (needs dnf-plugins-core; set LOOM_BUILDEP=0 to skip).
#   raat-endpoint and dux-qml-common are vendored into every source tarball.
#
# Environment:
#   LOOM_VERSION   override the version (e.g. "1.0.0-beta.12" from a git tag)
#   OUTDIR         where to copy the built RPMs (default: ./dist-fedora)
#   LOOM_BUILDEP   1 (default) to run dnf builddep per package, 0 to skip
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
RAAT_COMMIT=$(git -C "$REPO_ROOT" show HEAD:packaging/arch/loomd/PKGBUILD | sed -n 's/^_raatcommit=//p')
DUX_PATH=third_party/dux-qml-common
DUX_COMMIT=$(git -C "$REPO_ROOT" rev-parse "HEAD:$DUX_PATH")
DUX_URL=$(git -C "$REPO_ROOT" config --blob HEAD:.gitmodules "submodule.$DUX_PATH.url")
OUTDIR="${OUTDIR:-$PWD/dist-fedora}"

# Turn a git tag / describe string into a valid RPM Version:
#   v1.0.0-beta.11           -> 1.0.0~beta11
#   v1.0.0-beta.11-3-gabc123 -> 1.0.0~beta11.r3.gabc123
# RPM Versions cannot contain '-', and '~' sorts a pre-release before the
# corresponding final release (1.0.0~beta11 < 1.0.0).
normalize_version() {
    local v="${1#v}"
    v=$(printf '%s' "$v" | sed 's/-beta\./beta/;s/-alpha\./alpha/;s/-rc\./rc/;s/-0-g[0-9a-f]*$//;s/\([^-]*-g\)/r\1/;s/-/./g')
    v=$(printf '%s' "$v" | sed -E 's/^([0-9]+(\.[0-9]+)*)((beta|alpha|rc)[0-9]+)/\1~\3/')
    printf '%s' "$v"
}

compute_version() {
    if [ -n "${LOOM_VERSION:-}" ]; then
        normalize_version "$LOOM_VERSION"
        return
    fi
    local raw
    if raw=$(git -C "$REPO_ROOT" describe --long --tags --abbrev=7 2>/dev/null); then
        normalize_version "$raw"
        return
    fi
    # No tags (e.g. a fork): base the version on the Arch PKGBUILD's pkgver
    # plus the commit count and hash so builds stay monotonic.
    local base count sha
    base=$(grep -m1 '^pkgver=' "$REPO_ROOT/packaging/arch/loomd/PKGBUILD" | cut -d= -f2)
    count=$(git -C "$REPO_ROOT" rev-list --count HEAD)
    sha=$(git -C "$REPO_ROOT" rev-parse --short=7 HEAD)
    normalize_version "${base}.r${count}.g${sha}"
}

VERSION=$(compute_version)

if [ "${1:-}" = "--print-version" ]; then
    echo "$VERSION"
    exit 0
fi

PACKAGES=("$@")
if [ ${#PACKAGES[@]} -eq 0 ]; then
    PACKAGES=(loomd arcd loom-arc loom-cli loom-tui loom-gtk loom-qt loom-dms)
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUTDIR"

echo "==> Version: $VERSION"
echo "==> Preparing source tree"

# Source directory from git archive (committed state only).
SRC="$WORK/loom-src"
mkdir -p "$SRC"
git -C "$REPO_ROOT" archive --format=tar HEAD | tar -xf - -C "$SRC"

# git archive omits submodule contents and does not include raat-endpoint.
# Vendor both at the exact commits recorded by this source tree.
if [ ! -d "$SRC/third_party/raat-endpoint" ]; then
    echo "==> Vendoring raat-endpoint@$RAAT_COMMIT"
    git init -q "$WORK/raat-git"
    git -C "$WORK/raat-git" fetch -q --depth 1 https://github.com/noas-slopware/raat-endpoint.git "$RAAT_COMMIT"
    mkdir -p "$WORK/raat-src" "$SRC/third_party/raat-endpoint"
    git -C "$WORK/raat-git" archive FETCH_HEAD | tar -xf - -C "$WORK/raat-src"
    cp -r "$WORK/raat-src"/. "$SRC/third_party/raat-endpoint/"
fi

if [ ! -f "$SRC/$DUX_PATH/LICENSE" ]; then
    echo "==> Vendoring dux-qml-common@$DUX_COMMIT"
    git init -q "$WORK/dux-git"
    git -C "$WORK/dux-git" fetch -q --depth 1 "$DUX_URL" "$DUX_COMMIT"
    mkdir -p "$WORK/dux-src" "$SRC/$DUX_PATH"
    git -C "$WORK/dux-git" archive FETCH_HEAD | tar -xf - -C "$WORK/dux-src"
    cp -r "$WORK/dux-src"/. "$SRC/$DUX_PATH/"
fi

run_builddep() {
    local spec="$1"
    [ "${LOOM_BUILDEP:-1}" = 1 ] || return 0
    command -v dnf >/dev/null || { echo "warning: dnf not found, skipping builddep for $spec" >&2; return 0; }
    echo "==> Installing build dependencies for $(basename "$spec")"
    if [ "$(id -u)" = 0 ]; then
        dnf builddep -y "$spec"
    elif command -v sudo >/dev/null; then
        sudo dnf builddep -y "$spec"
    else
        echo "warning: not root and no sudo; install build deps manually:" >&2
        echo "         dnf builddep $spec" >&2
    fi
}

for pkg in "${PACKAGES[@]}"; do
    echo "==> Building $pkg-$VERSION"
    PKG_SRC="$WORK/$pkg-$VERSION"
    cp -r "$SRC" "$PKG_SRC"

    # Source tarball with a single top-level directory named <pkg>-<version>,
    # matching the spec's Source0 and %autosetup -n.
    tar -czf "$WORK/$pkg-$VERSION.tar.gz" -C "$WORK" "$pkg-$VERSION"

    RPMTOP="$WORK/rpmbuild-$pkg"
    mkdir -p "$RPMTOP"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
    cp "$WORK/$pkg-$VERSION.tar.gz" "$RPMTOP/SOURCES/"
    sed "s/^Version:.*/Version:        $VERSION/" "$SCRIPT_DIR/$pkg.spec" > "$RPMTOP/SPECS/$pkg.spec"

    run_builddep "$RPMTOP/SPECS/$pkg.spec"

    rpmbuild -ba "$RPMTOP/SPECS/$pkg.spec" \
        --define "_topdir $RPMTOP" \
        --define "_sourcedir $RPMTOP/SOURCES" \
        --define "_builddir $RPMTOP/BUILD" \
        --define "_rpmdir $RPMTOP/RPMS" \
        --define "_srcrpmdir $RPMTOP/SRPMS" \
        --define "dist .fc$(rpm -E %fedora)"

    find "$RPMTOP/RPMS" -name "*.rpm" -exec cp {} "$OUTDIR/" \;
    find "$RPMTOP/SRPMS" -name "*.src.rpm" -exec cp {} "$OUTDIR/" \;

    rm -rf "$PKG_SRC" "$RPMTOP" "$WORK/$pkg-$VERSION.tar.gz"
done

echo "==> Done. RPMs in $OUTDIR"
ls -la "$OUTDIR/"
