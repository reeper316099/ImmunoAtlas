#!/usr/bin/env bash
# Builds the release app and puts it in dist/immunoatlas_<version>_amd64.deb. Run on x86-64 Linux.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(scripts/version.sh)
flutter build linux --release
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
chmod 755 "$stage"
mkdir -p "$stage/DEBIAN" "$stage/opt/immunoatlas" "$stage/usr/share/applications" \
  "$stage/usr/share/icons/hicolor/256x256/apps"
cp -r build/linux/x64/release/bundle/. "$stage/opt/immunoatlas/"
cp packaging/linux.desktop "$stage/usr/share/applications/com.reeper316099.immunoatlas.desktop"
cp assets_src/icon/app_icon_256.png "$stage/usr/share/icons/hicolor/256x256/apps/com.reeper316099.immunoatlas.png"
# libc6 2.39 matches the Ubuntu 24.04 build machine.
cat > "$stage/DEBIAN/control" <<CONTROL
Package: immunoatlas
Version: $version
Architecture: amd64
Maintainer: reeper316099 <reeper316099@users.noreply.github.com>
Depends: libc6 (>= 2.39), libgtk-3-0t64 | libgtk-3-0, libstdc++6
Section: education
Priority: optional
Description: Offline app for learning about the immune system
 Educational only, not medical advice.
CONTROL
mkdir -p dist
dpkg-deb --build --root-owner-group "$stage" "dist/immunoatlas_${version}_amd64.deb"
