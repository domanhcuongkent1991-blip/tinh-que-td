# Bảng dữ liệu module Lịch — Tinh Quẻ (tra cứu trước khi code)

Ngày lập: 12/12/2026 (làn A). Theo lệnh chủ nhân 16:00: tra cứu đủ dữ liệu
trước, chưa code engine. Nền: `nghien-cuu-module-lich.md` cùng thư mục.
Mỗi bảng ghi nguồn đối chiếu, mức chắc chắn, điểm lệch nguồn và quy ước
đã chốt. Nội dung diễn giải nên/kiêng là **tự viết rút gọn** từ tinh thần
sách cổ hết bản quyền (*Khâm định Hiệp Kỷ Biện Phương Thư*, 1741; *Ngọc
Hạp Thông Thư*), không chép nguyên văn trang web.

## Quy ước đã chốt (không hỏi lại)

- Hoàng/hắc đạo theo **tháng âm** (khớp lịch phổ thông người dùng đối chiếu).
- Thần sát, 12 trực, Nguyệt Phá, Thiên/Nguyệt Đức theo **tháng tiết khí**
  như sách cổ (nghiên cứu §3). Hệ quả: quanh ngày giao tiết, trực/thần sát
  có thể lệch vài ngày so với lịch chỉ tính theo tháng âm — ghi rõ quy ước
  trong app.
- Phạm vi năm **1900–2100**, tuần bắt đầu **thứ Hai**.
- Lễ: nghỉ lễ chính thức + lễ truyền thống chính, tách nhãn "ngày lễ" /
  "ngày nghỉ".
- Can chi vạn niên là hệ chính (năm đổi Tết, tháng đổi mùng 1 âm); dòng phụ
  tứ trụ Lập Xuân khi khác.
- Xem ngày theo việc: đợt sau, không làm đợt này.
- Chấm ngày 3 mức "Nên cân nhắc / Bình thường / Nên tránh" kèm lý do,
  không điểm 0–100, kèm dòng "tham khảo".

## 1. Lịch âm Việt Nam

- Quy tắc: mùng 1 = ngày chứa Sóc (giao hội Mặt Trời–Mặt Trăng); tháng 11
  âm là tháng chứa Đông Chí; giữa hai tháng 11 liên tiếp có 13 tháng thì
  tháng đầu tiên **không chứa trung khí** là tháng nhuận, mang số tháng
  liền trước. Kinh tuyến 105°Đ, UTC+7 (thuật toán Hồ Ngọc Đức; app dùng
  gói `vnlunar` 1.2.0 BSD-3, đã ghi công).
- Khác lịch Trung Quốc (UTC+8) khi Sóc/Đông Chí rơi 23:00–24:00 giờ VN.
  Tết lệch: 1985 (VN 21/01, TQ 20/02 — lệch cả tháng), 2007 (17/02 vs
  18/02), 2030, 2053. Nguồn: nhatnguyet.org (đối chiếu 1900–2100, Tết khác
  ngày 10 năm), calendrical Vietnamese (Reingold & Dershowitz), nghiên cứu
  module Lịch §2.
- Lưu ý lịch sử: UTC+7 chính thức từ 1968 (miền Bắc; cả nước từ 1976).
  Hiển thị 1900–1967 là tính ngược theo UTC+7, **không phải** lịch chính
  thức đương thời — ghi chú trong app.
- Tháng nhuận gần đây: 2023 nhuận tháng 2 (22/3–19/4/2023), 2025 nhuận
  tháng 6 (25/7–22/8/2025), 2028 nhuận tháng 5. Nguồn: amlich.org,
  cattuongviet.com (bảng tính giờ Hà Nội). Trường hợp biên 2033–2034:
  có tháng không trung khí nhưng không phải tháng nhuận (chưa tới năm
  nhuận) — thuật toán phải theo quy tắc đếm tháng giữa hai tháng 11,
  không suy đơn giản "thiếu trung khí = nhuận".
- Mức chắc chắn: **cao**.

## 2. Can chi — hai hệ

Vòng 60 (Lục Thập Hoa Giáp), can Giáp=0…Quý=9, chi Tý=0…Hợi=11.

| Trụ | Hệ vạn niên (chính) | Hệ tứ trụ (dòng phụ) |
|---|---|---|
| Năm | (năm âm − 4) mod 60; đổi tại Tết | đổi tại giờ giao Lập Xuân |
| Tháng | chi cố định Giêng=Dần…Chạp=Sửu; can Ngũ Hổ Độn từ can năm âm; đổi mùng 1 âm; tháng nhuận mang can chi tháng chính cùng số | chi theo tiết (Dần từ Lập Xuân…); can Ngũ Hổ Độn từ can năm tứ trụ; đổi tại giao tiết |
| Ngày | (JDN + 49) mod 60, 0 = Giáp Tý; đổi 0:00 | giống hệ chính (không theo mốc 23:00 của Kỳ Môn) |
| Giờ | Ngũ Thử Độn từ can ngày (xem dưới) | giống hệ chính |

