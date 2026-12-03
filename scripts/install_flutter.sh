#!/usr/bin/env bash
# Installs the pinned Flutter SDK in CI and refuses any archive whose SHA-256 differs.
# Checksums come from Flutter's release index: storage.googleapis.com/flutter_infra_release/releases/
set -euo pipefail
version=3.50.1
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) path="linux/flutter_linux_${version}-stable.tar.xz"; sha=4ad17fc8462fbcef2ba19ff4a78c0a16b7147fde1add8578e267ea62cdb92678 ;;
  Darwin-arm64) path="macos/flutter_macos_arm64_${version}-stable.zip"; sha=872883d49965e0cc1d8e477d2d87f2f45930d13f94b34889e53783586f04c715 ;;
  MINGW*|MSYS*) path="windows/flutter_windows_${version}-stable.zip"; sha=33c1e3d4dd08f1136ddb9c7976cfd2b0ab20296f1565b78ba176a4cbb4e140eb ;;
  *) echo "unsupported platform" >&2; exit 1 ;;
esac
dest="${RUNNER_TEMP:?run this in CI}"
archive="$dest/$(basename "$path")"
curl -fsSL -o "$archive" "https://storage.googleapis.com/flutter_infra_release/releases/stable/$path"
if command -v sha256sum >/dev/null; then echo "$sha  $archive" | sha256sum -c -; else echo "$sha  $archive" | shasum -a 256 -c -; fi
case "$archive" in *.zip) unzip -q "$archive" -d "$dest" ;; *) tar -xJf "$archive" -C "$dest" ;; esac
echo "$dest/flutter/bin" >> "$GITHUB_PATH"
"$dest/flutter/bin/flutter" --disable-analytics >/dev/null
