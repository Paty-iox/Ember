#!/bin/bash
# Builds Ember for Apple Watch hardware and installs it on a paired watch.
#
# Usage: scripts/install-on-watch.sh [device identifier]
#
# Before running: plug in the iPhone, keep the watch unlocked on your wrist, and make
# sure the watch is on a Wi-Fi network the Mac can reach. See "Running on your own watch"
# in the README for what to do when the watch will not connect.
set -uo pipefail
cd "$(dirname "$0")/.."

BUNDLE_ID="com.patrickyao.Ember"
APP="build/Build/Products/Debug-watchos/Ember.app"

DEVICE="${1:-}"
if [ -z "$DEVICE" ]; then
  DEVICE=$(xcrun devicectl list devices 2>/dev/null | grep -i "watch" \
    | grep -oE '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' | head -1)
fi
if [ -z "$DEVICE" ]; then
  echo "No paired Apple Watch found. Plug in the iPhone and open Xcode's Devices and Simulators window."
  exit 1
fi

echo "Building for watch hardware..."
if ! xcodebuild -project Ember.xcodeproj -scheme Ember -destination 'generic/platform=watchOS' \
    -derivedDataPath build -allowProvisioningUpdates build > build/install-on-watch.log 2>&1; then
  echo "Build failed. See build/install-on-watch.log"
  grep -E "error:" build/install-on-watch.log | head -5
  exit 1
fi

echo "Installing on $DEVICE. This retries while the watch wakes its Wi-Fi..."
for attempt in $(seq 1 40); do
  if xcrun devicectl device install app --device "$DEVICE" "$APP" --timeout 60 > /dev/null 2>&1; then
    xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE_ID" > /dev/null 2>&1 || true
    echo "Installed and launched on attempt $attempt."
    exit 0
  fi
  sleep 10
done

echo "Could not reach the watch. Turn off Bluetooth in the iPhone's Settings so the watch stays on Wi-Fi, then run this again."
exit 1
