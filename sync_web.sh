#!/usr/bin/env bash
# Đồng bộ giao diện HTML (index.html) vào bundle iOS: PeakLove/www
# Chạy được ở 2 kiểu thư mục:
#   - ios/sync_web.sh  (khi project còn nằm trong thư mục ios/, index.html ở ..)
#   - ./sync_web.sh    (khi đã bung zip IPA ra thư mục gốc)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
DEST="$HERE/PeakLove/www"

mkdir -p "$DEST"

SRC=""
for c in "$ROOT/index.html" "$HERE/index.html"; do
  if [ -f "$c" ]; then SRC="$c"; break; fi
done

if [ -n "$SRC" ]; then
  SRC_DIR="$(dirname "$SRC")"
  rm -rf "$DEST"
  mkdir -p "$DEST/assets"
  cp "$SRC" "$DEST/index.html"
  for img in "$SRC_DIR"/assets/*.png; do
    [ -f "$img" ] && cp "$img" "$DEST/assets/" || true
  done
  echo "[sync] đã copy $SRC → $DEST"
else
  echo "[sync] không thấy index.html bên ngoài — giữ nguyên www/index.html có sẵn trong bundle"
fi

ls -la "$DEST"