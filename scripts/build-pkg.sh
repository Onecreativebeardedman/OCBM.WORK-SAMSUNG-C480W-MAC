#!/bin/bash
# Builds dist/Samsung-C480W-<version>.pkg. Run scripts/build-sane.sh first.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=scripts/versions.sh
. "$ROOT/scripts/versions.sh"
[ -x "$ROOT/build/sane/scanimage" ] || { echo "Run scripts/build-sane.sh first."; exit 1; }
WORK="$(mktemp -d /tmp/c480w-pkg.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/root/Applications/Samsung C480W.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/sane" "$ROOT/dist"
swiftc -O -parse-as-library -target "arm64-apple-macosx$MACOS_MIN" \
  "$ROOT/app/Core.swift" "$ROOT/app/Main.swift" -o "$APP/Contents/MacOS/SamsungC480W"
strip -x "$APP/Contents/MacOS/SamsungC480W"
cp "$ROOT"/build/sane/* "$APP/Contents/Resources/sane/"
cp "$ROOT/ppd/Samsung_C480W.ppd" "$ROOT/LICENSE" "$ROOT/THIRD-PARTY.md" "$APP/Contents/Resources/"
cat >"$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
  <key>CFBundleName</key><string>Samsung C480W</string>
  <key>CFBundleExecutable</key><string>SamsungC480W</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleLocalizations</key><array><string>en</string><string>de</string></array>
  <key>LSMinimumSystemVersion</key><string>$MACOS_MIN</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSLocalNetworkUsageDescription</key><string>Connects to your printer over Wi-Fi. / Verbindet sich im WLAN mit deinem Drucker.</string>
</dict></plist>
PLIST
plutil -lint -s "$APP/Contents/Info.plist"
xattr -cr "$APP"
codesign --force --options runtime -s - "$APP/Contents/Resources/sane/scanimage"
codesign --force --options runtime -s - "$APP"
codesign --verify --deep --strict "$APP"
rm -rf "$ROOT/build/Samsung C480W.app"
ditto "$APP" "$ROOT/build/Samsung C480W.app"

pkgbuild --analyze --root "$WORK/root" "$WORK/components.plist" >/dev/null
plutil -replace 0.BundleIsRelocatable -bool NO "$WORK/components.plist"
mkdir "$WORK/scripts" && install -m 755 "$ROOT/installer/scripts/postinstall" "$WORK/scripts/"
pkgbuild --root "$WORK/root" --component-plist "$WORK/components.plist" --scripts "$WORK/scripts" \
  --identifier "$BUNDLE_ID.pkg" --version "$VERSION" --install-location / --ownership recommended \
  "$WORK/component.pkg" >/dev/null
mkdir "$WORK/resources" && cp "$ROOT/LICENSE" "$WORK/resources/LICENSE.txt"
cp -R "$ROOT"/installer/*.lproj "$WORK/resources/"
sed -e "s/@VERSION@/$VERSION/g" -e "s/@MACOS_MIN@/$MACOS_MIN/g" -e "s/@ID@/$BUNDLE_ID.pkg/g" \
  "$ROOT/installer/distribution.xml" >"$WORK/distribution.xml"
PKG="$ROOT/dist/Samsung-C480W-$VERSION.pkg"
productbuild --distribution "$WORK/distribution.xml" --resources "$WORK/resources" \
  --package-path "$WORK" "$PKG" >/dev/null
(cd "$ROOT/dist" && shasum -a 256 "$(basename "$PKG")" | tee "$(basename "$PKG").sha256")
