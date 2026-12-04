#!/usr/bin/env bash
# Rebuilds every platform icon from assets_src/icon/app_icon.svg. macOS only (uses the built-in sips).
set -euo pipefail
cd "$(dirname "$0")/.."
svg=assets_src/icon/app_icon.svg
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for size in 16 32 48 64 128 256 512 1024; do
  sed "s/width=\"1024\" height=\"1024\"/width=\"$size\" height=\"$size\"/" "$svg" > "$tmp/$size.svg"
  sips -s format png "$tmp/$size.svg" --out "$tmp/$size.png" >/dev/null
done
for size in 16 32 64 128 256 512 1024; do
  cp "$tmp/$size.png" "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_$size.png"
done
cp "$tmp/256.png" assets_src/icon/app_icon_256.png
# A Windows .ico is a small index followed by the PNG files themselves.
python3 -I - "$tmp" windows/runner/resources/app_icon.ico <<'PY'
import struct, sys
sizes = [16, 32, 48, 64, 128, 256]
images = [open(f"{sys.argv[1]}/{s}.png", "rb").read() for s in sizes]
offset = 6 + 16 * len(sizes)
head = struct.pack("<HHH", 0, 1, len(sizes))
for s, data in zip(sizes, images):
    head += struct.pack("<BBBBHHII", s % 256, s % 256, 0, 0, 1, 32, len(data), offset)
    offset += len(data)
open(sys.argv[2], "wb").write(head + b"".join(images))
PY
echo "icons written"
