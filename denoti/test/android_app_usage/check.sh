#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/denoti-android-usage.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
src=../../android/app/src/main/kotlin/app/denoti/journal
kotlinc "$src"/{UsageTimeline,UsageRule}.kt TimelineTests.kt RuleTests.kt \
  -jvm-target 17 -include-runtime -d "$scratch/check.jar"
java -jar "$scratch/check.jar"