- Ngũ Hổ Độn (can tháng Dần theo can năm): Giáp/Kỷ→Bính Dần, Ất/Canh→Mậu
  Dần, Bính/Tân→Canh Dần, Đinh/Nhâm→Nhâm Dần, Mậu/Quý→Giáp Dần; các tháng
  sau tiến một can một chi. Công thức: can tháng Dần = (2×can năm + 2)
  mod 10. Nguồn: lyhocdongphuong.com, tuvixemtuong.net, thientue.vn —
  thống nhất.
- Ngũ Thử Độn (can giờ Tý theo can ngày): Giáp/Kỷ→Giáp Tý, Ất/Canh→Bính
  Tý, Bính/Tân→Mậu Tý, Đinh/Nhâm→Canh Tý, Mậu/Quý→Nhâm Tý.
- Giờ chi: Tý 23–1, Sửu 1–3, Dần 3–5, Mão 5–7, Thìn 7–9, Tỵ 9–11,
  Ngọ 11–13, Mùi 13–15, Thân 15–17, Dậu 17–19, Tuất 19–21, Hợi 21–23.
- Vector: 11/12/2026 = 3/11 âm Bính Ngọ, tháng Canh Tý, ngày Kỷ Mùi
  (thientue.vn). Năm 2027 Đinh Mùi: tháng Giêng Nhâm Dần…Chạp Quý Sửu
  (aihuyenhoc.com).
- Mức chắc chắn: **cao**. Điểm cần ghi rõ trong app: hai hệ chỉ khác nhau
  quanh Tết/Lập Xuân và quanh giao tiết; hiện dòng phụ chỉ khi khác.

## 3. Hoàng đạo / hắc đạo (theo tháng âm — đã chốt)

Vòng 12 thần cố định: Thanh Long, Minh Đường, Thiên Hình, Chu Tước,
Kim Quỹ, Kim Đường (Bảo Quang), Bạch Hổ, Ngọc Đường, Thiên Lao,
Huyền Vũ (Nguyên Vũ), Tư Mệnh, Câu Trận (Câu Trần). Hoàng đạo = thần
1, 2, 5, 6, 8, 11. Thanh Long khởi theo chi tháng âm, khẩu quyết:
"Dần Thân gia Tý, Mão Dậu Dần, Thìn Tuất tầm Thìn, Tỵ Hợi Ngọ,
Tý Ngọ lâm Thân, Sửu Mùi Tuất" (chi tháng → chi ngày Thanh Long).
Nguồn: lichvansu.com, thientue.vn, hocphongthuy.vn (dẫn Hiệp Kỷ quyển 7).

| Tháng âm | Thanh Long ở ngày | 6 chi hoàng đạo (kèm thần) | 6 chi hắc đạo |
|---|---|---|---|
| 1, 7 | Tý | Tý Thanh Long, Sửu Minh Đường, Thìn Kim Quỹ, Tỵ Kim Đường, Mùi Ngọc Đường, Tuất Tư Mệnh | Dần Thiên Hình, Mão Chu Tước, Ngọ Bạch Hổ, Thân Thiên Lao, Dậu Huyền Vũ, Hợi Câu Trận |
| 2, 8 | Dần | Dần Thanh Long, Mão Minh Đường, Ngọ Kim Quỹ, Mùi Kim Đường, Dậu Ngọc Đường, Tý Tư Mệnh | Thìn Thiên Hình, Tỵ Chu Tước, Thân Bạch Hổ, Tuất Thiên Lao, Hợi Huyền Vũ, Sửu Câu Trận |
| 3, 9 | Thìn | Thìn Thanh Long, Tỵ Minh Đường, Thân Kim Quỹ, Dậu Kim Đường, Hợi Ngọc Đường, Dần Tư Mệnh | Ngọ Thiên Hình, Mùi Chu Tước, Tuất Bạch Hổ, Tý Thiên Lao, Sửu Huyền Vũ, Mão Câu Trận |
| 4, 10 | Ngọ | Ngọ Thanh Long, Mùi Minh Đường, Tuất Kim Quỹ, Hợi Kim Đường, Sửu Ngọc Đường, Thìn Tư Mệnh | Thân Thiên Hình, Dậu Chu Tước, Tý Bạch Hổ, Dần Thiên Lao, Mão Huyền Vũ, Tỵ Câu Trận |
| 5, 11 | Thân | Thân Thanh Long, Dậu Minh Đường, Tý Kim Quỹ, Sửu Kim Đường, Mão Ngọc Đường, Ngọ Tư Mệnh | Tuất Thiên Hình, Hợi Chu Tước, Dần Bạch Hổ, Thìn Thiên Lao, Tỵ Huyền Vũ, Mùi Câu Trận |
| 6, 12 | Tuất | Tuất Thanh Long, Hợi Minh Đường, Dần Kim Quỹ, Mão Kim Đường, Tỵ Ngọc Đường, Thân Tư Mệnh | Tý Thiên Hình, Sửu Chu Tước, Thìn Bạch Hổ, Ngọ Thiên Lao, Mùi Huyền Vũ, Dậu Câu Trận |

