#!/bin/bash
# Analyze and test; push only when both pass: tool/check.sh && git push
set -e
cd "$(dirname "$0")/.."
flutter analyze --no-fatal-infos
flutter test -j 4
