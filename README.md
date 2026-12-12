# Tinh Quẻ

Ứng dụng tra cứu Kinh Dịch, rút bài Tarot và Tử Vi (tiếng Việt, bản cá nhân).

## Tính năng

- **Kinh Dịch** — gieo quẻ 6 hào, quẻ biến, luận giải; nội dung Ngô Tất Tố (4 tab).
- **Tarot** — bộ bài Waite–Smith 1910 (ảnh public domain, Pamela Colman Smith), Sơ Khai, Hàng Trống Thăng Long, Con đường Tơ lụa (Silk Road Tarot) + bộ người dùng tự
  thêm; nghĩa 78 lá tiếng Việt. Lá ngược hiện đang tắt theo quyết định
  02/12/2026 (nghĩa ngược đã có sẵn, chưa có cài đặt bật). Tarot chưa có
  lịch sử/AI luận giải.
- **Tử Vi** — lập lá số 12 cung (tứ hóa, lưu hóa theo năm xem), xem chi tiết
  từng cung với diễn giải offline đợt 1 (2016 nghĩa sao×chi×cung, tiếng Việt —
  nhatnguyet/ziwei-knowledge CC BY-NC 4.0), lịch sử mở lại lá số đã lập.
- **Lịch sử** — lưu kết quả gieo Kinh Dịch và lá số Tử Vi trong SQLite.
- **AI** — luận giải sâu cho Kinh Dịch; client OpenAI-compatible; người dùng tự nhập Base URL + API key
  (không nhúng key vào app, bắt buộc HTTPS trừ localhost).

## Giấy phép

- **Mã nguồn** (`lib/`, `test/`, `tools/`): Apache License 2.0 (xem `LICENSE`).
- **Dữ liệu trong `assets/` mỗi khối theo giấy phép riêng** (xem `NOTICE.md`):
  - Diễn giải Tử Vi chính tinh: CC BY-NC 4.0 — chỉ dùng phi thương mại; app này
    phát hành miễn phí, không thu tiền, không quảng cáo.
  - Kinh Dịch Ngô Tất Tố: public domain (tác giả 1893–1954).
  - Ảnh Tarot Waite–Smith 1910: public domain (Pamela Colman Smith, 1909–1910).
  - Bộ Sơ Khai / Hàng Trống Thăng Long: ảnh do AI tạo theo lệnh của chủ nhân
    dự án; hồ sơ nguồn gốc: `docs/nghien-cuu/ho-so-bo-bai-viet.md`.
  - Bộ Con đường Tơ lụa (Silk Road Tarot): ảnh do AI tạo; hồ sơ nguồn gốc:
    `docs/nghien-cuu/ho-so-silk-road-tarot.md`.
  - Diễn giải Kỳ Môn: tự viết.
  - Phông Cormorant + Inter: SIL Open Font License 1.1.
  - Icon ngựa Dịch Mã (Font Awesome Free 6.2.0): CC BY 4.0.
- **Thư viện phụ thuộc:** xem trang "Giấy phép mã nguồn mở" trong app
  (Cài đặt → Giấy phép mã nguồn mở).

## Yêu cầu

- Flutter 3.50+ (Dart 3.14+), Android SDK 36.
- Lần đầu chạy `flutter pub get`.

## Dữ liệu không nằm trong git

Một số asset sinh từ dữ liệu nguồn bị `.gitignore` (bản quyền/nội dung cá nhân):

| Asset | Nguồn | Sinh lại bằng |
|---|---|---|
| `assets/data/kinh_dich/que_64_vi.json` | `data_sources/` | `python -I tools/build_kinh_dich_data.py` |
| `assets/data/kinh_dich/ngtt/` | `data_sources/kinh_dich_ngo_tat_to.md` | `python -I tools/build_ngtt_data.py` |

Clone mới cần `data_sources/` đầy đủ thì mới build được. Thiếu asset →
`flutter build` báo lỗi thiếu file khai báo trong `pubspec.yaml`.

## Kiểm tra

```bash
flutter analyze          # phải 0 issue
flutter test             # 284 test (1 golden glyph đang chờ quyết cập nhật ảnh chuẩn)
flutter test --coverage  # báo cáo coverage/lcov.info
```

## Build APK

```bash
# Một APK chung (mọi ABI) — ~59 MB
flutter build apk --release

# Tách theo ABI — mỗi file ~20-25 MB, phù hợp phát hành
flutter build apk --release --split-per-abi
```

Bản release hiện ký bằng debug key (`android/app/build.gradle.kts` còn TODO) —
cần tạo keystore riêng trước khi phát hành.

## Cấu trúc

```
lib/
  core/        # ai, settings, history, disclaimer, theme, nav
  kinhdich/    # model, logic (gieo, lunar, mai hoa), data, pages
  tarot/       # model, data (deck), pages, controller
assets/
  data/        # JSON nội dung (một phần sinh từ data_sources/)
  tarot/decks/ # bộ Waite–Smith 1910 (webp, public domain)
  fonts/       # Cormorant + Inter (đủ glyph tiếng Việt)
tools/         # script Python sinh dữ liệu
```