- Lệch nguồn: (a) tên thần 6: Kim Đường / Bảo Quang / Thiên Đức (sách cổ
  ghi Thiên Đức — trùng tên sao Thiên Đức mục 8, dễ nhầm; đề xuất hiện
  "Kim Đường" + ghi chú tên khác); thần 10 Huyền Vũ/Nguyên Vũ; thần 12
  Câu Trận/Câu Trần. (b) Tháng tính: sách cổ + dataset nhatnguyet theo
  tháng tiết; lịch phổ thông Việt theo tháng âm — **đã chốt tháng âm**.
  (c) Ngọc Hạp bản cũ chỉ ghi 4 hoàng đạo chính (Thanh Long, Minh Đường,
  Kim Đường, Ngọc Đường) — không theo, dùng đủ 6 như lịch phổ thông.
- Vector: 11/12/2026 (3/11 âm, Kỷ Mùi) hắc đạo Câu Trận (thientue.vn,
  khớp bảng tháng 11); 06/12/2026 (28/10 âm, Giáp Dần) hắc đạo Thiên Lao
  (lichvansu.com, khớp bảng tháng 10).
- Mức chắc chắn: công thức **cao**; tên gọi thần **trung bình** (chọn một
  tên chính, ghi tên khác trong chi tiết).

## 4. Mười hai trực (theo tháng tiết)

Trực = (chi ngày − chi tháng tiết) mod 12: 0 Kiến, 1 Trừ, 2 Mãn, 3 Bình,
4 Định, 5 Chấp, 6 Phá, 7 Nguy, 8 Thành, 9 Thu, 10 Khai, 11 Bế.
Ngày Kiến = chi ngày trùng chi tháng tiết; Phá = xung chi tháng tiết
(= Nguyệt Phá, mục 7). Nguồn: lichtot.com, ngaydep.io (dẫn Hiệp Kỷ
quyển 10–11), aihuyenhoc.com — công thức thống nhất, đều tính theo tiết.

Diễn giải rút gọn tự viết (tinh thần chung các sách; chi tiết việc
nên/kiêng lệch nhau giữa các bản Ngọc Hạp và sách *Xem Ngày Tốt Xấu*,
chỉ ghi phần thống nhất tương đối):

| Trực | Nghĩa | Thường hợp | Thường kiêng |
|---|---|---|---|
| Kiến | dựng lên | xuất hành, gặp gỡ, khởi đầu nhỏ | động thổ, đào đất, mở kho |
| Trừ | trừ bỏ | dọn dẹp, chữa bệnh, giải trừ, xuất hành | ít kiêng riêng |
| Mãn | đầy đủ | cầu tài, nhập kho, khai trương, ký kết | nhậm chức, uống thuốc (một số bản) |
| Bình | bằng phẳng | việc thường, sửa chữa, bồi đắp | việc lớn cần bứt phá (một số bản xếp xấu) |
| Định | yên định | cưới hỏi, ký kết, hội họp, động thổ | kiện tụng, tranh chấp |
| Chấp | nắm giữ | khởi công, trồng trọt, chữa bệnh | khai trương, xuất hành xa |
| Phá | phá vỡ | phá dỡ, sửa chữa hư hại, chữa bệnh | hầu hết việc lớn (Nguyệt Phá) |
| Nguy | chênh vênh | việc nhỏ tại nhà | leo cao, đi sông nước, việc lớn |
| Thành | thành tựu | cưới hỏi, khai trương, xuất hành, ký kết | kiện tụng |
| Thu | thu về | thu hoạch, nhập kho, thu nợ | khởi công, xuất hành, an táng |
| Khai | mở ra | khai trương, nhập học, xuất hành, nhậm chức | an táng, động thổ (lệch bản) |
| Bế | đóng lại | xây tường, lấp hố, đắp đê | khai trương, việc cần mở ra |

- Lệch nguồn đáng kể ở Bình, Mãn, Khai (động thổ), Kiến (cưới hỏi):
  ngaydep.io chấm theo danh sách nên/kỵ Hiệp Kỷ quyển 11 cho từng việc;
  lichtot theo *Xem Ngày Tốt Xấu*. Đợt 1 chỉ hiện nghĩa + hợp/kiêng rút
  gọn kèm "tham khảo"; chấm theo việc để đợt sau.
