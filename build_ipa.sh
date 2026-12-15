#!/usr/bin/env bash
# Build PeakLove.ipa từ project WKWebView (chạy trên macOS có Xcode + XcodeGen)
#
#   chmod +x ios/build_ipa.sh && ./ios/build_ipa.sh
#
# Không ký (máy không có tài khoản dev) → IPA "unsigned", cài bằng TrollStore /
# Sideloadly / AltStore / Esign sau khi tự ký. Muốn ký bằng tài khoản Apple của bạn
# thì đặt DEVELOPMENT_TEAM + bỏ CODE_SIGNING_ALLOWED=NO (xem README).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"

echo "==> 1/4 đồng bộ giao diện HTML"
./sync_web.sh

echo "==> 2/4 kiểm tra công cụ"
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "LỖI: cần macOS + Xcode (xcodebuild)." >&2
  exit 1
fi
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "LỖI: thiếu xcodegen → cài bằng: brew install xcodegen" >&2
  exit 1
fi

echo "==> 3/4 tạo project + build Release (arm64)"
xcodegen generate --spec project.yml
rm -rf build
xcodebuild \
  -project PeakLove.xcodeproj \
  -scheme PeakLove \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP="build/Build/Products/Release-iphoneos/PeakLove.app"
if [ ! -d "$APP" ]; then
  echo "LỖI: không tìm thấy $APP" >&2
  exit 1
fi

echo "==> 4/4 đóng gói IPA"
rm -rf Payload PeakLove.ipa
mkdir -p Payload
cp -R "$APP" Payload/
zip -qry PeakLove.ipa Payload
rm -rf Payload

echo ""
echo "XONG → $HERE/PeakLove.ipa  ($(du -h PeakLove.ipa | cut -f1))"
echo "Cài: TrollStore / Sideloadly / AltStore / Esign (tự ký nếu chưa ký)."