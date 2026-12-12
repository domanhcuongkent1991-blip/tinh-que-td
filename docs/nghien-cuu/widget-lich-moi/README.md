# Mẫu thiết kế lại widget lịch Tinh Quẻ (12/12/2026)

Căn cứ nghiên cứu phiên Hỗ trợ: `~/workspace/your_files/widget-lich-tinh-que/`
(3 hướng, giới hạn AppWidget/RemoteViews). Dữ liệu ngày thật 12/12/2026:
âm 4/11, Canh Thân, Thanh Long hoàng đạo, giờ tốt Tý/Sửu/Thìn/Tỵ/Mùi/Tuất,
còn 56 ngày tới Tết 06/02/2027. Mỗi hướng đủ widget 4×2 + 2×2 trên nền
màn hình chính sáng và tối. Chủ nhân đã duyệt hướng 1 (17:52, 12/12/2026).

- `huong-1-to-lich-bloc.png` — số dương rất lớn, thứ trên đầu như tờ lịch
  bloc, âm + can chi, viên thuốc hoàng đạo, dải giờ tốt đáy, triện đỏ son
  một điểm, nút ‹ › chuyển ngày. Đề xuất chính.
- `huong-2-am-lich-lam-chu.png` — ngày âm lớn nhất, pha trăng, tiến độ
  tháng âm, đếm ngược Tết.
- `huong-3-toi-gian-hien-dai.png` — ít chữ, 3 chip giờ tốt sắp tới, họa
  tiết mùa chìm, bản tối nâu ấm.
- `so-sanh-3-huong.png` — 3 hướng cạnh nhau.
- `ve_widget_moi.py` — script vẽ lại (PIL, phông Noto Serif/Sans).

Chủ nhân duyệt hướng 1 lúc 17:52 ngày 12/12/2026; đã code vào widget
thật trong chuyến APK 1.0.0-2008 (ảnh chụp ±30 ngày, nút ‹ › + Hôm nay,
sáng/tối theo hệ thống, phông Noto đóng gói API 26+). Còn chưa kiểm
trên realme 8 Pro thật: phông Noto trong RemoteViews, cập nhật qua nửa
đêm/ColorOS, cỡ dp thật của launcher.