- Vector: tháng Dần tiết 2027 (từ Lập Xuân 04/02/2027): 06/02 Bính Thìn
  trực Mãn, 07/02 Đinh Tỵ Bình, 08/02 Mậu Ngọ Định, 09/02 Kỷ Mùi Chấp
  (aihuyenhoc.com; khớp công thức (Thìn−Dần)=2 Mãn…).
- Mức chắc chắn: công thức **cao**; diễn giải **trung bình**.

## 5. Giờ hoàng đạo

Cùng vòng 12 thần, Thanh Long khởi theo **chi ngày** (cùng khẩu quyết
mục 3, thay chi tháng bằng chi ngày). 6 giờ tốt mỗi ngày:

| Ngày chi | Giờ hoàng đạo (chi + khung giờ + thần) |
|---|---|
| Tý, Ngọ | Tý 23–1 Kim Quỹ, Sửu 1–3 Kim Đường, Mão 5–7 Ngọc Đường, Ngọ 11–13 Tư Mệnh, Thân 15–17 Thanh Long, Dậu 17–19 Minh Đường |
| Sửu, Mùi | Dần 3–5 Kim Quỹ, Mão 5–7 Kim Đường, Tỵ 9–11 Ngọc Đường, Thân 15–17 Tư Mệnh, Tuất 19–21 Thanh Long, Hợi 21–23 Minh Đường |
| Dần, Thân | Tý 23–1 Thanh Long, Sửu 1–3 Minh Đường, Thìn 7–9 Kim Quỹ, Tỵ 9–11 Kim Đường, Mùi 13–15 Ngọc Đường, Tuất 19–21 Tư Mệnh |
| Mão, Dậu | Tý 23–1 Tư Mệnh, Dần 3–5 Thanh Long, Mão 5–7 Minh Đường, Ngọ 11–13 Kim Quỹ, Mùi 13–15 Kim Đường, Dậu 17–19 Ngọc Đường |
| Thìn, Tuất | Dần 3–5 Tư Mệnh, Thìn 7–9 Thanh Long, Tỵ 9–11 Minh Đường, Thân 15–17 Kim Quỹ, Dậu 17–19 Kim Đường, Hợi 21–23 Ngọc Đường |
| Tỵ, Hợi | Sửu 1–3 Ngọc Đường, Thìn 7–9 Tư Mệnh, Ngọ 11–13 Thanh Long, Mùi 13–15 Minh Đường, Tuất 19–21 Kim Quỹ, Hợi 21–23 Kim Đường |

Nguồn: ngaydep.io (lưới đầy đủ 12 thần, dẫn Hiệp Kỷ quyển 7), lichtot.com,
hocphongthuy.vn — ba nguồn khớp nhau. Lưu ý nghiên cứu trước: lichvannien.vn
từng sai giờ hoàng đạo, không lấy làm chuẩn. Vector: 29/10/2026 Bính Tý →
Tý, Sửu, Mão, Ngọ, Thân, Dậu (hocphongthuy.vn); 06/02/2027 Bính Thìn →
Dần, Thìn, Tỵ, Thân, Dậu, Hợi (ngaydep.io). Mức chắc chắn: **cao**.
Giờ Tý 23–1 thuộc ngày dương nào khi hiện "giờ đang chạy" là quyết giao
diện, ghi rõ trong app (đề xuất: 23:00–24:00 hiện giờ Tý của ngày kế
theo chi giờ, nhưng danh sách giờ tốt vẫn của ngày đang xem).

## 6. Hướng xuất hành

Tám hướng ứng bát quái hậu thiên: Bắc Khảm, Đông Bắc Cấn, Đông Chấn,
Đông Nam Tốn, Nam Ly, Tây Nam Khôn, Tây Đoài, Tây Bắc Càn.

### Hỷ thần (theo can ngày — có trong sách cổ)

Hiệp Kỷ quyển 7: Giáp/Kỷ Cấn (Đông Bắc) giờ Dần; Ất/Canh Càn (Tây Bắc)
giờ Tuất; Bính/Tân Khôn (Tây Nam) giờ Thân; Đinh/Nhâm Ly (Nam) giờ Ngọ;
Mậu/Quý Tốn (Đông Nam) giờ Thìn. Nguồn: ngaydep.io dẫn nguyên văn,
lichvansu.com khớp. Mức chắc chắn: **cao**. Sách dặn xét cùng thần sát
khác, không tự làm ngày tốt lên.

### Tài thần (bảng dân gian — không có trong Hiệp Kỷ)

| Can ngày | Giáp | Ất | Bính | Đinh | Mậu | Kỷ | Canh | Tân | Nhâm | Quý |
|---|---|---|---|---|---|---|---|---|---|---|
| Hướng | Đông Nam | Đông Nam | Đông | Đông | Bắc | Nam | Tây Nam | Tây Nam | Tây | Tây Bắc |

