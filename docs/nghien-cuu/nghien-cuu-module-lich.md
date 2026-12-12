# Nghiên cứu + thiết kế module Lịch — Tinh Quẻ

Ngày nghiên cứu: 12/12/2026. Yêu cầu gốc của chủ nhân: lịch âm + lịch dương, widget màn hình chính, xem ngày tốt xấu, đặt lịch báo; cho phép đề xuất thêm chức năng. Chỉ nghiên cứu + thiết kế, chưa code. Theo quy trình v2: tra cứu nguồn ngoài trước khi đề xuất, phỏng vấn chốt quyết sau (mục 6).

## 1. Kết luận tổng thể

App đã có gần đủ nền: âm lịch Việt `vnlunar` (BSD-3, UTC+7, đổi hai chiều), tiết khí `ephemeris_lite` (MPL-2.0, Kỳ Môn đang dùng), can chi tứ trụ tự viết đã kiểm vector, `sqflite`, `go_router`, theme sẵn. Phần còn thiếu (hoàng/hắc đạo, 12 trực, giờ hoàng đạo, hướng xuất hành, tuổi xung, sao tốt/xấu giới hạn) tự suy được bằng công thức/bảng nhỏ tự viết từ sách cổ hết bản quyền (*Khâm định Hiệp Kỷ Biện Phương Thư*), không mua, không scrape dữ liệu trang web. Widget + lịch báo đề xuất viết Kotlin thuần trong app, không thêm gói ngoài: build offline giữ nguyên, không rủi ro giấy phép.

Điểm phải chốt trước khi code: quy ước tháng tính hoàng/hắc đạo (tháng âm hay tháng tiết) vì nguồn Việt đang lệch nhau thật quanh ngày giao tiết.

## 2. Dữ liệu lịch âm

- Thuật toán Hồ Ngọc Đức: mùng 1 = ngày chứa Sóc, Đông Chí vào tháng 11 âm, tháng nhuận là tháng đầu sau Đông Chí không chứa Trung khí, kinh tuyến 105°Đ (UTC+7). Khác lịch Trung Quốc (UTC+8) chỉ khi Sóc/Đông Chí rơi 23:00–24:00 giờ VN: Tết lệch 1985 (VN 21/01, TQ 20/02), 2007 (17/02 vs 18/02), 2030, 2053. Mức chắc chắn cao.
- Giữ `vnlunar` 1.2.0 (BSD-3, đã ghi công). Không chép mã gốc Hồ Ngọc Đức (chỉ cho dùng cá nhân phi thương mại, khóa app vĩnh viễn phi thương mại), không tự viết lại thuật toán, không chép `vncalendar` (không nêu giấy phép mã).
- Phạm vi hiển thị đề xuất 1900–2100, ghi rõ quy ước UTC+7 (trước 1968 không phải lịch chính thức đương thời).
- Can chi hai hệ phải tách bạch: lịch vạn niên (năm đổi Tết, tháng đổi mùng 1 âm, Giêng = Dần) là hệ chính của module Lịch; tứ trụ bát tự (năm đổi Lập Xuân, tháng đổi giao tiết, khớp Kỳ Môn/Tử Vi theo tuvivietnam.vn) hiện dòng phụ khi khác nhau. Ngày/giờ hai hệ giống nhau: ngày (JDN+49) mod 60, giờ Ngũ Thử Độn, tháng Ngũ Hổ Độn. Lịch vạn niên đổi ngày 0:00, không theo mốc 23:00 của Kỳ Môn.
- Tiết khí: gọi lại `KyMonTietKhi` (`ephemeris_lite`), thêm hàm tiết kế tiếp để đếm ngược. Đối chiếu vector mốc tiết khí nhatnguyet (CC BY 4.0) khi code.

## 3. Ngày tốt xấu

