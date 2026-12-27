#!/bin/bash
# Retakes the store screenshots and drops their alpha channel.
set -e
cd "$(dirname "$0")/.."
flutter test tool/screens_test.dart
python3 -c 'import sys
from PIL import Image
for f in sys.argv[1:]: Image.open(f).convert("RGB").save(f)' store/screenshots/*/*.png
