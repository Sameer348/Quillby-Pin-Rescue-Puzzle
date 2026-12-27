#!/bin/bash
# Paints all store and app art, then drops the alpha channel the App Store refuses.
set -e
cd "$(dirname "$0")/.."
flutter test tool/art_test.dart
python3 -c 'import sys
from PIL import Image
for f in sys.argv[1:]: Image.open(f).convert("RGB").save(f)' store/icon_1024.png store/feature_graphic_1024x500.png ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png