- Hoàng/hắc đạo: vòng 12 thần (Thanh Long…Câu Trần), hoàng đạo là thần 1, 2, 5, 6, 8, 11, Thanh Long khởi theo chi tháng. Thuần công thức. **Bất đồng nguồn:** sách cổ + dataset nhatnguyet tính theo tháng tiết; đa số trang lịch Việt phổ thông (lichvannien, lichvansu) tính theo tháng âm; khác nhau vài ngày quanh giao tiết, đôi khi đổi hoàng↔hắc. Đề xuất: tháng âm cho hoàng/hắc đạo (khớp lịch phổ thông người dùng đối chiếu), thần sát theo tháng tiết như sách cổ, ghi rõ quy ước trong app. Phương án còn lại: tháng tiết cho tất cả, nhất quán nội bộ với Kỳ Môn nhưng lệch lịch phổ thông ở biên.
- 12 trực: (chi ngày − chi tháng tiết) mod 12, thuần công thức, diễn giải nên/kiêng 12 mục tự viết.
- Giờ hoàng đạo: cùng vòng 12 thần khởi theo chi ngày, 6 giờ tốt, thống nhất cao. Lưu ý lichvannien.vn đã thấy sai giờ hoàng đạo, không lấy làm chuẩn giờ; vector kiểm tra: dataset giờ hoàng đạo nhatnguyet CC BY 4.0.
- Sao tốt/xấu đợt 1 giới hạn: Thiên Đức, Nguyệt Đức (+ hợp), Tam Nương (3, 7, 13, 18, 22, 27 âm), Nguyệt Kỵ (5, 14, 23 âm), Nguyệt Phá, Dương Công kỵ ghi nhãn "dân gian kiêng". Thần sát đầy đủ/28 tú để đợt sau, chi phí dữ liệu cao nhất.
- Hướng xuất hành: Hỷ thần theo can ngày (thống nhất cao), Tài thần bảng dân gian 10 dòng (lệch nguồn vài can, ghi rõ), Hạc thần vòng 60 ngày.
- Tuổi xung: lục xung theo chi, thống nhất tuyệt đối, ghi rõ xét theo chi.
- Chấm ngày: hiện 3 mức "Nên cân nhắc / Bình thường / Nên tránh" kèm danh sách lý do, không điểm 0–100 (chính xác giả), kèm dòng "tham khảo".

## 4. Widget màn hình chính

- Không dùng `home_widget`: gói vẫn bắt viết native, giấy phép chưa rõ (có nguồn ghi không có file LICENSE), kéo WorkManager/Glance chưa có trong kho offline local-maven.
- Tự viết `AppWidgetProvider` Kotlin thuần (~150–250 dòng + layout XML), đội đã có mẫu MethodChannel kho khóa API. Không tải thêm gì.
- Dữ liệu: Dart tính sẵn ảnh chụp 60–90 ngày ghi qua MethodChannel; widget đọc chọn đúng ngày; hết hạn hiện "Mở Tinh Quẻ để cập nhật" thay vì hiện sai. Cập nhật định kỳ 30 phút (tối thiểu hệ thống) + khi mở app + sau khởi động lại. Bấm widget mở chi tiết ngày hôm nay qua extra + `go_router` (MainActivity đã singleTop).
- Một provider, mặc định 4×2, kéo giãn được, layout theo kích thước: 2×2 rút gọn, 4×2 đầy đủ, 4×1 một dòng. Giới hạn RemoteViews: view cơ bản, không cuộn/animation, phông hệ thống + màu thương hiệu, bản nền tối.
- Độ khó trung bình, 1–2 buổi gồm kiểm realme 8 Pro (kéo giãn, nền tối, qua nửa đêm, khởi động lại, hai flavor prod/test).

## 5. Đặt lịch báo

- Đề xuất AlarmManager Kotlin thuần cùng module với widget (~300–500 dòng), `NotificationCompat` đã có trong kho offline. Phương án dự phòng `flutter_local_notifications` ghim 22.3.x (BSD-3, nhưng bản 23.x đòi compileSdk 37 chưa có; phải nạp thêm timezone/desugar/gson vào kho offline).
- Ngày âm (giỗ, rằm, mùng một): hệ điều hành không có lặp âm, tính trước bằng `vnlunar` đặt từng mốc dương, sẵn 2–3 năm, bổ sung khi mở app/sau boot. Quy ước tháng thiếu (giỗ 30 gặp tháng 29) và tháng nhuận phải chốt ở phỏng vấn.
- Quyền: `POST_NOTIFICATIONS` xin khi tạo nhắc đầu tiên. **Không cần exact alarm** cho nhắc ngày buổi sáng: dùng alarm không chính xác, tránh vòng quyền đặc biệt Android 14 và rủi ro Play của `USE_EXACT_ALARM` (không dùng). `RECEIVE_BOOT_COMPLETED` đặt lại mốc sau khởi động lại.
- Rủi ro thực tế lớn nhất: ColorOS/realme quản pin gắt, chặn tự khởi động/đóng băng nền, code không sửa được. App có màn "Để báo không bị trễ" hướng dẫn từng bước + nút mở cài đặt. Kiểm bắt buộc trên realme 8 Pro: qua đêm khóa màn hình, khởi động lại, tiết kiệm pin, buộc dừng.

