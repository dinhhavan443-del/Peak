# Peak Love · Aurora — đóng gói IPA

Gói này tạo ra `PeakLove.ipa` (app WKWebView chứa giao diện Aurora + phần Kết nối Proxy).
Giao diện đã nhúng sẵn trong `PeakLove/www/index.html` và cả `index.html` ở thư mục gốc.

## Cách 1 — có Mac (1 lệnh)

```bash
brew install xcodegen
cd PeakLove-Aurora-IPA
chmod +x build_ipa.sh sync_web.sh
./build_ipa.sh          # → PeakLove.ipa (arm64, unsigned)
```

## Cách 2 — không có Mac: build trên GitHub Actions (miễn phí)

1. Tạo repo GitHub mới, đẩy **toàn bộ** thư mục này lên (nhớ có thư mục `.github`).
2. Repo → tab **Actions** → chọn **Build PeakLove IPA** → **Run workflow**.
3. Đợi ~3 phút → mở lần chạy → mục **Artifacts** → tải `PeakLove.ipa`.

Runner `macos-14` của GitHub có sẵn Xcode, workflow đã cài XcodeGen và chạy `build_ipa.sh` giúp bạn.

## Cài lên máy

- **TrollStore** (iOS 14–17, máy hỗ trợ): mở `PeakLove.ipa` bằng TrollStore → Install.
- **Sideloadly / AltStore / Esign**: kéo file IPA vào, đăng nhập Apple ID để tự ký, rồi cài.
- Muốn ký bằng tài khoản của bạn trên Xcode: sửa `project.yml` → `DEVELOPMENT_TEAM: "XXXXXXXXXX"`,
  bỏ `CODE_SIGNING_ALLOWED=NO` trong `build_ipa.sh` (hoặc mở `PeakLove.xcodeproj` → Run/Archive).

## Sau khi mở app

1. Máy tính chạy `node PeakLove-Server.js` → lấy địa chỉ LAN in ra ở màn hình khởi động.
2. App → **Cài đặt → Địa chỉ API** → `http://IP-máy-tính:8787` → **Kết nối & nạp dữ liệu** → Cho phép *Local Network*.
3. App → **Kết nối Proxy** → chọn HTTP / HTTPS / SOCKS5 → nhập host, port, user/pass → **Kiểm tra proxy**
   (server bắt tay thật với proxy và trả về bước + độ trễ).

Không có server vẫn dùng được: app đọc dữ liệu nhúng trong `www/index.html`.

Chi tiết kỹ thuật: xem `HUONG-DAN.md`.