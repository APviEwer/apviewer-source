#!/usr/bin/env bash
# $1 = dir with new debs. Replaces any older deb of the same Package, then reindexes.
set -euo pipefail
cd "$(dirname "$0")/.."
for new in "$1"/*.deb; do
  pkg="$(dpkg-deb -f "$new" Package)"; ver="$(dpkg-deb -f "$new" Version)"
  for old in debs/*.deb; do
    [ -e "$old" ] && [ "$(dpkg-deb -f "$old" Package)" = "$pkg" ] && git rm -q "$old"
  done
  install -m 644 "$new" "debs/${pkg}_${ver}_iphoneos-arm64.deb"
  echo "[PUBLISH] $pkg $ver"
done
./scripts/update.sh