Nguồn: lichvansu.com + ngaydep.io (bảng Tết 2027) khớp bảng trên.
Lệch nguồn: tuvy.app ghi Kỷ→Bắc, Nhâm→Nam, Quý→Nam; tuvixemtuong.net
ghi Quý→Tây (và lưu ý Mậu có bản ghi Nam). Đề xuất: dùng bảng trên,
ghi nhãn "theo bảng dân gian phổ biến", mức chắc chắn **trung bình**.

### Hạc thần (hướng kiêng, vòng 60 ngày can chi)

Theo lichvansu.com, khớp mô tả Ngọc Hạp 1920 tại tuvixemtuong.net
(Kỷ Dậu ở Đông Bắc, đi thuận chiều kim đồng hồ, hướng góc 6 ngày,
hướng chính 5 ngày, 16 ngày "lên trời" không kỵ hướng):

| Ngày can chi (số vòng 60, Giáp Tý=0) | Hướng | Số ngày |
|---|---|---|
| Giáp Tý → Ất Sửu (0–1) | Đông Nam | 2 |
| Bính Dần → Canh Ngọ (2–6) | Nam | 5 |
| Tân Mùi → Bính Tý (7–12) | Tây Nam | 6 |
| Đinh Sửu → Tân Tỵ (13–17) | Tây | 5 |
| Nhâm Ngọ → Đinh Hợi (18–23) | Tây Bắc | 6 |
| Mậu Tý → Nhâm Thìn (24–28) | Bắc | 5 |
| Quý Tỵ → Mậu Thân (29–44) | lên trời, không kỵ | 16 |
| Kỷ Dậu → Giáp Dần (45–50) | Đông Bắc | 6 |
| Ất Mão → Kỷ Mùi (51–55) | Đông | 5 |
| Canh Thân → Quý Hợi (56–59) | Đông Nam | 4 |

**Điểm chưa chắc:** ngaydep.io (dẫn Hiệp Kỷ quyển 3) cho Tết 2027:
Bính Thìn–Kỷ Mùi Hạc thần ở Đông, Canh Thân–Ất Sửu ở Đông Nam — lệch
đoạn Bính Dần→Kỷ Mùi so với bảng trên (Nam/Tây Nam). Hai nguồn còn lại
khớp nhau và khớp cấu trúc 4×5 + 4×6 + 16 = 60. Đề xuất: dùng bảng
trên, nhưng **trước khi code phải đối chiếu thêm một lịch phổ thông**
(lichvannien/lichvansu trang ngày cụ thể) cho ngày Bính Thìn. Mức chắc
chắn: **trung bình**.

## 7. Ngày kỵ dân gian + Nguyệt Phá

| Loại | Quy tắc | Nhãn trong app |
|---|---|---|
| Tam Nương | ngày âm 3, 7, 13, 18, 22, 27 mọi tháng | dân gian kiêng việc lớn |
| Nguyệt Kỵ | ngày âm 5, 14, 23 mọi tháng | dân gian kiêng đi xa, khởi sự |
| Dương Công kỵ nhật | 13 ngày/năm âm: tháng 1 ngày 13, 2→11, 3→9, 4→7, 5→5, 6→3, 7→1 và 29, 8→27, 9→25, 10→23, 11→21, 12→19 | dân gian kiêng việc lớn |
| Nguyệt Phá | chi ngày xung chi **tháng tiết** (= trực Phá) | sách cổ xếp đại hung cho việc lớn |

Nguồn: thientue.vn, phongthuythuctam.com, tuvithientuong.vn (Tam Nương,
Nguyệt Kỵ, Dương Công thống nhất); nhatnguyet.org + cohocviet.vn
(Nguyệt Phá theo Hiệp Kỷ). Lệch nguồn: một nguồn (chucmungnammoi.com)
ghi Dương Công tháng 7 là mùng 8 và 30 — thiểu số, không theo; ghi nhận
để đối chiếu khi soát. Tháng nhuận: ngày kỵ theo số ngày âm áp cả tháng
nhuận hay chỉ tháng chính chưa có nguồn thống nhất — đề xuất áp theo số
ngày âm của tháng đang xét (kể cả nhuận) và ghi rõ; cần điều phối chốt
khi code. Vector: 01/12/2026 (23/10 âm) Dương Công + Nguyệt Kỵ;
29/12/2026 (21/11 âm) Dương Công (thientue.vn). Mức chắc chắn: Tam
Nương/Nguyệt Kỵ/Nguyệt Phá **cao**; Dương Công **trung bình–cao**.

## 8. Sao Thiên Đức / Nguyệt Đức (+ hợp) — theo tháng tiết

Xét can/chi ngày so với bảng theo chi tháng tiết. Nguồn: Hiệp Kỷ quyển 5
(qua thongthai.net, ngaydep.io), Lục Nhâm Đại Toàn (vugioi.com, nguyên
văn Hán), docungtamlinh.com.vn — khớp nhau trừ ô Khôn (dưới).

