#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/denoti-timer-activity.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$work/cache" \
  "$here/../../ios/TimerActivity/TimerState.swift" "$here/TimerStateTests.swift" -o "$work/check"
"$work/check"
