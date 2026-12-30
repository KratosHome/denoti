#!/bin/bash
# Exercise the iOS export path on macOS using the real Flutter codec and a synthetic picker.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/denoti-markdown.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" TMPDIR="$work/tmp/" CLANG_MODULE_CACHE_PATH="$work/cache"
mkdir -p "$HOME" "$TMPDIR" "$work/cache"
flutter="${FLUTTER_ROOT:-$here/../../../.tooling/flutter}"
framework="$flutter/bin/cache/artifacts/engine/darwin-x64/FlutterMacOS.xcframework/macos-arm64_x86_64"
# Select the iOS branches in a disposable copy. Keep the channel and all file operations intact.
sed -e 's/#if os(iOS)/#if true/' -e 's/#if os(macOS)/#if false/' \
    -e 's/^import Flutter$/import FlutterMacOS/' -e '/^import UIKit$/d' \
    "$here/../../apple/DenotiMarkdownFiles.swift" > "$work/DenotiMarkdownFiles.swift"
xcrun swiftc -module-cache-path "$work/cache" -swift-version 5 -parse-as-library \
  -F "$framework" -Xlinker -rpath -Xlinker "$framework" \
  "$work/DenotiMarkdownFiles.swift" "$here/ExportTests.swift" -o "$work/check"
"$work/check" "$TMPDIR"
