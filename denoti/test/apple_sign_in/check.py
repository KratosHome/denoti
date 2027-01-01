"""Check the five entitlement variants and, optionally, two signed device builds."""

import argparse
import plistlib
import subprocess
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SIGN_IN = "com.apple.developer.applesignin"
TEAM = "com.apple.developer.team-identifier"
BUNDLE = "app.denoti.journal"


def check_variants():
    for platform in ("ios", "macos"):
        runner = ROOT / platform / "Runner"
        originals = {p.name for p in runner.glob("*.entitlements")}
        variants = {p.name for p in (runner / "SignIn").glob("*.entitlements")}
        if not originals or originals != variants:
            raise SystemExit(f"{platform}: missing or unexpected SignIn entitlement files")
        for name in originals:
            base = plistlib.loads((runner / name).read_bytes())
            signed = plistlib.loads((runner / "SignIn" / name).read_bytes())
            if SIGN_IN in base or signed != {**base, SIGN_IN: ["Default"]}:
                raise SystemExit(f"{platform}/{name}: expected only Sign in with Apple to change")


def check_build(app, platform, variant):
    mac = platform == "macos"
    contents = app / "Contents" if mac else app
    profile = contents / ("embedded.provisionprofile" if mac else "embedded.mobileprovision")
    if not profile.is_file():
        raise SystemExit(f"{platform}: missing embedded provisioning profile")
    subprocess.run(["codesign", "--verify", "--strict", str(app)], check=True)
    signed = plistlib.loads(subprocess.check_output(
        ["codesign", "-d", "--entitlements", "-", "--xml", str(app)]
    ))
    allowed = plistlib.loads(subprocess.check_output(
        ["security", "cms", "-D", "-i", str(profile)]
    ))["Entitlements"]
    app_id = "com.apple.application-identifier" if mac else "application-identifier"
    identifier = signed.get(app_id, "")
    if (not signed.get(TEAM) or signed[TEAM] != allowed.get(TEAM)
            or identifier.partition(".")[2] != BUNDLE or identifier != allowed.get(app_id)
            or "Default" not in allowed.get(SIGN_IN, [])):
        raise SystemExit(f"{platform}: provisioning profile does not authorize Denoti with Apple sign-in")
    expected = ROOT / platform / "Runner" / "SignIn" / f"{variant}.entitlements"
    for key, value in plistlib.loads(expected.read_bytes()).items():
        if signed.get(key) != value:
            raise SystemExit(f"{platform}: missing or changed entitlement {key}")
    return signed[TEAM]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ios", type=Path)
    parser.add_argument("--macos", type=Path)
    parser.add_argument("--ios-variant", choices=["Group", "Health", "ScreenTime"], default="Group")
    parser.add_argument("--macos-variant", choices=["Release", "DebugProfile"], default="Release")
    args = parser.parse_args()
    if bool(args.ios) != bool(args.macos):
        parser.error("provide both --ios and --macos to check signed builds")
    check_variants()
    print("Sign in with Apple entitlement variants OK")
    if args.ios:
        ios = check_build(args.ios, "ios", args.ios_variant)
        macos = check_build(args.macos, "macos", args.macos_variant)
        if ios != macos:
            raise SystemExit("iOS and macOS builds use different Apple teams")
        print("Signed Denoti apps and provisioning profiles OK")
