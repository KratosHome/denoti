#!/bin/bash
# macOS host test with a disposable database. Does not access the app container.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/denoti-backup.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" TMPDIR="$work/tmp/" CLANG_MODULE_CACHE_PATH="$work/cache"
mkdir -p "$HOME" "$TMPDIR" "$work/cache"
# The unsigned CLI fixture owns the temporary directory. Use a local bookmark
# and direct access, without app entitlements or the file coordination service.
xcrun swiftc -D DENOTI_TEST_LOCAL_BOOKMARKS -module-cache-path "$work/cache" -swift-version 5 -parse-as-library \
  "$here/../../apple/DenotiBackup.swift" "$here/BackupTests.swift" -o "$work/check"
"$work/check"
