# Peak Love · Aurora — gói IPA (giao diện HTML bọc WKWebView)

Gói này chứa **toàn bộ project iOS** để tạo `PeakLove.ipa`. Máy Linux/Windows không
biên dịch được IPA (Apple chỉ cho phép trên macOS + Xcode), nên đây là gói "1 lệnh build":

```
PeakLove-Aurora-IPA/
├── project.yml                 # project XcodeGen (iOS 15+, iPhone + iPad)
├── PeakLove/
│   ├── App.swift               # entry SwiftUI
│   ├── PanelWebView.swift      # WKWebView + haptic native + mở link ngoài
│   ├── Info.plist              # ATS (cho phép HTTP LAN) + local network + icon dark
│   ├── Assets.xcassets/        # AppIcon 1024 (aurora teal→azure)
│   └── www/index.html          # GIAO DIỆN (bản Aurora, đã nhúng logo + dữ liệu)
├── build_ipa.sh                # build → PeakLove.ipa (không cần mở Xcode)
└── sync_web.sh                 # copy lại index.html mới vào bundle
```

## Build trên macOS (3 bước, ~1 phút)

```bash
brew install xcodegen        # nếu chưa có
unzip PeakLove-Aurora-IPA.zip && cd PeakLove-Aurora-IPA
chmod +x *.sh && ./build_ipa.sh
# → PeakLove.ipa  (arm64, unsigned)
```

Cài bằng **TrollStore / Sideloadly / AltStore / Esign** (tự ký nếu chưa ký).
Muốn ký bằng tài khoản Apple của bạn: mở `project.yml`, đặt `DEVELOPMENT_TEAM: "XXXXXXXXXX"`,
rồi bỏ `CODE_SIGNING_ALLOWED=NO` trong `build_ipa.sh` (hoặc mở `PeakLove.xcodeproj` → Run/Archive).

## Dùng app sau khi cài

1. Chạy server trên máy tính: `node PeakLove-Server.js` (một file, không cần cài gì) —
   màn hình khởi động in ra địa chỉ dạng `http://192.168.x.x:8787/`.
2. Trong app: **Cài đặt → Địa chỉ API** → nhập `http://IP-máy-tính:8787` →
   **Kết nối & nạp dữ liệu**. iOS sẽ hỏi quyền *Local Network* → Cho phép.
3. **Kết nối Proxy**: chọn HTTP / HTTPS / SOCKS5, nhập host + port (+ user/pass nếu có) →
   **Kiểm tra proxy**. App gọi `POST /api/proxy/test`, server bắt tay thật với proxy
   (HTTP CONNECT / SOCKS5 greeting + xác thực) rồi trả về bước thành công và độ trễ.

Không có server/mạng? App vẫn chạy đầy đủ bằng **dữ liệu nhúng** trong `www/index.html`
(mở khóa máy bay cũng xem được, chỉ là trạng thái máy chủ báo Offline).

## Ghi chú

- Ứng dụng chỉ hiển thị giao diện, lưu trạng thái trong `localStorage` và cấu hình proxy;
  không đọc bộ nhớ, không gắn vào tiến trình game, không gửi dữ liệu ra ngoài.
- Haptic: `navigator.vibrate` không có trên iPhone nên wrapper ánh xạ sang
  `UIImpactFeedbackGenerator` (rung khi bật/tắt cấu hình và khi kiểm tra proxy).
- Đổi nội dung: sửa `www/index.html` (dữ liệu nhúng) hoặc cấu hình `data/items.json`
  ở server rồi chạy `sync_web.sh` để cập nhật bản trong app.