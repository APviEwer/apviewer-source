#!/usr/bin/env bash
# Regenerate APT index for Sileo. Run from repo root after adding/removing debs in debs/.
set -euo pipefail
cd "$(dirname "$0")/.."
dpkg-scanpackages -m debs /dev/null > Packages 2>/dev/null
gzip -9nkf Packages; bzip2 -9kf Packages; xz -9kf Packages
{
cat <<H
Origin: APviEwer Private
Label: APviEwer Private
Suite: stable
Version: 1.0
Codename: stable
Architectures: iphoneos-arm64
Components: main
Description: Personal use only
H
echo "MD5Sum:"; for f in Packages Packages.gz Packages.bz2 Packages.xz; do echo " $(md5sum $f|cut -d' ' -f1) $(stat -c%s $f) $f"; done
echo "SHA256:"; for f in Packages Packages.gz Packages.bz2 Packages.xz; do echo " $(sha256sum $f|cut -d' ' -f1) $(stat -c%s $f) $f"; done
} > Release
echo "Index updated: $(grep -c '^Package:' Packages) package entries"
