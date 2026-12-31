#!/usr/bin/env bash
# Build Loom RPM packages for Fedora.
# Usage: ./build-in-mock.sh [package ...]
#   With no arguments, builds all packages.
#   Run inside a Fedora container or on a Fedora system with rpmbuild.
#   The raat-endpoint dependency is vendored into the source tarball for loomd.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
RAAT_COMMIT="131afb7ce64c864bc219889aac403a2e477f6b06"
VERSION="${LOOM_VERSION:-1.0.0~beta9}"
OUTDIR="${OUTDIR:-$PWD/dist-fedora}"

PACKAGES=("$@")
if [ ${#PACKAGES[@]} -eq 0 ]; then
    PACKAGES=(loomd arcd loom-arc loom-cli loom-tui loom-gtk loom-qt)
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUTDIR"

echo "==> Preparing source tree (version $VERSION)"

# Create source directory from git archive
SRC="$WORK/loom-$VERSION"
git -C "$REPO_ROOT" archive --format=tar --prefix="loom-$VERSION/" HEAD | tar -xf - -C "$WORK"

# Vendor raat-endpoint into third_party/ (needed by loomd.spec)
if [ ! -d "$SRC/third_party/raat-endpoint" ]; then
    echo "==> Vendoring raat-endpoint@$RAAT_COMMIT"
    git clone --filter=blob:none --no-checkout https://github.com/noas-slopware/raat-endpoint.git "$WORK/raat-endpoint"
    git -C "$WORK/raat-endpoint" checkout "$RAAT_COMMIT" -- src
    mkdir -p "$SRC/third_party/raat-endpoint"
    cp -r "$WORK/raat-endpoint/src" "$SRC/third_party/raat-endpoint/src"
fi

# Build each package
for pkg in "${PACKAGES[@]}"; do
    echo "==> Building $pkg-$VERSION"
    PKG_SRC="$WORK/$pkg-$VERSION"
    cp -r "$SRC" "$PKG_SRC"
    
    # Create source tarball
    tar -czf "$WORK/$pkg-$VERSION.tar.gz" -C "$WORK" "$pkg-$VERSION"
    
    # Set up rpmbuild tree
    RPMTOP="$WORK/rpmbuild-$pkg"
    mkdir -p "$RPMTOP"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
    cp "$WORK/$pkg-$VERSION.tar.gz" "$RPMTOP/SOURCES/"
    
    # Update version in spec file
    sed "s/^Version:.*/Version:        $VERSION/" "$SCRIPT_DIR/$pkg.spec" > "$RPMTOP/SPECS/$pkg.spec"
    
    # loom-arc needs the entries script in the source
    if [ "$pkg" = "loom-arc" ]; then
        cp "$SCRIPT_DIR/loom-arc-entries" "$RPMTOP/SOURCES/"
    fi
    
    # Build
    rpmbuild -ba "$RPMTOP/SPECS/$pkg.spec" \
        --define "_topdir $RPMTOP" \
        --define "_sourcedir $RPMTOP/SOURCES" \
        --define "_builddir $RPMTOP/BUILD" \
        --define "_rpmdir $RPMTOP/RPMS" \
        --define "_srcrpmdir $RPMTOP/SRPMS" \
        --define "dist .fc$(rpm -E %fedora)"
    
    # Collect results
    find "$RPMTOP/RPMS" -name "*.rpm" -exec cp {} "$OUTDIR/" \;
    find "$RPMTOP/SRPMS" -name "*.src.rpm" -exec cp {} "$OUTDIR/" \;
    
    rm -rf "$PKG_SRC" "$RPMTOP"
done

echo "==> Done. RPMs in $OUTDIR"
ls -la "$OUTDIR/"
