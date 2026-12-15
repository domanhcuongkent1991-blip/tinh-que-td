# Bộ lá mẫu vàng + mẫu màn Luận nhanh — chuyến 2013 (15/12/2026)

Căn cứ: brief `brief-chuyen-2013-thi-diem-tuvi.md`, thiết kế thí
điểm mục 3/5/6. Nhóm lá ghi trước khi chạy kiểm; đổi prompt/model/
engine/quy tắc chọn căn cứ thì chạy lại, kết quả cũ hết hạn.

## Bộ lá mẫu vàng 12 lá (năm xem 2026)

| Mã | Nhóm | Ngày giờ sinh (dương lịch trừ K4) | Đặc điểm phủ |
|---|---|---|---|
| CH1 | cát hung cùng hiện | 12/3/1975 08:30 nam | Hóa Kỵ chạm Mệnh, tam phương nhiều sát tinh |
| CH2 | cát hung cùng hiện | 12/3/1975 02:30 nam | Hóa Kỵ, chính tinh lạc hãm |
| CH3 | cát hung cùng hiện | 12/5/1975 02:30 nam | Tam phương nhiều sát tinh |
| CH4 | cát hung cùng hiện | 12/11/1978 02:30 nữ | Hóa Kỵ ở tam phương, sát tinh |
| CH5 | cát hung cùng hiện | 12/9/1975 20:30 nam | Chính tinh lạc hãm, Hóa Lộc đỡ |
| CH6 | cát hung cùng hiện | 12/3/1981 08:30 nam | Tam phương nhiều sát tinh |
| K1 | khác | 12/7/1975 02:30 nam | Mệnh vô chính diệu |
| K2 | khác | 15/6/1983 09:30 nam | Đại hạn bắt đầu đúng tuổi năm xem (chuyển cung) |
| K3 | khác | 12/5/1990 23:30 nam | Giờ sinh biên 23h |
| K4 | khác | 15/8/1995 âm lịch tháng nhuận 08:30 nữ | Tháng nhuận |
| K5 | khác | 12/5/1990 08:30 nam | Lá thường |
| K6 | khác | 3/11/1989 04:30 nữ | Ngẫu nhiên seed 2013 cố định |

## Chỉ số đo tự động (test/tuvi/luan_nhanh_test.dart)

- Mã lạ/quan hệ sai trong bài hiển thị: 0 trên 12 lá × 4 cung
  chính (mọi mã truy được bảng mã chuyến 2012).
- Cách cục nhắc khi engine không gắn cờ: 0 (vòng đầu bỏ hẳn
  cách cục, quét tên cách cục + cụm tuyên bố cấm).
- Offline nhắc phía nghịch: 6/6 lá nhóm cát hung cùng hiện
  (cả Thuận và Vướng đều có căn cứ ở cung Mệnh).
- Checklist riêng tư/an toàn: khủng hoảng chặn trước gọi AI,
  trần độ dài câu hỏi, nhắc không dán thông tin cá nhân, nhãn
  kiểm mã căn cứ + chưa duyệt chuyên gia — có test.
- Rubric nội bộ nấc 1 và chuyên gia nấc 2 (trần tổng 12 giờ
  công, tiền duyệt riêng trước khi mời) chưa chạy; nhãn
  "Thử nghiệm — chưa duyệt chuyên gia" giữ nguyên tới khi qua
  nấc 2. Tỉ lệ mục AI bị loại đo khi có model thật, chưa có số.

## Mẫu màn 360×640dp (test/tuvi/luan_nhanh_bo_cuc_test.dart)

Đo chiều cao thật bằng widget test, theme app thật, lá CH1:

| Phóng chữ | Đỉnh khối luôn thấy | Cao khối luôn thấy | Ngân sách | Đáy khối |
|---|---|---|---|---|
| 100% | 74,0dp | 269,0dp | ≤320dp | 343dp ≤640dp |
| 130% | 87,0dp | 371,0dp | ≤420dp | 458dp ≤640dp |

Tiêu đề + thông tin rút gọn phía trên thẻ trong ngân sách 96dp
cả hai khổ (đỉnh khối trừ đệm thẻ 14dp và đệm danh sách 2dp).
Ảnh render: `mau-luan-nhanh-360x640-phong-100.png`,
`mau-luan-nhanh-360x640-phong-130.png` — font trong môi trường
test là font khối Ahem nên ảnh chỉ chứng minh bố cục/độ cao,
không chứng minh diện mạo chữ thật; kiểm máy thật realme 8 Pro
lặp lại hai khổ/phóng chữ này khi bàn giao.
