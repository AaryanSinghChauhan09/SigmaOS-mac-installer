#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
MODE="${1:?preview or recovery}"
OUT="${2:-build}"
[[ "$MODE" == "preview" || "$MODE" == "recovery" ]] || exit 2
export SIGMAOS_RECOVERY_BUILD="$MODE"
APP="$OUT/SigmaOS Installer.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
mkdir -p "$APP/Contents/Resources/en.lproj"
cp Resources/en.lproj/InfoPlist.strings "$APP/Contents/Resources/en.lproj/InfoPlist.strings"
# Build the standalone Recovery target with XcodeBuildMCP before packaging.
if command -v "${XCODEBUILDMCP:-xcodebuildmcp}" >/dev/null 2>&1; then
  "${XCODEBUILDMCP:-xcodebuildmcp}" swift-package build --package-path "$PWD" --configuration release
else
  # Release builders need only Xcode's bundled Swift tools.
  xcrun swift build --package-path "$PWD" --configuration release
fi
./test-all.sh "$OUT/checks"
cp .build/release/SigmaOSRecovery "$APP/Contents/MacOS/SigmaOSRecovery"
[[ "$("$APP/Contents/MacOS/SigmaOSRecovery" --build-mode)" == "$MODE" ]]
# The small Recovery OS may omit frameworks present in a full macOS install.
# Recovery stubs can omit UI and hashing frameworks present in full macOS.
dependencies=$(xcrun otool -L "$APP/Contents/MacOS/SigmaOSRecovery")
if [[ $dependencies == *'/SwiftUI.framework/'* ||
      $dependencies == *'/Combine.framework/'* ||
      $dependencies == *'/CryptoKit.framework/'* ||
      $dependencies == *'/CryptoTokenKit.framework/'* ]]; then
  echo 'Recovery executable links a framework unavailable in older Recovery OS' >&2
  exit 1
fi
# The macOS 13.5 stub loads only these Swift libraries. It has no AppKit
# overlay, so calls such as NSSound.beep() stop Recovery from launching.
while read -r lib; do
  case $lib in
    libswiftCore.dylib | libswiftDarwin.dylib | libswiftDispatch.dylib | libswiftObjectiveC.dylib | libswift_Concurrency.dylib) ;;
    *)
      echo "Recovery executable requires $lib, which older Recovery OS lacks" >&2
      exit 1
      ;;
  esac
done < <(printf '%s\n' "$dependencies" | grep '/usr/lib/swift/' | grep -v ', weak)' | sed -E 's#.*/usr/lib/swift/([^ ]+).*#\1#')
if grep -REn '^[[:space:]]*import[[:space:]]+(SwiftUI|Combine|CryptoKit|CryptoTokenKit)' Sources; then
  echo 'Recovery sources import a framework unavailable in older Recovery OS' >&2
  exit 1
fi
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>SigmaOSRecovery</string>
<key>CFBundleIdentifier</key><string>org.aurorasilicon.sigmaos.recovery.$MODE</string>
<key>SigmaOSRecoveryBuildMode</key><string>$MODE</string>
<key>SigmaOSRecoveryDataLayout</key><string>external-install-data-v1</string>
<key>CFBundleName</key><string>SigmaOS Installer</string>
<key>CFBundleDisplayName</key><string>SigmaOS Installer</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$APP"
codesign --verify --deep --strict "$APP"
xcrun clang -fobjc-arc -Wall -Wextra -Werror -framework Foundation Tests/BundleLookupCheck.m -o "$OUT/bundle-lookup-check"
"$OUT/bundle-lookup-check" "$(cd "$APP" && pwd)"
if [[ "$MODE" == "recovery" ]]; then
  PYTHONPATH=../Engine/overlay/src python3 - "$APP" "$OUT/sigmaos-recovery-app.json" <<'PY'
import json
from pathlib import Path
import sys
from sigmaos_recovery import app_inventory
Path(sys.argv[2]).write_text(json.dumps(app_inventory(Path(sys.argv[1])), sort_keys=True, indent=2) + "\n")
PY
fi
printf 'Built %s\n' "$APP"
