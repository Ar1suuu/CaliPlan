#!/usr/bin/env bash
# Rebuild the CaliPlan iOS app and install it on the physical iPhone.
# Usage: ./ios/update_iphone.sh [device-id] [bundle-id]
set -euo pipefail

DEVICE_ID="${1:-00008110-001E5940216A201E}"
BUNDLE_ID="${2:-com.caliplan.caliplan}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$ROOT"

echo "==> Building release"
flutter build ios --release

echo "==> Installing on $DEVICE_ID"
xcrun devicectl device install app \
  --device "$DEVICE_ID" \
  build/ios/iphoneos/Runner.app

echo "==> Launching $BUNDLE_ID"
xcrun devicectl device process launch \
  --device "$DEVICE_ID" \
  "$BUNDLE_ID"

echo "==> Checking that it stayed open"
sleep 4
if xcrun devicectl device info processes --device "$DEVICE_ID" 2>/dev/null \
  | grep -q "Runner.app/Runner"; then
  echo "==> Done. The release app is installed and running."
else
  echo "!! The app launched but is no longer running."
  echo "   See the crash with:"
  echo "   xcrun devicectl device process launch --console --device $DEVICE_ID $BUNDLE_ID"
  exit 1
fi
