#!/bin/bash
# macOS host test for the shared Apple method channel. No Flutter build or user Keychain required.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source="${1:-$here/../../apple/DenotiProtection.swift}"
work=$(mktemp -d "${TMPDIR:-/tmp}/denoti-protection.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" TMPDIR="$work/tmp/" CLANG_MODULE_CACHE_PATH="$work/cache" SWIFT_MODULECACHE_PATH="$work/cache"
mkdir -p "$HOME" "$TMPDIR" "$work/cache"
flags=(-module-cache-path "$work/cache" -swift-version 5 -parse-as-library -O)
xcrun swiftc "${flags[@]}" -module-name FlutterMacOS -emit-module -emit-object \
  -emit-module-path "$work/FlutterMacOS.swiftmodule" "$here/FlutterStub.swift" -o "$work/FlutterMacOS.o"
xcrun swiftc "${flags[@]}" -I "$work" "$source" "$here/ProtectionTests.swift" "$work/FlutterMacOS.o" -o "$work/check"
# Refuse to run if the linker chose a real Keychain or LA entry point.
xcrun nm -u "$work/check" > "$work/imports"
if grep -E 'SecItem(Add|CopyMatching|Delete|Update)|SecKeychain(Get|Set)UserInteractionAllowed|LAContext|SecRandomCopyBytes|SecTaskCopyValueForEntitlement' "$work/imports"; then
  echo 'Unsafe mock resolution. Test binary will not be run.' >&2
  exit 1
fi
"$work/check"
"$work/check" --protected
