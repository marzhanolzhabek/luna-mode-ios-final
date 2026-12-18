#!/usr/bin/env bash
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
if [[ $# -ne 1 ]]; then
  echo "Usage: bash update_existing.sh /path/to/existing_flutter_project"
  exit 1
fi
TARGET="$(cd "$1" && pwd)"
EXPECTED="luna_mode_final"
if [[ "$TARGET" == "$SRC" || ! -f "$TARGET/pubspec.yaml" ]] || ! grep -Eq "^name: $EXPECTED[[:space:]]*$" "$TARGET/pubspec.yaml"; then
  echo "Not the expected existing Flutter project: $TARGET"
  exit 1
fi
BACKUP="$TARGET.backup-$(date +%Y%m%d-%H%M%S)"
if [[ -e "$BACKUP" ]]; then echo "Backup exists; retry in one second."; exit 1; fi
mkdir "$BACKUP"
for item in lib test assets tools pubspec.yaml pubspec.lock README.md DEFENSE.md; do
  if [[ -e "$TARGET/$item" ]]; then cp -R "$TARGET/$item" "$BACKUP/"; fi
done
echo "Your original source files are backed up at: $BACKUP"
mkdir -p "$TARGET/lib" "$TARGET/test"
cp -R "$SRC/lib/." "$TARGET/lib/"
cp -R "$SRC/test/." "$TARGET/test/"
cp -R "$SRC/assets" "$SRC/tools" "$TARGET/"
cp "$SRC/pubspec.yaml" "$SRC/README.md" "$SRC/DEFENSE.md" "$TARGET/"
cd "$TARGET"
if command -v flutter >/dev/null; then
  flutter pub get
  dart format lib test
  printf '\nUpdated. Next: flutter analyze && flutter test\n'
else
  printf '\nSource updated. Install Flutter or add it to PATH, then run flutter pub get.\n'
fi
echo "Your native Android/iOS folders and Git history were not replaced."
