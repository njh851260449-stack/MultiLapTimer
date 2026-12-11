#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "XcodeGen missing. Install with: brew install xcodegen"
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "xcodebuild missing. Run this on macOS with Xcode installed."
  exit 1
fi

xcodegen generate

rm -rf build/Payload build/MultiLapTimer-unsigned.ipa
mkdir -p build

xcodebuild \
  -project MultiLapTimer.xcodeproj \
  -scheme MultiLapTimer \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

mkdir -p build/Payload
cp -R "build/Build/Products/Release-iphoneos/MultiLapTimer.app" build/Payload/
cd build
zip -qry MultiLapTimer-unsigned.ipa Payload

echo
echo "Unsigned IPA: $(pwd)/MultiLapTimer-unsigned.ipa"
echo "Sign/install it with Sideloadly or AltStore on Windows/iPhone."
