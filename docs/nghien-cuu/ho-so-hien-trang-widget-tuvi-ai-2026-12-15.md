# Hồ sơ hiện trạng widget + Tử Vi/AI — phiên Tinh Quẻ gửi Manager/Hỗ trợ

Ngày lập: 15/12/2026. Phạm vi: chỉ nghiên cứu, chưa code/build APK.
Repo `~/workspace/tinh-que-td`, HEAD `aef49f7` (bản 1.0.0-2011).
Thay đổi chưa commit: `docs/nghien-cuu/quy-trinh-nhanh.md` (+11 dòng ca
kiểm widget máy thật) và chính hồ sơ này.

## 1. Widget lịch hiện trạng (bản 2011)

- Hai widget: lớn 4×2 (min 250×130dp) và nhỏ 2×2 (min 110×110dp),
  kéo giãn ngang/dọc, `updatePeriodMillis` 30 phút chỉ là dự phòng;
  cập nhật chính qua Dart ghi ảnh chụp JSON nhiều ngày + boot receiver
  (`android/app/src/main/res/xml/widget_lich_{lon,nho}_info.xml`).
- Code: `LichWidget.kt` (931 dòng) + `LichWidgetLogic.kt` (206 dòng),
  layout `widget_lich_lon.xml` / `widget_lich_nho.xml`, palette
  `values/colors_widget.xml` + `values-night/colors_widget.xml`.
- Nội dung: ngày dương/âm, can chi, hoàng/hắc đạo, dải Giờ hoàng đạo,
  sự kiện, nút chuyển ngày (±30 ngày nhờ dữ liệu nhiều ngày), nút Hôm nay,
  tự về hôm nay sau nửa đêm.
- Mẫu chuẩn đã duyệt: Hướng 1 "Tờ lịch bloc giấy dó"
  (`docs/nghien-cuu/widget-lich-moi/huong-1-to-lich-bloc.png`, ảnh so
  sánh `so-sanh-3-huong.png`). Hướng 3 Đêm chàm chỉ là ứng viên tối,
  chưa duyệt triển khai.
- Lỗi máy thật đã sửa ở 2011 (nguyên nhân gốc xác nhận bằng code):
  palette đêm nâu tối `#2A1E14` chưa duyệt làm widget đổi nền sau cập
  nhật RemoteViews; đọc sai `OPTION_APPWIDGET_MIN/MAX` theo hướng màn
  hình làm ẩn dải Giờ hoàng đạo khi kéo cao; cột chữ ~132dp +
  `autoSizeTextType` bị launcher ColorOS bỏ qua gây cắt chữ/ellipsis.
  Trước đó bản 2008 widget lớn lỗi tải vì thẻ `<View>` thuần không
  được RemoteViews hỗ trợ.
- **Còn chờ xác nhận máy thật (realme 8 Pro):** cài đè 2011, khởi động
  lại máy, chờ widget cập nhật rồi kiểm nền giấy dó không đổi nâu tối,
  dải Giờ hoàng đạo đủ ở đáy, chữ âm lịch/can chi/tên thần không cắt,
  kéo giãn lớn/nhỏ, nút chuyển ngày/Hôm nay, hai widget độc lập, phóng
  chữ hệ thống, qua nửa đêm. Chưa có xác nhận đạt; chuyến 2011 chưa
  coi xong.
- Giới hạn đã biết cho thiết kế lại:
  - RemoteViews chỉ hỗ trợ danh sách layout/widget giới hạn; không
    `<View>` thuần, tương tác chỉ qua PendingIntent (bấm), không cuộn/
    vuốt tự do trong widget.
  - Font tùy biến (`@font/...`) trong RemoteViews có thể bị launcher
    ColorOS bỏ qua lặng lẽ; Noto trên widget phải kiểm máy thật trước
    khi hứa.
  - `autoSizeTextType` không đáng tin trên ColorOS; phải tự tính cỡ
    chữ theo khổ widget thật (dọc: minWidth×maxHeight; ngang:
    maxWidth×minHeight).
  - ColorOS quản pin là biến số lớn cho cập nhật qua nửa đêm; bản đệm/
    `initialLayout` lúc khởi động có thể giống mẫu rồi đổi khác khi
    RemoteViews cập nhật — ca kiểm bắt buộc đã vào quy trình.
  - Kiến trúc hiện tại (Dart ghi JSON nhiều ngày + Kotlin RemoteViews)
    được nghiên cứu 12/12 kết luận giữ được, không cần
    home_widget/Glance. Đối thủ tham chiếu: Lịch Âm Việt (12 widget);
    4×2 thực tế ~276×117dp nên phân cấp nội dung phải gắt.

