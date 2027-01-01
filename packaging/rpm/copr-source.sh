#!/bin/bash
# COPR's "custom" source for the package "loom": what it runs (with network) to get the spec and the sources.
# CI's webhook sends "<tag> <commit with the packaging>". Without it (Rebuild on the web page): the newest v* tag, and
# the packaging on senpai. Build dependencies in COPR: git tar xz
set -euo pipefail
read -r tag commit < hook_payload 2>/dev/null || true
git clone -q https://github.com/noas-slopware/loom.git repo
if [ -z "${tag:-}" ]; then
    tag="$(git -C repo for-each-ref --sort=-creatordate --count=1 --format='%(refname:short)' 'refs/tags/v*')"
    commit=origin/senpai
fi
git -C repo checkout -q --detach "$commit"
bash repo/packaging/source/make-source.sh "$tag" .
cp repo/packaging/rpm/loom.spec .
cp repo/packaging/patches/*.patch . 2>/dev/null || true
rm -rf repo
