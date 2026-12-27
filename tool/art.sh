#!/bin/bash
# Paints all store and app art, then drops the alpha channel the App Store refuses.
set -e
cd "$(dirname "$0")/.."
flutter test tool/art_test.dart
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
for f in store/icon_1024.png store/feature_graphic_1024x500.png ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png; do
  sips -s format bmp "$f" --out "$tmp/a.bmp" >/dev/null && sips -s format png "$tmp/a.bmp" --out "$f" >/dev/null
done
