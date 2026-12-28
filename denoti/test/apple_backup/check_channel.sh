#!/bin/bash
# Exercise the real Flutter method codec with synthetic picker and archive responses.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/denoti-backup-channel.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" TMPDIR="$work/tmp/" CLANG_MODULE_CACHE_PATH="$work/cache"
mkdir -p "$HOME" "$TMPDIR" "$work/cache"
flutter="${FLUTTER_ROOT:-$here/../../../.tooling/flutter}"
framework="$flutter/bin/cache/artifacts/engine/darwin-x64/FlutterMacOS.xcframework/macos-arm64_x86_64"
xcrun swiftc -module-cache-path "$work/cache" -swift-version 5 -parse-as-library \
  -F "$framework" -Xlinker -rpath -Xlinker "$framework" \
  "$here/../../apple/DenotiBackupChannel.swift" "$here/ChannelTests.swift" -o "$work/check"
"$work/check"