| Chi tháng tiết | Dần | Mão | Thìn | Tỵ | Ngọ | Mùi | Thân | Dậu | Tuất | Hợi | Tý | Sửu |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Thiên Đức | can Đinh | Khôn (chi Thân?) | can Nhâm | can Tân | chi Hợi | can Giáp | can Quý | chi Dần | can Bính | can Ất | chi Tỵ | can Canh |
| Thiên Đức hợp | Nhâm | Tỵ? | Đinh | Bính | Dần | Kỷ | Mậu | Hợi | Tân | Canh | Thân | Ất |
| Nguyệt Đức | Bính | Giáp | Nhâm | Canh | Bính | Giáp | Nhâm | Canh | Bính | Giáp | Nhâm | Canh |
| Nguyệt Đức hợp | Tân | Kỷ | Đinh | Ất | Tân | Kỷ | Đinh | Ất | Tân | Kỷ | Đinh | Ất |

- Nguyệt Đức theo tam hợp tháng: Dần/Ngọ/Tuất→Bính, Hợi/Mão/Mùi→Giáp,
  Thân/Tý/Thìn→Nhâm, Tỵ/Dậu/Sửu→Canh; hợp là can ngũ hợp tương ứng
  (Bính–Tân, Giáp–Kỷ, Nhâm–Đinh, Canh–Ất).
- Thiên Đức hợp: can ngũ hợp của Thiên Đức; ô chi lấy lục hợp chi
  (Hợi–Dần, Dần–Hợi, Tỵ–Thân).
- **Điểm chưa chắc:** tháng Mão Thiên Đức sách ghi "Khôn" (phương Tây
  Nam) chứ không phải can/chi; docungtamlinh diễn giải thành chi Thân.
  Đề xuất tạm: xét chi ngày Thân, hợp Tỵ, ghi chú chưa chắc; đối chiếu
  thêm lịch phổ thông trước khi code. Lưu ý sao chép Hán tự 己 (Kỷ) hay
  bị chép nhầm 巳 (Tỵ) trong Nguyệt Đức hợp (thongthai.net).
- Vector: tháng Dần tiết: Thiên Đức Đinh, hợp Nhâm, Nguyệt Đức Bính,
  hợp Tân (ngaydep.io); 03/11/2026 ngày Tân Tỵ, tháng Tuất tiết (Thiên
  Đức Bính, Nguyệt Đức Bính) nên là ngày Thiên Đức hợp + Nguyệt Đức hợp
  (thongthai.net).
- Mức chắc chắn: Nguyệt Đức + hợp **cao**; Thiên Đức **cao** trừ ô Khôn
  **trung bình**.

## 9. Tuổi xung / hợp ngày

Xét theo chi (con giáp) của tuổi so với chi ngày. Nguồn: tuvithientuong.vn,
ngaydep.io (dẫn Hiệp Kỷ quyển 6) — thống nhất tuyệt đối.

- Lục xung (tuổi xung ngày): Tý–Ngọ, Sửu–Mùi, Dần–Thân, Mão–Dậu,
  Thìn–Tuất, Tỵ–Hợi. Ngày xung tuổi hiện trong chi tiết ngày.
- Lục hợp: Tý–Sửu, Dần–Hợi, Mão–Tuất, Thìn–Dậu, Tỵ–Thân, Ngọ–Mùi.
- Tam hợp: Thân–Tý–Thìn (Thủy), Dần–Ngọ–Tuất (Hỏa), Tỵ–Dậu–Sửu (Kim),
  Hợi–Mão–Mùi (Mộc).
- Đợt 1 chỉ hiện "tuổi xung" (và hợp nếu giao diện cần); lọc theo tuổi
  người dùng để đợt sau. Mức chắc chắn: **cao**.

## 10. Ngày lễ

### Nghỉ lễ chính thức (Điều 112 Bộ luật Lao động 2019)

Tết Dương lịch 01/01 (1 ngày); Tết Âm lịch (5 ngày, ngày cụ thể do Thủ
tướng quyết hằng năm); Ngày Chiến thắng 30/04; Quốc tế Lao động 01/05;
Quốc khánh 02/09 + 1 ngày liền kề (do quyết định hằng năm); Giỗ Tổ Hùng
Vương 10/3 âm. Nguồn: thuvienphapluat.vn trích Điều 112. Quy ước app:
chỉ gắn nhãn ngày lễ cố định; **không tự suy ngày nghỉ bù/liền kề** vì
phụ thuộc thông báo từng năm — hiện "nghỉ theo thông báo hằng năm" cho
Tết Âm lịch và Quốc khánh. Trước 1975 các ngày này không áp dụng như
nay; phạm vi 1900–2100 hiện nhãn theo quy định hiện hành, ghi chú là
quy ước hiển thị.

### Truyền thống chính (âm lịch, không nghỉ)

