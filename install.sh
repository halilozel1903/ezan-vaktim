#!/bin/zsh
# Builds Ezan Vaktim, installs it to ~/Applications and starts it.
set -e
cd "$(dirname "$0")"

# Use Xcode even when only the Command Line Tools are selected.
if ! xcodebuild -version >/dev/null 2>&1; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

BUILD="$HOME/Library/Caches/EzanVaktimBuild"
APP="$HOME/Applications/EzanVaktim.app"

echo "Building…"
# A new build number makes macOS redraw the widget after an update.
xcodebuild -quiet -project EzanVaktim.xcodeproj -scheme EzanVaktim -configuration Release \
  -destination 'platform=macOS' -derivedDataPath "$BUILD" \
  CURRENT_PROJECT_VERSION="$(date +%Y%m%d.%H%M)" build

killall EzanVaktim 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf "$APP"
ditto "$BUILD/Build/Products/Release/EzanVaktim.app" "$APP"
# Keep a single copy, or the widget gallery can list the app twice.
rm -rf "$BUILD/Build/Products/Release/EzanVaktim.app"
open "$APP"
echo "Installed: $APP"
