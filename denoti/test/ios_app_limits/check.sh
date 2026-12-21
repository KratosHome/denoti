#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/denoti-ios-limits.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$scratch/cache" \
  -D DENOTI_FAMILY_CONTROLS ../../ios/AppLimitMonitor/LimitAlert.swift LimitAlertTests.swift -o "$scratch/check"
"$scratch/check"