| Ngày âm | Lễ |
|---|---|
| 23/12 | Ông Công ông Táo |
| Cuối tháng Chạp (29/30) | Tất niên / Giao thừa |
| 1/1 (mùng 1–3 hiện chính) | Tết Nguyên Đán |
| 10/1 | Vía Thần Tài |
| 15/1 | Rằm tháng Giêng / Nguyên Tiêu |
| 3/3 | Hàn Thực |
| 10/3 | Giỗ Tổ Hùng Vương (cũng là nghỉ lễ) |
| 15/4 | Phật Đản |
| 5/5 | Đoan Ngọ |
| 7/7 | Thất Tịch |
| 15/7 | Vu Lan / Rằm tháng Bảy |
| 15/8 | Trung Thu |
| 9/9 | Trùng Cửu |
| 15/10 | Hạ Nguyên |
| Rằm + mùng 1 hằng tháng | hiện dấu rằm/mùng một (không phải lễ riêng) |

Nguồn: phongthuybaodia.com, thientue.vn (danh sách lễ 2026), izumi.edu.vn
— khớp các mốc chính. Thanh Minh là tiết khí (tảo mộ) — hiện qua mục
tiết khí, không trùng nhãn lễ. Ngày kỷ niệm dương lịch (08/03, 20/10,
20/11, 22/12…) chưa chốt có hiện không — ngoài phạm vi "nghỉ chính thức
+ truyền thống chính", đề xuất không hiện đợt 1. Lễ trong tháng nhuận:
chỉ hiện ở tháng chính (vd Phật Đản tháng 4 nhuận không lặp) — đề xuất,
cần chốt khi code. Mức chắc chắn: **cao** cho danh sách trên.

## 11. Tiết khí

24 tiết, mỗi tiết cách nhau 15° kinh độ Mặt Trời; 12 "tiết" mở tháng chi,
12 trung khí giữa tháng (dùng định tháng nhuận). Giờ giao tính bằng
`ephemeris_lite` UTC+7 (Kỳ Môn đang dùng, wrapper `KyMonTietKhi`).

| Tiết | Kinh độ | Dương lịch thường | Tháng chi | Loại |
|---|---|---|---|---|
| Lập Xuân | 315° | 4–5/2 | Dần | tiết |
| Vũ Thủy | 330° | 18–19/2 | Dần | trung khí |
| Kinh Trập | 345° | 5–6/3 | Mão | tiết |
| Xuân Phân | 0° | 20–21/3 | Mão | trung khí |
| Thanh Minh | 15° | 4–5/4 | Thìn | tiết |
| Cốc Vũ | 30° | 20–21/4 | Thìn | trung khí |
| Lập Hạ | 45° | 5–6/5 | Tỵ | tiết |
| Tiểu Mãn | 60° | 21–22/5 | Tỵ | trung khí |
| Mang Chủng | 75° | 5–6/6 | Ngọ | tiết |
| Hạ Chí | 90° | 21–22/6 | Ngọ | trung khí |
| Tiểu Thử | 105° | 7–8/7 | Mùi | tiết |
| Đại Thử | 120° | 22–23/7 | Mùi | trung khí |
| Lập Thu | 135° | 7–8/8 | Thân | tiết |
| Xử Thử | 150° | 23–24/8 | Thân | trung khí |
| Bạch Lộ | 165° | 7–8/9 | Dậu | tiết |
| Thu Phân | 180° | 22–24/9 | Dậu | trung khí |
| Hàn Lộ | 195° | 8–9/10 | Tuất | tiết |
| Sương Giáng | 210° | 23–24/10 | Tuất | trung khí |
| Lập Đông | 225° | 7–8/11 | Hợi | tiết |
| Tiểu Tuyết | 240° | 22–23/11 | Hợi | trung khí |
| Đại Tuyết | 255° | 7–8/12 | Tý | tiết |
| Đông Chí | 270° | 21–22/12 | Tý | trung khí |
| Tiểu Hàn | 285° | 5–6/1 | Sửu | tiết |
| Đại Hàn | 300° | 20–21/1 | Sửu | trung khí |

Nguồn: vi.wikipedia.org/wiki/Tiết_khí, cohocviet.vn, nhatnguyet.org.
Vector: Lập Xuân 2027 giao 04/02/2027 khoảng 8:43 giờ VN
(aihuyenhoc.com); Thanh Minh 2026 ngày 05/04 (thientue.vn). Đếm ngược
Tết/tiết khí suy từ ngày dương của Tết (mùng 1 tháng Giêng) và giờ giao
tiết kế tiếp. Mức chắc chắn: **cao** (giờ giao phụ thuộc độ chính xác
`ephemeris_lite`, đối chiếu vector nhatnguyet CC BY 4.0 khi code).

## 12. Vector mẫu tổng hợp (để ghim test khi code)

