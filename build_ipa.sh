#!/usr/bin/env bash
# Build PeakLove.ipa từ project WKWebView (macOS + Xcode + XcodeGen)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"

echo "==> 1/5 đồng bộ giao diện HTML"
./sync_web.sh

echo "==> 2/5 kiểm tra Info.plist"
INFO_PLIST="$HERE/PeakLove/Info.plist"
if [ ! -f "$INFO_PLIST" ]; then
  echo "LỖI: Không tìm thấy Info.plist tại: $INFO_PLIST" >&2
  echo "Hãy bảo đảm thư mục PeakLove/Info.plist được commit lên GitHub." >&2
  exit 1
fi
/usr/bin/plutil -lint "$INFO_PLIST"

echo "==> 3/5 kiểm tra công cụ"
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "LỖI: cần macOS + Xcode (xcodebuild)." >&2
  exit 1
fi
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "LỖI: thiếu xcodegen → cài bằng: brew install xcodegen" >&2
  exit 1
fi

echo "==> 4/5 tạo project + build Release (arm64)"
xcodegen generate --spec "$HERE/project.yml"
rm -rf "$HERE/build"
xcodebuild \
  -project "$HERE/PeakLove.xcodeproj" \
  -scheme PeakLove \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath "$HERE/build" \
  -destination 'generic/platform=iOS' \
  INFOPLIST_FILE="$INFO_PLIST" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP="$HERE/build/Build/Products/Release-iphoneos/PeakLove.app"
if [ ! -d "$APP" ]; then
  echo "LỖI: không tìm thấy $APP" >&2
  exit 1
fi
if [ ! -f "$APP/Info.plist" ]; then
  echo "LỖI: Xcode không tạo Info.plist trong PeakLove.app" >&2
  exit 1
fi

echo "==> 5/5 đóng gói IPA"
cd "$HERE"
rm -rf Payload PeakLove.ipa
mkdir -p Payload
cp -R "$APP" Payload/
/usr/bin/zip -qry PeakLove.ipa Payload
rm -rf Payload

echo ""
echo "XONG → $HERE/PeakLove.ipa  ($(du -h PeakLove.ipa | cut -f1))"
echo "IPA unsigned; cần ký bằng công cụ phù hợp trước khi cài nếu thiết bị không hỗ trợ cài unsigned."