## 6. Đề xuất thêm chức năng

| Chức năng | Lợi ích | Độ khó | Đề xuất |
|---|---|---|---|
| Giờ hoàng đạo hôm nay + giờ đang chạy | Xem nhanh mỗi sáng, hợp widget | Dễ | Đợt 1 |
| Can chi tứ trụ + nạp âm ngày | Đối chiếu Tử Vi/Kỳ Môn | Dễ | Đợt 1, ghi rõ mốc |
| Hướng xuất hành Hỷ/Tài/Hạc | Chuộng dịp Tết, đi xa | Dễ | Đợt 1 |
| Ngày kỵ dân gian | Kỳ vọng lịch vạn niên | Dễ | Đợt 1 |
| Ngày lễ VN + đếm ngược Tết | Lịch thiếu lễ là thiếu hẳn | Trung bình (nghỉ bù cập nhật từng năm) | Đợt 1 hiện lễ |
| Nhắc tiết khí + đếm ngược | Nối Kỳ Môn | Dễ | Đợt 1 hiện, báo đợt 2 mặc định tắt |
| Đổi ngày âm↔dương nhanh | Tra giỗ, sinh nhật âm | Dễ | Đợt 1 |
| Sự kiện/ghi chú/giỗ mẫu + đếm ngược | Lịch dùng hằng ngày | Trung bình | Đợt 2 |
| Sao lưu/khôi phục JSON | Đổi máy không mất giỗ | Dễ | Đợt 2 |
| Xem ngày tốt theo việc (cưới, khai trương, động thổ, nhập trạch, xuất hành, ký kết) | Lý do chính mở lịch vạn niên | Khó, dữ liệu cao | Đợt 4, hiện lý do |
| Lọc ngày tốt theo tuổi + hồ sơ người thân | Cá nhân hoá | Trung bình | Đợt 4 |
| Chia sẻ ảnh lịch ngày | Lan truyền tự nhiên | Trung bình | Đợt 5 |
| Xuất ICS 1 chiều | Hiện trong lịch máy/Google | Trung bình | Đợt 5 |
| Lịch năm/tra cứu nhanh, widget lớn, trang lịch bloc | Nhìn cả năm | Trung bình | Đợt 5 |
| Đồng bộ 2 chiều Google Calendar | Tiện lý thuyết | Rất khó, riêng tư/bảo trì | Không đề xuất |

## 7. Thiết kế tổng thể

- Điều hướng: thanh dưới giữ 5 tab (320dp không chứa nổi 6 tab), Lịch thay Lịch sử, Lịch sử thành biểu tượng góc phải thanh tiêu đề. Thứ tự đề xuất Lịch | Kinh Dịch | Tarot | Tử Vi | Kỳ Môn. Route `/lich`, `/lich/ngay/:yyyy-MM-dd`, `/lich/bao`. Code `lib/lich/{logic,model,data,pages,widgets}`, DB riêng `lich.db`.
- Màn tháng: lưới 7 cột tuần bắt đầu thứ Hai, ô chỉ chứa số dương to + số âm nhỏ (mùng 1 hiện "1/11") + hàng dấu ● hoàng đạo/○ hắc đạo/▲ sự kiện/★ lễ; thẻ tóm tắt ngày chọn dưới lưới; nút Hôm nay, đổi ngày âm↔dương. Kiểm 320dp + cỡ chữ 1,3×: ô ~43dp, số xếp dọc vừa, không dựa màu đơn độc.
- Chi tiết ngày: số dương rất to, âm lịch + can chi + trực, chip hoàng/hắc đạo ghi chữ, việc nên/tránh, giờ hoàng đạo (giờ đang chạy tô đậm), tuổi xung + hướng, tứ trụ, tiết khí + đếm ngược, ngày kỵ/lễ khi có, sự kiện/ghi chú, nút nối "Gieo quẻ ngày này"/"Lập bàn Kỳ Môn giờ này".
- Đặt báo: danh sách sắp tới + đếm ngược, form loại một lần/hằng năm dương/hằng năm âm/hằng tháng âm/dương, giờ báo, nhắc trước, hiện cả âm+dương đối chiếu.
- Widget: 4×2 (thứ, ngày dương/âm, can chi, hoàng/hắc, giờ tốt, sự kiện tới), 2×2 rút gọn; bấm mở chi tiết hôm nay.

