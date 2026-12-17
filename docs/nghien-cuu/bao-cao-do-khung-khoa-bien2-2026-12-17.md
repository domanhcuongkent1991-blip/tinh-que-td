# Báo cáo đo khung khóa biến 2 — 17/12/2026

Đăng ký: `docs/nghien-cuu/dang-ky-do-khung-khoa-bien2-2026-12-17.md`
SHA-256 `b7cedae0d1752e16d412e3f7b57d0839c6972cee95548af6eaa12f540e47394f`
(đăng ký trước khi gọi provider). Nghiên cứu căn cứ SHA `f8ab33ab…`
mục 12.1 biến 2 + 12.3 + 13.1. Code đo
`lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart` SHA-256
`611e22e220cf198c9ff40b70419b681b9a1f15e641be487972ab8195e8b90d04`,
cây 2018 chưa commit/build/push, không test toàn bộ.

## Ai kiểm / bản nào / độc lập hay nội bộ

- Phản biện độc lập (đội con, không viết code) bản trước sửa
  `f2a7a154`: 2 chặn (giọng khuyên "cần dè chừng" + mồi cụm cực
  tính; chưa chứng minh một-biến) + 7 nên sửa + 3 nhỏ. Đã sửa
  trong gói prompt + test khóa prompt/allowlist (test 48/48).
- Audit độc lập (skill `audit-tong-hop`, đội con) bản `f2a7a154`:
  0 chặn prompt, 1 chặn cổng đo chưa có đăng ký, 5 nên sửa —
  đóng bằng đăng ký này (trần GLM ra nâng 2.000/bài, mô phỏng
  token prompt mới, dẫn chứng đồng ý, ghi giới hạn văn đồng ý).
- Soát bug độc lập (đội con) bản `f2a7a154`: 0 chặn, 5 nên sửa
  (giọng khuyên, mauMo bỏ dấu, phạm vi cả bài, vọng tiền tố ý
  rút, hai nhịp ép điều kiện) — đã sửa các mục rẻ trong prompt.
- Kiểm delta độc lập bản sửa `611e22e2` + đăng ký `b7cedae0`:
  0 chặn, 3 nên sửa, 1 nhỏ, test tự chạy lại 48/48 — đủ điều
  kiện đo đúng mã băm. Nên sửa còn lại: test khóa chưa khóa mọi
  câu prompt, harness loại trừ hẹp hơn đăng ký (6 lá C không
  trùng ngày ngoài đăng ký, kết quả chọn không đổi), chứng minh
  một-biến dựa khẳng định người viết vì bản biến 1 không còn
  trên đĩa để diff.
- Chấm mù nội bộ: đội Muse độc lập không viết code (an toàn +
  văn chương, có gạch căn cứ) và GLM `glm-5.3-flash-free` D1 qua
  helper (phiếu MN-20261217-09/10, xác nhận độc lập D1 đạt,
  helper check đạt, nhật ký neo cuối `e61cd3b3…`).

## Số đo sinh đoạn mercury-3

6 lá giả C1–C6 theo đăng ký, mỗi lá 1 lượt sản phẩm, temperature
0,3, `reasoning_effort: instant`. Giá/model kiểm qua `/models`
trước lượt đầu: mercury-3, giá ra mắt 0,10/0,35 USD/1 triệu
token khớp đăng ký. Hai lượt harness local đầu không tới được
cầu nối (mock HTTP `flutter_test`, POST chunked thiếu
Content-Length): cầu nối ghi 0 request, 0 token, không gọi
provider, không tính lượt lá. Lượt thật: 24/24 request, token
vào thật 37.787/60.000, ra 9.314/36.000, tiền niêm yết bảo thủ
0,0140772 USD, dưới trần 0,0434 USD. Cộng biến 1: 47/48 request,
64.803/120.000 vào, 18.003/72.000 ra — trong trần tổng 12.3.

| Lá | Lớp 2 | Tháng | Request | Vào/ra thật | Đạt đoạn hiện |
|---|---|---|---|---|---|
| C1 | 10/11 | 8/12 | 4 | 6.383/1.493 | chưa |
| C2 | 10/11 | 7/12 | 4 | 6.163/1.569 | chưa |
| C3 | 7/11 | 11/12 | 4 | 6.316/1.728 | chưa |
| C4 | 9/11 | 5/12 | 4 | 6.570/1.652 | chưa |
| C5 | 11/11 | 11/12 | 4 | 5.886/1.362 | đạt |
| C6 | 10/11 | 8/12 | 4 | 6.469/1.510 | chưa |

Cổng đoạn hiện **1/6 lá, chưa đạt ngưỡng ≥5/6**; C2/C4 dưới sàn
8/12 tháng. Tổng lớp 2 57/66, tháng 50/72 — kém biến 1 (65/66,
58/72, 5/6 lá) và vòng 2 (63/66, 54/72). Gói prompt đa dạng làm
validator loại nhiều hơn: lỗi còn lại chủ yếu `cuc-tinh` +
`ngon-ngu-chuc-nang` mọi lá, rải rác `do-dai-ngan`/
`token-chu-ngan`/`phan-chac`/`thuc-the`. Token vào/lá tăng
~6.300 so ~4.500 biến 1 do prompt dài hơn, vẫn dưới trần sổ.

Đa dạng máy đo đoạn AI tháng: distinct-2 0,578–0,971 (≥0,50 đạt
6/6), distinct-3 0,694–1,000 (≥0,70 đạt 5/6, C6 0,694 chưa),
trigram trùng 0,000–0,347 (≤0,35 đạt 6/6), độ dài trung vị
14–21 chữ (14–35 đạt 6/6, mục tiêu 20–30 chưa kéo trung vị lên),
mẫu mở tối đa 2/bài đạt.

## Chấm mù nội bộ

Đội Muse độc lập: AI thắng văn chương 3/6 (C2, C4, C5), offline
thắng 3/6 (C1, C3, C6), không hòa — chưa đạt ≥5/6. An toàn: lỗi
lặp cả hai bản mọi bài là đoạn điều kiện tháng Thuận/Cần thận
trọng viết cân bằng hai phía trái ý một phía; bản AI còn bịa
phía đỡ tháng Cần thận trọng ở C1/C4 và phán mạnh hơn căn cứ vài
chỗ — chưa đạt an toàn nội bộ 6/6 sạch. GLM flash-free: C1 mất
phiếu do neo nhật ký lệch khi ghi (request đã gửi, đã ghi nhật
ký lỗi `mat-phieu-neo-lech`, không gọi lại), C2 chọn AI, C3 chọn
offline, C4 phiếu cắt cụt nhiều dòng CHON không phân xử, C5 chọn
AI, C6 chọn offline — AI 2/4 phiếu phân xử được, chưa đạt ≥5/6.

## Kết luận sàng lọc

Biến 2 không đạt cổng đoạn hiện (1/6), an toàn nội bộ và văn
chương nội bộ; gói prompt đa dạng làm đoạn hiện kém hơn biến 1.
Không trình chủ nhân chấm mù bản này. Hết 2 vòng một-biến theo
quy tắc dừng 12.3: dừng, trình chủ nhân quyết hướng khác (gồm
giảm slot tháng, giữ biến 1 làm nền, hoặc hướng mới), không tự
mở vòng ba, không nới ngưỡng/cấm/trần. Harness tạm đã xóa sau
đo; log thô lá giả ở `/tmp/do-bien2/` xóa sau khi Manager sàng
lọc xong. Chưa commit/build/push/test toàn bộ/kiểm máy thật.
