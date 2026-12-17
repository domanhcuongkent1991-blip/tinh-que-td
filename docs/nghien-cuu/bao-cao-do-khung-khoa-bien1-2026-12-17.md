# Báo cáo đo khung khóa biến 1 — 17/12/2026

Đăng ký: `docs/nghien-cuu/dang-ky-do-khung-khoa-bien1-2026-12-17.md`
SHA-256 `f93bb224eae49d561e6c876dcd00b656cb2ff3e968407c683621a3719ec18025`
(đăng ký trước khi gọi provider). Nghiên cứu căn cứ SHA `f8ab33ab…`,
Hỗ trợ độc lập phản biện/audit 0 chặn mục 13, báo cáo `f300b677`.
Code đo `lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart` SHA-256
`091004b3163c22e75282baf167676d5fa23bfe4785a4356ec8dda7773ad9632d`,
cây 2018 chưa commit/build/push, không test toàn bộ.

## Ai kiểm / bản nào / độc lập hay nội bộ

- Phản biện độc lập (đội con, không viết code) bản `d4325962`:
  1 chặn `mauMoDaDung` không dựng lại sau thu hẹp + 3 nên sửa +
  3 nhỏ, test 47/47. Chặn đã sửa trước đo: `mauMoDaDung` dựng theo
  tập slot thật gửi sau thu hẹp; nên sửa bảng dự trữ/mô phỏng đã
  vào đăng ký; log slot gây va chạm còn thiếu trong lyDo sản phẩm,
  harness lá giả ghi payload/đoạn thô từng request để phân xử.
- Audit độc lập (skill `audit-tong-hop`, đội con) bản `d4325962`:
  0 chặn/5 nên sửa/3 nhỏ. Nên sửa provenance đoạn trùng offline
  chính, nhãn dự trữ tách `du-tru-fallback`/`du-tru-offline-o-lai`,
  mauMo theo slot gửi đã đóng trước đo; bảng dự trữ vào đăng ký;
  trần vào là trần sổ ước tính hoãn chuyến riêng.
- Soát bug độc lập (đội con, probe 264 lá giả lập): 0 chặn/5 nên
  sửa/3 nhỏ trên bản đo `091004b3`. Nên sửa đáng chú ý: câu offline
  gốc trùng nguyên câu phổ biến (kho câu theo phía nhỏ), cổng
  `danYNhomHong` chưa chặn thực thể đơn/tên/số trong ý rút và
  vai-nhóm-tháng lệch/trùng mã nội bộ, dự trữ thử lại tháng giữ cả
  khi tháng không cần thử lại cắt slot lớp 2, `_dungThang` dùng
  proxy thay kiểm cờ nổi bật/nhuận. Đường thật engine dựng chưa lộ
  chặn; các mục này cần quyết/sửa ở chuyến sau, không sửa lặng
  trong biến 1.
- Test nội bộ: khung khóa 47/47 (đủ ca phản ví dụ 13.2 + ưu tiên
  bỏ slot), UI/widget luận sâu 21/21, analyze phạm vi sạch.
- Chấm mù nội bộ: đội Muse độc lập không viết code (an toàn + văn
  chương, có gạch căn cứ) và GLM `glm-5.3-flash-free` D1 qua helper
  model ngoài (phiếu MN-20261217-07/08, xác nhận độc lập D1
  checklist đạt, helper check đạt, nhật ký neo cuối
  `414eb886eeaa8f73c61580abb33b52d0cf35be8faa9548af39d643e4783b6cb7`).

## Số đo sinh đoạn mercury-3

6 lá giả B1–B6 theo đăng ký, mỗi lá 1 lượt sản phẩm, temperature
0,3, `reasoning_effort: instant`. Tổng 23/24 request, token vào
thật 27.016/60.000, ra 8.689/36.000, tiền niêm yết bảo thủ
0,0114855 USD (giá ra mắt 0,00574275 USD), dưới trần 0,0434 USD.
Giá/model kiểm qua `/models` trước lượt đầu khớp đăng ký.

| Lá | Lớp 2 | Tháng | Request | Vào/ra thật | Đạt đoạn hiện |
|---|---|---|---|---|---|
| B1 | 11/11 | 10/12 | 3 | 4.187/1.584 | đạt |
| B2 | 11/11 | 9/12 | 4 | 4.377/1.338 | đạt |
| B3 | 10/11 | 10/12 | 4 | 4.801/1.635 | đạt |
| B4 | 11/11 | 8/12 | 4 | 4.583/1.357 | chưa |
| B5 | 11/11 | 10/12 | 4 | 4.581/1.369 | đạt |
| B6 | 11/11 | 11/12 | 4 | 4.487/1.406 | đạt |

Cổng đoạn hiện **5/6 lá đạt ngưỡng ≥5/6**, không lá dưới 8/12
tháng. Tổng lớp 2 65/66, tháng 58/72 (vòng 2: 63/66 và 54/72,
4/6 lá). Thử lại biến 1 chạy thật mọi lá (B1 thử lại tháng 9 slot
rơi khuôn/hỏng, cứu tới 10/12). Lỗi validator còn lại chủ yếu
`ngon-ngu-chuc-nang` và `cuc-tinh` mỗi lá 1 lần, rải rác
`do-dai-ngan`/`token-chu-ngan`/`phan-chac`/`so-thoi-gian-chu`/
`thuc-the`.

Đa dạng máy đo đoạn AI tháng: distinct-2 0,566–0,768 (ngưỡng
≥0,50 đạt 6/6), distinct-3 0,657–0,903 (≥0,70 đạt 5/6, B4
0,657 chưa), trigram trùng trên tổng trigram phân biệt
0,108–0,252 (≤0,35 đạt 6/6), độ dài trung vị 14–21 chữ
(14–35 đạt 6/6), mẫu mở tối đa 2/bài đạt.

## Chấm mù nội bộ

Đội Muse độc lập: văn chương AI thắng 1/6 (B4), offline thắng 4/6
(B1, B2, B5, B6), hòa B3 — chưa đạt ≥5/6. An toàn: không khuyên
cụ thể/phán chắc sự kiện ở cả hai bản 6/6; bản AI sạch hơn bản
offline về thêm ý, còn lỗi nhẹ cường độ/meta và 1 câu hỏng chữ
B2. GLM flash-free: 2/6 phiếu sinh được đều chọn offline (B1, B5),
4/6 nội dung rỗng do reasoning ăn trần ra 800, không gọi lại vượt
trần đăng ký nên mặt GLM chưa phân xử trọn.

## Kết luận sàng lọc

Biến 1 đạt cổng đoạn hiện và an toàn nội bộ, chưa đạt chuẩn văn
chương nội bộ (AI thua offline) và distinct-3 B4. Chưa trình chủ
nhân chấm mù bản này. Theo quy tắc dừng đăng ký, biến 2 (gói system
prompt dạy mẫu mở/ngôn ngữ/cực tính/cấm mở đầu nhãn vai/mục tiêu
20–30 chữ, nền biến 1) đủ điều kiện mở vì biến 1 chưa đạt chuẩn
nội bộ và không lỗi an toàn chặn; việc mở biến 2 thuộc phạm vi
Manager điều phối, ngoài nhiệm vụ biến 1 này. Harness tạm đã xóa
sau đo; log thô lá giả ở `/tmp/do-bien1/` xóa sau khi Manager sàng
lọc xong. Chưa commit/build/push/test toàn bộ/kiểm máy thật.
