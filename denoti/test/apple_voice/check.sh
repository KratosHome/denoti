#!/bin/bash
# Run the shared, unmodified Swift bridge on macOS using synthetic microphone input.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source="${1:-$here/../../apple/DenotiVoice.swift}"
work=$(mktemp -d "${TMPDIR:-/tmp}/denoti-voice-check.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" TMPDIR="$work/tmp/" CLANG_MODULE_CACHE_PATH="$work/cache"
mkdir -p "$HOME" "$TMPDIR" "$work/cache"
flags=(-module-cache-path "$work/cache" -swift-version 5 -parse-as-library)
xcrun swiftc "${flags[@]}" -module-name FlutterMacOS -emit-module -emit-object \
  -emit-module-path "$work/FlutterMacOS.swiftmodule" "$here/FlutterStub.swift" -o "$work/FlutterMacOS.o"
xcrun swiftc "${flags[@]}" -I "$work" "$source" "$here/VoiceTests.swift" "$work/FlutterMacOS.o" -o "$work/check"
xcrun nm -u "$work/check" > "$work/imports"
if grep -E 'AVAudioRecorder|AVCaptureDevice|AVAudioPlayer' "$work/imports"; then
  echo "Real capture or playback detected. Refusing to run." >&2
  exit 1
fi
"$work/check"
