#!/usr/bin/env bash
# Prints the app version from pubspec.yaml, without the build number.
set -euo pipefail
sed -n 's/^version: *\([0-9.]*\).*/\1/p' "$(dirname "$0")/../pubspec.yaml"
