#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/denoti-app-usage.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
flutter="${FLUTTER_ROOT:-$PWD/../../../.tooling/flutter}"
framework="$flutter/bin/cache/artifacts/engine/darwin-x64/FlutterMacOS.xcframework/macos-arm64_x86_64"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$scratch/cache" \
  -F "$framework" -framework FlutterMacOS -Xlinker -rpath -Xlinker "$framework" \
  ../../macos/Runner/AppUsage{Store,Tracker}.swift StoreTests.swift -o "$scratch/check"
"$scratch/check"
