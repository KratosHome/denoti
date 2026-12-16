#!/bin/zsh
set -euo pipefail

cd "${0:A:h:h}"
tooling="$PWD/../.tooling"
if [[ -x "$tooling/flutter/bin/flutter" ]]; then
  export PATH="$tooling/flutter/bin:$PATH"
fi
if [[ -d "$tooling/pub-cache" ]]; then
  export PUB_CACHE="$tooling/pub-cache"
fi
if ! command -v flutter >/dev/null; then
  print -u2 'Не знайдено Flutter. Додайте flutter/bin до PATH.'
  exit 1
fi

devices=$(xcrun simctl list devices available -j | /usr/bin/python3 -c '
import json, re, sys

targets = ("iPhone 17", "iPhone Duo")
selected = {}
for runtime, devices in json.load(sys.stdin)["devices"].items():
    # iOS-27-2 та iOS-27-2-iPhone19-4 мають однакову версію iOS.
    match = re.search(r"\.iOS-(\d+(?:-\d+)*)", runtime)
    if not match:
        continue
    version = tuple(map(int, match[1].split("-")))
    for device in devices:
        name = device["name"]
        if name not in targets or not device.get("isAvailable", True):
            continue
        rank = (version, device["state"] == "Booted")
        if name not in selected or rank > selected[name][0]:
            selected[name] = (rank, device["udid"])

for name in targets:
    if name not in selected:
        sys.exit(f"У Xcode немає доступного симулятора {name}. Додайте його в Device Hub.")
    print(selected[name][1])
')

for udid in "${(@f)devices}"; do
  xcrun simctl bootstatus "$udid" -b
done

developer="${DEVELOPER_DIR:-$(xcode-select --print-path)}"
if [[ "$developer" == *.app ]]; then
  developer="$developer/Contents/Developer"
fi
hub="${developer:h}/Applications/DeviceHub.app"
if [[ -d "$hub" ]]; then
  open "$hub"
else
  open "$developer/Applications/Simulator.app"
fi

flutter pub get --offline || flutter pub get
flutter build macos --debug --no-pub
open "$PWD/build/macos/Build/Products/Debug/Denoti.app"

flutter build ios --simulator --debug --no-pub
for udid in "${(@f)devices}"; do
  xcrun simctl install "$udid" "$PWD/build/ios/iphonesimulator/Runner.app"
  xcrun simctl launch --terminate-running-process "$udid" app.denoti.journal
done
