#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
app="$out/Payload/Float.app"
mkdir -p "$app"
cp Info.plist "$app/"
plutil -lint "$app/Info.plist"
for scale in 2 3; do
  size=$((60 * scale))
  sips -z "$size" "$size" ../public/icon-512.png --out "$app/AppIcon60x60@${scale}x.png"
done
sdk="$(xcrun --sdk iphoneos --show-sdk-path)"
xcrun --sdk iphoneos swiftc -sdk "$sdk" -target arm64-apple-ios16.0 \
  -swift-version 5 -O -parse-as-library Float.swift -o "$app/Float"
xcrun lipo -verify_arch arm64 "$app/Float"
xcrun vtool -show-build "$app/Float" | grep -E 'platform +IOS$'
# No developer identity, provisioning profile or Apple credentials in CI.
# Remove the linker's ad-hoc signature. AltStore signs for the user's own device.
if codesign -d "$app/Float" 2>/dev/null; then
  codesign --remove-signature "$app/Float"
fi
(cd "$out" && /usr/bin/zip -qr Float.ipa Payload)
python3 verify.py "$out/Float.ipa"
mkdir -p build
cp "$out/Float.ipa" build/
(cd build && shasum -a 256 Float.ipa > Float.ipa.sha256 && cat Float.ipa.sha256)