| Ngày dương | Âm lịch | Can chi ngày | Kiểm gì | Nguồn |
|---|---|---|---|---|
| 21/01/1985 | 1/1 Ất Sửu | — | Tết VN lệch TQ (20/02) | nhatnguyet.org, calendrical |
| 17/02/2007 | 1/1 Đinh Hợi | — | Tết VN trước TQ 1 ngày | calendrical |
| 22/03/2023 | 1/2 nhuận Quý Mão | — | tháng nhuận bắt đầu | amlich.org |
| 25/07/2025 | 1/6 nhuận Ất Tỵ | — | tháng nhuận bắt đầu | amlich.org |
| 17/02/2026 | 1/1 Bính Ngọ | — | Tết 2026, tháng Canh Dần | thientue.vn |
| 29/10/2026 | — | Bính Tý | giờ hoàng đạo Tý/Sửu/Mão/Ngọ/Thân/Dậu | hocphongthuy.vn |
| 01/12/2026 | 23/10 Bính Ngọ | Kỷ Dậu | Dương Công + Nguyệt Kỵ | thientue.vn |
| 06/12/2026 | 28/10 | Giáp Dần | hắc đạo Thiên Lao (tháng 10 âm) | lichvansu.com |
| 11/12/2026 | 3/11 | Kỷ Mùi | hắc đạo Câu Trận; Tam Nương (mùng 3) | thientue.vn |
| 29/12/2026 | 21/11 | Đinh Sửu | Dương Công | thientue.vn |
| 06/02/2027 | 1/1 Đinh Mùi | Bính Thìn | trực Mãn (tháng Dần tiết); giờ tốt Dần/Thìn/Tỵ/Thân/Dậu/Hợi; Hỷ Tây Nam, Tài Đông | aihuyenhoc.com, ngaydep.io |
| 10/02/2027 | 5/1 | Canh Thân | trực Phá = Nguyệt Phá (tháng Dần) | ngaydep.io |

Biên phạm vi: 01/01/1900 và 31/12/2100 phải đổi âm được, không tràn;
ngoài phạm vi giao diện chặn chọn năm.

## 13. Điểm chưa chắc — cần chốt/đối chiếu trước hoặc khi code

1. **Hạc thần** đoạn Bính Dần→Kỷ Mùi lệch giữa ngaydep.io (Đông) và
   lichvansu/Ngọc Hạp 1920 (Nam/Tây Nam). Đề xuất bảng mục 6, đối chiếu
   thêm trang ngày lịch phổ thông.
2. **Thiên Đức tháng Mão** "Khôn": xét chi Thân hay phương vị? Đề xuất
   chi Thân, ghi chú.
3. **Tài thần** can Kỷ/Nhâm/Quý/Mậu lệch nguồn; đề xuất bảng mục 6 +
   nhãn dân gian.
4. **Tên thần hoàng đạo** thứ 6/10/12 (Kim Đường/Bảo Quang/Thiên Đức;
   Huyền Vũ/Nguyên Vũ; Câu Trận/Câu Trần): chọn một tên chính.
5. **Diễn giải trực** Bình/Mãn/Khai/Kiến lệch bản; đợt 1 rút gọn + tham
   khảo, không chấm theo việc.
6. **Ngày kỵ/lễ trong tháng nhuận**: áp theo số ngày âm cả tháng nhuận
   (kỵ) và chỉ tháng chính (lễ) — đề xuất, chưa có nguồn thống nhất.
7. **Giờ Tý 23–24h** thuộc ngày nào trên giao diện "giờ đang chạy".
8. **Ngày nghỉ bù** Tết/Quốc khánh: không tự suy, chờ thông báo hằng năm
   (cập nhật dữ liệu từng năm nếu muốn hiện).
9. Dương Công tháng 7: 1 & 29 (đa số) vs 8 & 30 (một nguồn) — theo đa số.

## Nguồn chính

Sách cổ hết bản quyền: *Khâm định Hiệp Kỷ Biện Phương Thư* (1741, qua
ngaydep.io/thongthai.net/nhatnguyet.org dẫn quyển 3, 5, 6, 7, 10, 11),
*Ngọc Hạp Thông Thư* (bản 1920 qua tuvixemtuong.net), *Lục Nhâm Đại
Toàn* (qua vugioi.com). Trang lịch Việt: lichvansu.com, thientue.vn,
lichtot.com, hocphongthuy.vn, aihuyenhoc.com, ngaydep.io, amlich.org,
tuvithientuong.vn, phongthuythuctam.com. Thuật toán âm lịch: Hồ Ngọc
Đức (qua nhatnguyet.org, calendrical). Pháp luật: Điều 112 Bộ luật Lao
động 2019 (qua thuvienphapluat.vn). Tiết khí: vi.wikipedia.org,
cohocviet.vn. Tra cứu 12/12/2026; URL cụ thể ghi trong báo cáo làn A.
