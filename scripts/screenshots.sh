#!/bin/bash
# Captures README screenshots from the iOS Simulator.
# Usage: scripts/screenshots.sh <simulator-udid>
set -e
DEVICE="$1"
OUT="docs/screenshots"
mkdir -p "$OUT"
xcrun simctl status_bar "$DEVICE" override --time "9:41" \
  --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
flutter test integration_test/screenshots_test.dart -d "$DEVICE" 2>&1 |
  while IFS= read -r line; do
    echo "$line"
    if [[ "$line" == *"SHOT:"* ]]; then
      name="${line##*SHOT:}"
      sleep 1
      xcrun simctl io "$DEVICE" screenshot "$OUT/$name.png" >/dev/null 2>&1
      echo "  saved $OUT/$name.png"
    fi
  done
