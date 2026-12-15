# Brief đóng băng chuyến 2012 — Widget Hướng A + AI luận giải Tử Vi MVP

Ngày: 15/12/2026. Chủ nhân duyệt widget Hướng A và lệnh làm gộp một thể
sau nghiên cứu AI Tử Vi; Manager giao 07:52 ngày 15/12/2026.
Căn cứ: ảnh `~/workspace/your_files/widget-lich-tinh-que-v2/huong-a-bloc-giay-do-2.png`,
báo cáo widget cùng thư mục, 2 báo cáo `~/workspace/your_files/ai-luan-giai-tu-vi/`,
hồ sơ hiện trạng `ho-so-hien-trang-widget-tuvi-ai-2026-12-15.md`.
HEAD nền `aef49f7` (1.0.0-2011, chưa xác nhận đạt máy thật).

## Mục tiêu (tối đa 3 mục chính)

1. Widget Hướng A Tờ lịch bloc giấy dó 2.0: nền sáng khóa cứng (một
   palette cho initialLayout + RemoteViews + mọi cỡ, không values-night
   tự đổi), dải Giờ hoàng đạo cố định đáy 4×2 (khung gần nhất nổi son),
   cột chữ phải ≥55% bề ngang, số dương rất lớn trái, âm lịch/can chi/
   nhãn hoàng-hắc đạo/tiết khí/sự kiện gần; 2×2 rút gọn thứ+số+âm+nhãn,
   kéo cao thêm can chi + giờ tốt gần nhất; kéo 4×3 thêm dải tuần
   (T2–CN, dương/âm, hôm nay nổi son); không cắt chữ, không dựa
   autoSizeTextType, cỡ chữ tự tính theo khổ thật + phóng chữ hệ thống
   (hy sinh tiết khí → can chi tháng → sự kiện phụ trước; không cắt số
   ngày/ngày âm/nhãn hoàng-hắc đạo); nút ‹ › ±30 ngày + Hôm nay vùng
   chạm ≥48dp, dấu hiệu ngày khác rõ, hai widget độc lập, tự về hôm nay
   sau nửa đêm, cập nhật đè/khởi động lại/qua nửa đêm, hết dữ liệu đệm
   hiện mời mở app. Tháng nhuận nhãn "nhuận" luôn hiện; sự kiện dài cắt
   1 dòng + …; hắc đạo xám ấm.
2. AI luận giải Tử Vi MVP: nút "Hỏi AI luận giải" trong trang lá số,
   AiService BYOK sẵn có (chưa cấu hình dẫn Cài đặt), đồng ý riêng tư
   lần đầu, chỉ gửi dữ liệu lá số engine tự tính kèm mã căn cứ ev,
   KHÔNG gửi 2.016 mục CC BY-NC (prompt builder không truy cập
   TuViDienGiaiLoader), không tên/ngày giờ sinh gốc/nơi sinh; đầu ra
   JSON cấu trúc, kiểm tự động mã ev + tên sao/cung + số liệu + từ cấm
   tuyệt đối/y tế/tài chính/pháp lý, sai thử lại tối đa 1 lần, vẫn sai
   báo lỗi thân thiện không lưu; chống lộ JSON thô, chống bấm đúp, lưu
   lịch sử đúng bản ghi lá số (mở lại hiện đủ, không gọi lại AI), dòng
   nhắc tham khảo cố định do app chèn, nút báo cáo nội dung AI; chưa
   phi hóa — cấm AI luận phi hóa, ghi giới hạn khi được hỏi.
3. Tích hợp một APK cuối 1.0.0-2012 sau soát bug độc lập 0 chặn, báo
   Manager trước mọi file/phản hồi chủ nhân, GitHub báo trước khi đẩy.

## Chia làn theo vùng file

- Làn W (widget): `android/app/src/main/kotlin/com/tinhque/tinhque/LichWidget*.kt`,
  `android/app/src/main/res/layout/widget_lich_*.xml`,
  `res/values*/colors_widget.xml`, `res/values/styles_widget.xml`,
  `res/drawable/widget_*.xml`, `res/xml/widget_lich_*_info.xml`,
  phần ghi ảnh chụp widget phía Dart (`lib/lich/` chỉ file snapshot
  widget), test widget Kotlin/Dart liên quan.
- Làn T (Tử Vi AI): file mới `lib/tuvi/ai/`, tích hợp
  `lib/tuvi/pages/la_so_page.dart`, lịch sử `lib/core/history/` chỉ khi
  cần trường AI Tử Vi, test Dart liên quan. Không đụng
  `lib/core/ai/` trừ khi brief bổ sung; dùng lại AiService/mẫu JSON/
  race guard sẵn có.
- Tích hợp (phiên chính): pubspec version, analyze + test toàn bộ một
  lần, commit đóng băng, soát độc lập, build một APK, checklist.

## Ngoài phạm vi

Palette đêm/Hướng 3, phi hóa, gửi diễn giải CC BY-NC, nhúng khóa API,
thương mại hóa, đổi bố cục lá số 12 cung, Lục Hào, iOS.

## Test hồi quy bắt buộc

- Widget: logic khổ/cỡ chữ/thứ tự hy sinh, dải giờ cố định, dải tuần,
  ngày khác/hôm nay, hết dữ liệu; test hiện có không rớt.
- AI: prompt không chứa chuỗi dien_giai.json khóa m, không chứa tên/
  ngày giờ sinh gốc; mã ev lạ/sao bịa bị chặn; JSON lỗi không lưu;
  bấm đúp không gọi hai lần; lịch sử đúng bản ghi; từ cấm bị chặn.
- Toàn bộ: flutter analyze + flutter test một lần ở tích hợp.
- Máy thật (chủ nhân, sau bàn giao Manager): ca cập nhật đè + khởi
  động lại + qua nửa đêm theo báo cáo widget mục tiêu chí; ghi CHƯA
  KIỂM trong báo cáo bàn giao.

## Cập nhật 15/12/2026 — chủ nhân chọn luận theo cấu trúc mã căn cứ
Sau 4 vòng phản biện lớp kiểm mẫu/từ khóa còn chặn cùng gốc, chủ nhân
chọn đổi AI Tử Vi sang đầu ra có cấu trúc: mỗi nhận định gắn mã căn cứ
cung/sao/tứ hóa/vận thật do engine cấp; app kiểm cấu trúc/quan hệ trước
khi hiện/lưu; nhận định không mã/sai mã bị loại hoặc thử lại có trần;
khủng hoảng xử lý trước khi gọi AI; giữ nguyên riêng tư/bản quyền/chi
phí/audit đã qua. Phản biện + audit vùng chạm tới 0 chặn mới build/push.

## Quyết chủ nhân 15/12/2026 — chấp nhận giới hạn MVP thử nghiệm
Phản biện cấu trúc mã căn cứ còn 2 chặn (đại từ xuyên câu/viết tắt/cung
theo chi/trần mã; khủng hoảng/an toàn diễn đạt mới) đã sửa ở commit
4caea14, chưa phản biện lại 0 chặn. Chủ nhân ghi quyết chấp nhận giới
hạn lớp kiểm mẫu/từ khóa cho MVP thử nghiệm AI Tử Vi: giao diện nhãn
"bản thử nghiệm · kiểm mã căn cứ", không tuyên bố không bịa, ghi chưa
qua duyệt chuyên gia; build bản 1.0.0-2012 bàn giao qua Manager. Audit
vùng dữ liệu/khóa/provider và widget đã qua 0 chặn; máy thật realme
8 Pro chưa kiểm.