## 8. Chia đợt + ước lượng

1 buổi ≈ nửa ngày gồm code + test làn; mỗi đợt cộng soát bug độc lập + test điện thoại thật.

| Đợt | Nội dung | Ước lượng |
|---|---|---|
| 0 | Chốt chuẩn + vector đối chiếu + mẫu duyệt trước code | 2–3 buổi |
| 1 | Engine lịch + màn tháng + chi tiết ngày + tab Lịch | 6–8 buổi |
| 2 | Sự kiện/ghi chú/giỗ + đặt báo + hướng dẫn ColorOS + sao lưu JSON | 5–7 buổi |
| 3 | Widget 4×2 + 2×2 Kotlin thuần | 4–6 buổi |
| 4 | Xem ngày tốt theo việc + lọc tuổi + sao rút gọn | 6–9 buổi |
| 5 | Chia sẻ ảnh, ICS, lịch năm, widget lớn | 3–4 buổi |

Đợt 0–3 trọn yêu cầu gốc, khoảng 17–24 buổi. Đợt 4 giá trị khác biệt lớn nhất nhưng rủi ro dữ liệu cao nhất, để sau khi lõi ổn định.

## 9. Câu hỏi phỏng vấn chốt quyết (kèm đề xuất)

1. Lịch thay Lịch sử ở thanh dưới, mở app vào tab nào? Đề xuất: Lịch thay Lịch sử, thứ tự Lịch | Kinh Dịch | Tarot | Tử Vi | Kỳ Môn, mở app vào Lịch.
2. Hoàng/hắc đạo theo tháng âm hay tháng tiết, đối chiếu trang lịch nào? Đề xuất: tháng âm khớp lịch phổ thông, ghi rõ quy ước; chủ nhân nêu trang tin dùng để làm vector.
3. Phạm vi năm? Đề xuất 1900–2100.
4. Widget kích thước nào trước? Đề xuất 4×2 + 2×2 cùng đợt.
5. Báo lặp âm tháng thiếu/nhuận? Đề xuất: giỗ 30 gặp tháng 29 báo ngày 29; nhuận chỉ tháng thường, có tùy chọn cả hai.
6. Xem ngày tốt theo việc làm ngay đợt 1? Đề xuất: không, đợt 4.
7. Việc nào vào xem ngày tốt trước? Đề xuất 6 việc: cưới hỏi, khai trương, động thổ, nhập trạch, xuất hành, ký kết.
8. Tuần bắt đầu thứ Hai hay Chủ nhật? Đề xuất thứ Hai, CN đỏ cuối cột.
9. Ngày lễ hiện tới mức nào? Đề xuất nghỉ lễ chính thức + lễ truyền thống chính, tách nhãn ngày lễ/ngày nghỉ.
10. Báo tiết khí/rằm/mùng một/giờ hoàng đạo bật sẵn? Đề xuất tắt sẵn, tự bật từng loại.
11. Giờ báo mặc định + nhắc trước bao lâu? Đề xuất 7:00, nhắc trước 1 ngày cho giỗ, đúng ngày cho rằm/mùng một.
12. Tứ trụ hiện cả hai hệ? Đề xuất hiện chính hệ vạn niên, dòng phụ tứ trụ khi khác, ghi rõ mốc.

## Nguồn chính

Thuật toán Hồ Ngọc Đức (bản lưu academia.edu), hieu.asia lịch âm dương, calendrical Vietnamese calendar (Tết lệch VN/TQ), lichvansu.com (hoàng/hắc đạo, hướng xuất hành, nguyên tắc chọn ngày), hocphongthuy.vn (12 trực), lichtot.com (giờ hoàng đạo), nhatnguyet.org (Thiên/M Nguyệt Đức, Nguyệt Kỵ/Dương Công), dataset nhatnguyet CC BY 4.0, pub.dev home_widget/flutter_local_notifications, Android Developers (app widgets, exact alarm Android 14), Play Console Help (USE_EXACT_ALARM), dontkillmyapp (ColorOS/realme). Mức chắc chắn: thuật toán âm lịch, can chi, tiết khí, giờ hoàng đạo, trực, xung — cao; quy ước tháng hoàng/hắc, Tài thần, thần sát mở rộng — trung bình, phải ghi rõ nguồn trong app.
