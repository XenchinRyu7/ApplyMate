#!/usr/bin/env bash
# Sync ApplyMate source to macOS LSM guest and build/test/run with Xcode 26.
# Usage:
#   scripts/macos-build.sh build
#   scripts/macos-build.sh test
#   scripts/macos-build.sh run [screenshot_out.png]
set -euo pipefail

ACTION="${1:-build}"
SCREENSHOT_OUT="${2:-}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
UDID="${APPLYMATE_SIM_UDID:-E8C5F5BF-3B55-4064-8F9F-A6A6DE1D0369}"
SSH_KEY="${LSM_SSH_KEY:-$HOME/.local/share/lsm/runtime/config/guest/id_ed25519}"
SSH_USER="${LSM_GUEST_USER:-saefulrdevs}"
SSH_PORT="${LSM_SSH_PORT:-2222}"
SSH_OPTS=(-i "$SSH_KEY" -p "$SSH_PORT" -o BatchMode=yes -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null)
SCP_OPTS=(-i "$SSH_KEY" -P "$SSH_PORT" -o BatchMode=yes -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null)
REMOTE_DIR='$HOME/Projects/ApplyMate'

# Sync clean source tarball (avoids rsync dependency differences)
tar -C "$REPO_DIR" \
  --exclude='.git' --exclude='build' --exclude='DerivedData' \
  -czf /tmp/applymate-src.tgz .
ssh "${SSH_OPTS[@]}" "$SSH_USER@127.0.0.1" "mkdir -p $REMOTE_DIR && find $REMOTE_DIR -mindepth 1 -maxdepth 1 ! -name build -exec rm -rf {} +"
scp -q "${SCP_OPTS[@]}" /tmp/applymate-src.tgz "$SSH_USER@127.0.0.1:/tmp/applymate-src.tgz"
ssh "${SSH_OPTS[@]}" "$SSH_USER@127.0.0.1" "tar -xzf /tmp/applymate-src.tgz -C $REMOTE_DIR && rm -f /tmp/applymate-src.tgz"
rm -f /tmp/applymate-src.tgz

case "$ACTION" in
  build)
    ssh "${SSH_OPTS[@]}" "$SSH_USER@127.0.0.1" "
      set -eo pipefail
      cd $REMOTE_DIR
      xcodebuild -project ApplyMate.xcodeproj \
        -scheme ApplyMate \
        -configuration Debug \
        -destination 'platform=iOS Simulator,id=$UDID' \
        -derivedDataPath build \
        CODE_SIGNING_ALLOWED=NO \
        build 2>&1 | tail -n 30
    "
    ;;
  test)
    ssh "${SSH_OPTS[@]}" "$SSH_USER@127.0.0.1" "
      set -eo pipefail
      cd $REMOTE_DIR
      xcrun simctl boot $UDID 2>/dev/null || true
      xcrun simctl bootstatus $UDID -b >/dev/null
      xcodebuild -project ApplyMate.xcodeproj \
        -scheme ApplyMate \
        -configuration Debug \
        -destination 'platform=iOS Simulator,id=$UDID' \
        -derivedDataPath build \
        CODE_SIGNING_ALLOWED=NO \
        test 2>&1 | tail -n 45
    "
    ;;
  run)
    ssh "${SSH_OPTS[@]}" "$SSH_USER@127.0.0.1" "
      set -eo pipefail
      cd $REMOTE_DIR
      xcrun simctl boot $UDID 2>/dev/null || true
      xcrun simctl bootstatus $UDID -b >/dev/null
      xcodebuild -project ApplyMate.xcodeproj \
        -scheme ApplyMate \
        -configuration Debug \
        -destination 'platform=iOS Simulator,id=$UDID' \
        -derivedDataPath build \
        CODE_SIGNING_ALLOWED=NO \
        build 2>&1 | tail -n 15
      xcrun simctl install $UDID build/Build/Products/Debug-iphonesimulator/ApplyMate.app
      xcrun simctl terminate $UDID dev.saefulrdevs.ApplyMate 2>/dev/null || true
      xcrun simctl launch $UDID dev.saefulrdevs.ApplyMate
      open /Applications/Xcode.app/Contents/Developer/Applications/Simulator.app --args -CurrentDeviceUDID $UDID
      sleep 2
      xcrun simctl io $UDID screenshot /tmp/applymate-sim.png
    "
    if [[ -n "$SCREENSHOT_OUT" ]]; then
      scp -q "${SCP_OPTS[@]}" "$SSH_USER@127.0.0.1:/tmp/applymate-sim.png" "$SCREENSHOT_OUT"
      echo "Saved screenshot: $SCREENSHOT_OUT"
    fi
    ;;
  *)
    echo "Usage: $0 [build|test|run [screenshot.png]]" >&2
    exit 2
    ;;
esac
