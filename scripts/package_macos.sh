#!/usr/bin/env bash
# Builds the release app and puts it in dist/ImmunoAtlas-<version>-macos.dmg. Ad hoc signed, not notarized.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(scripts/version.sh)
flutter build macos --release
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
app="$stage/ImmunoAtlas.app"
# Extended attributes (Finder tags and the like) make codesign refuse, so they are not copied.
ditto --norsrc --noextattr build/macos/Build/Products/Release/immunoatlas.app "$app"
xattr -cr "$app"
# Re-sign so the debugger entitlement (get-task-allow) that Xcode adds is not shipped.
for inner in "$app"/Contents/Frameworks/*; do codesign --force --sign - "$inner"; done
codesign --force --sign - --entitlements macos/Runner/Release.entitlements "$app"
codesign --verify --deep --strict "$app"
ln -s /Applications "$stage/Applications"
mkdir -p dist
hdiutil create -quiet -ov -volname ImmunoAtlas -srcfolder "$stage" -format UDZO "dist/ImmunoAtlas-$version-macos.dmg"
echo "dist/ImmunoAtlas-$version-macos.dmg"
