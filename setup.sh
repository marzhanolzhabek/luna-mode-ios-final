#!/usr/bin/env bash
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-$SRC/../luna_mode_final}"
if ! command -v flutter >/dev/null; then echo 'Flutter is not on PATH. Run flutter doctor or install Flutter first.'; exit 1; fi
if ! command -v python3 >/dev/null; then echo 'Python 3 is needed for Android/iOS configuration.'; exit 1; fi
if [[ -e "$TARGET" ]]; then echo "Target already exists: $TARGET. Choose a new folder; nothing was overwritten."; exit 1; fi
flutter create --platforms=android,ios,web --org kz.narxoz --project-name luna_mode_final "$TARGET"
cd "$TARGET"
rm -f test/widget_test.dart
cp -R "$SRC/lib/." lib/
cp -R "$SRC/assets" .
cp -R "$SRC/tools" .
cp -R "$SRC/test/." test/
cp "$SRC/pubspec.yaml" "$SRC/README.md" "$SRC/DEFENSE.md" .
python3 tools/configure_platforms.py
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
dart format lib test
printf '\nProject created at %s\nRun: flutter analyze && flutter test\nThen: flutter devices && flutter run\n' "$PWD"
