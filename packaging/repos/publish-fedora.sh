#!/usr/bin/env bash
# Build Loom's DNF repository from CI's RPM artifacts (run on Fedora, with the repo key in GnuPG).
# Usage: LOOM_REPO_GPG_KEY_ID=<fingerprint> publish-fedora.sh <artifacts dir> <site dir>
#   <artifacts dir>/loom-fedora-<arch>/*.rpm  ->  <site dir>/fedora/<arch>/ (packages, repodata, repo file)
# Users: dnf config-manager --add-repo https://noas-slopware.github.io/loom/fedora/loom.repo
#   then `sudo dnf install loomd loom-gtk` (or loom-dms, loom-qt, loom-cli, loom-tui, arcd, loom-arc)
#
# Environment:
#   LOOM_REPO_GPG_KEY_ID   fingerprint of the repo key (required, must be in the GnuPG keyring)
#   LOOM_REPO_BASEURL      public base URL of the Pages site
#                          (default: https://noas-slopware.github.io/loom; forks override this)
# The key must not have a passphrase: signing runs unattended with gpg --batch.
set -euo pipefail
IN="$1"
OUT="$2"
KEY="${LOOM_REPO_GPG_KEY_ID:?LOOM_REPO_GPG_KEY_ID is not set}"
BASE="${LOOM_REPO_BASEURL:-https://noas-slopware.github.io/loom}"

found=0
for dir in "$IN"/loom-fedora-*/; do
    arch="$(basename "$dir")"
    arch="${arch#loom-fedora-}"
    d="$OUT/fedora/$arch"
    mkdir -p "$d/Packages"
    find "$dir" -maxdepth 1 -type f -name '*.rpm' ! -name '*.src.rpm' \
        -exec cp {} "$d/Packages/" \;

    # Sign each package (embedded RPM signature, verified with gpgcheck=1).
    for p in "$d/Packages"/*.rpm; do
        [[ "$p" == *.src.rpm ]] && continue
        rpmsign --define "_gpg_name $KEY" \
                --define "_gpg_sign_cmd_extra_args --batch --yes --pinentry-mode loopback" \
                --addsign "$p"
    done

    # Repo metadata (createrepo_c scans Packages/ recursively) and its detached signature
    # (verified with repo_gpgcheck=1).
    createrepo_c --simple-md-filenames --no-database "$d"
    gpg --batch --yes --detach-sign --armor --local-user "$KEY" \
        --output "$d/repodata/repomd.xml.asc" "$d/repodata/repomd.xml"

    found=1
done
[ "$found" = 1 ] || { echo "no loom-fedora-* artifacts in $IN" >&2; exit 1; }

# Export the repo GPG key.
gpg --batch --export --armor "$KEY" > "$OUT/loom-repo.asc"

# The .repo file users install with dnf config-manager --add-repo.
cat > "$OUT/fedora/loom.repo" <<EOF
[loom]
name=Loom Roon remote
baseurl=${BASE}/fedora/\$basearch
enabled=1
gpgcheck=1
gpgkey=${BASE}/loom-repo.asc
repo_gpgcheck=1
EOF

echo "DNF repository built in $OUT/fedora/ (base URL: $BASE)"