## 2. Tử Vi hiện trạng

- Engine tự viết: `lib/tuvi/logic/tuvi_engine.dart` (338 dòng) +
  `quy_tac_viet.dart` (264 dòng); lối Việt: GMT+7 cố định, giờ Tý 23h
  mở ngày mới, tháng nhuận như tháng trước, tứ hóa Canh Đồng Khoa–Âm
  Kỵ. Đối chiếu chuẩn tuvivietnam.vn (tứ hóa 48/48, lập lại khớp).
  Giới hạn: GMT+7 cố định có thể lệch người sinh ngoài Việt Nam/miền
  Nam trước 1975.
- Lá số 12 cung, tứ hóa/lưu hóa, sao lưu, tiểu vận, diễn giải 93 sao
  phụ; trang lá số `la_so_page.dart` (1.473 dòng). Bố cục 12 cung
  không đổi nếu chưa có mẫu riêng duyệt.
- Diễn giải offline: `assets/data/tuvi/dien_giai.json` (786.558 byte):
  khóa `m` 2.016 mục chính tinh, `phu` 93 mục sao phụ/tạp diệu/sao
  vòng/Tuần/Triệt tự biên soạn 09/12/2026, `sao` 107, `an` 11.
  Loader `tuvi_dien_giai_loader.dart` tra theo sao/cung/chi, thiếu thì
  rơi về diễn giải phụ.
- **Bản quyền:** 2.016 mục chính tinh từ nhatnguyet/ziwei-knowledge
  **CC BY-NC 4.0** → app phát hành miễn phí phi thương mại khi còn
  đóng gói dữ liệu này; Credits đã ghi. Hệ quả cho AI luận giải: nếu
  gửi nội dung diễn giải CC BY-NC lên API AI bên ngoài hoặc dùng để
  sinh nội dung thương mại thì phải xét điều khoản NC + ghi công;
  dữ liệu lá số do engine tự tính (sao/cung/tứ hóa) không thuộc
  CC BY-NC.
- Lịch sử: dùng chung hạ tầng `lib/core/history/` (database/repository/
  provider/page) với các module khác; lá số lưu và mở lại được.
- **Điểm chưa có AI:** Tử Vi hiện **không có** luận giải AI (grep
  `lib/tuvi` không có gọi AI); chỉ diễn giải offline từng sao/cung,
  chưa tổng hợp toàn lá số, chưa phi hóa.

## 3. Hạ tầng AI hiện có (dùng chung, Tử Vi chưa nối)

- `lib/core/ai/ai_service.dart` (230 dòng): gọi API chat tương thích
  OpenAI; **không nhúng key** — key/baseUrl/model do người dùng nhập
  trong Cài đặt, khóa lưu kho bảo mật điện thoại. Có thử lại khi lỗi
  tạm thời, lỗi không kèm chi tiết gốc để tránh lộ endpoint.
- Mẫu chuẩn `ai-json-lich-su`: `luan_giai_json.dart` (189 dòng) chống
  lộ JSON thô, không lưu kết quả lỗi, mở lại lịch sử hiện đủ;
  `ai_race_guard.dart` chống bấm đúp/ghi đè; `ai_luan_giai.dart`
  (126 dòng) điều phối lượt luận giải.
- Module đã nối AI: Kinh Dịch (`prompts.dart` dựng prompt từ kết quả
  gieo + câu hỏi) và Tarot (`tarot_ai_prompt.dart`). Kỳ Môn có diễn
  giải offline 40 mục, chưa nối AI tương tự Tử Vi.
- Điểm cần nghiên cứu cho AI Tử Vi: đóng gói dữ liệu lá số gửi AI sao
  cho chống bịa (chỉ gửi sao/cung/tứ hóa engine đã tính, bắt AI trích
  dẫn vị trí), giới hạn độ dài prompt cho 12 cung, chi phí/token theo
  model người dùng tự nhập, lưu kết quả vào lịch sử lá số, và ranh
  giới bản quyền ở mục 2.

## 4. Việc phiên Tinh Quẻ chờ

- Không tự code/build APK trong lượt nghiên cứu này.
- Khi Hỗ trợ báo Manager, phiên này đối chiếu tính khả thi trong repo
  theo giao của Manager (vùng file widget/Tử Vi/AI ở trên), kèm ca
  kiểm cập nhật đè máy thật nếu chạm widget/giao diện/dữ liệu.
