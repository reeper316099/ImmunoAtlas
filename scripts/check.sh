#!/usr/bin/env bash
# Every check that must pass before a phase is done. Run from anywhere.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter pub get --enforce-lockfile
dart format --set-exit-if-changed --output=none lib test tool integration_test
flutter analyze
dart run tool/validate_content.dart
dart run tool/validate_diagrams.dart
dart run tool/build_content.dart
git diff --exit-code -- assets/data/content.json
dart run tool/check_offline.dart
flutter test
