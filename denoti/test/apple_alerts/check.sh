#!/bin/bash
# Exercise the actual Swift parser without registering a channel or scheduling any notifications.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/denoti-alerts.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" TMPDIR="$work/tmp/" CLANG_MODULE_CACHE_PATH="$work/cache"
mkdir -p "$HOME" "$TMPDIR" "$work/cache"
flutter="${FLUTTER_ROOT:-$here/../../../.tooling/flutter}"
framework="$flutter/bin/cache/artifacts/engine/darwin-x64/FlutterMacOS.xcframework/macos-arm64_x86_64"
apple="$here/../../apple"
# Keep Alert file-private in the application.
cat "$apple/DenotiNotifications.swift" "$here/TimerAlertTests.swift" > "$work/Alerts.swift"
xcrun swiftc -module-cache-path "$work/cache" -swift-version 5 -parse-as-library \
  -F "$framework" -Xlinker -rpath -Xlinker "$framework" \
  "$work/Alerts.swift" "$apple/DenotiAlarmReminders.swift" -o "$work/check"
TZ=Europe/Kyiv "$work/check"
TZ=America/Los_Angeles "$work/check"
