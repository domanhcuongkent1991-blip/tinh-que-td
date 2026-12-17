# Đăng ký đo khung khóa biến 1 — 17/12/2026 (đăng ký trước khi gọi provider)

Căn cứ: nghiên cứu đoạn tháng 54/72
`~/workspace/your_files/ai-luan-sau/nghien-cuu-doan-thang-54-72-2026-12-17.md`
SHA-256 `f8ab33ab414089b49a1eabf356620a0690369baaf2a04f88ecff9d1fb9c3a76a`,
Hỗ trợ độc lập phản biện/audit 0 chặn mục 13, báo cáo `f300b677`.
Biến 1 đúng mục 12.1 + thuật toán gộp 13.1 + ca phản ví dụ 13.2.
Không đổi system prompt, cấu trúc/trường payload, ngưỡng đoạn hiện,
validator, quota mẫu mở, temperature 0,3, model, trần 10.000 vào +
6.000 ra = 16.000 token/lượt, tối đa 4 HTTP thật/lượt, thứ tự thử
lại lớp 2 trước tháng, ngữ nghĩa `mauMoDaDung` là mẫu mở đoạn đang
hiện chỉ dẫn "tránh" (dựng theo tập slot thật gửi sau thu hẹp —
offline slot bị thu hẹp ở lại bài cuối nên mẫu của nó vẫn báo).
Đoạn thử lại/chính trùng chuẩn hóa offline chính khung được nhận
vào bài theo ca 13.2-4 nhưng không tính đoạn AI hiện (provenance).
Nhãn từ chối dự trữ tách hai: `du-tru-fallback` khi đoạn vừa bài
cuối (offline dự trữ gây va chạm đã rời bài), `du-tru-offline-o-lai`
khi offline dự trữ ở lại bài cuối.

Mã băm code đo: `lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart`
SHA-256 `091004b3163c22e75282baf167676d5fa23bfe4785a4356ec8dda7773ad9632d`;
test `test/tuvi/luan_sau/khung_khoa_test.dart` 47/47 đạt (gồm đủ ca
13.2), widget/UI 21/21, analyze phạm vi sạch. Audit độc lập bản
trước sửa hẹp `d4325962` 0 chặn/5 nên sửa/3 nhỏ; nên sửa 1
(provenance), 2 (nhãn dự trữ), 3 (mauMo theo slot gửi) đã đóng
trước đo; 4 đóng bằng bảng dự trữ/mô phỏng dưới; 5 (trần vào là
trần sổ ước tính) hoãn chuyến riêng, ghi giới hạn.

## Đồng ý hiện hành bao phủ biến 1 (không bump khóa)

Payload không thêm/bớt/đổi trường nên khóa đồng ý v2 giữ nguyên.
Văn bản đồng ý hiện hành (`DongYKhungKhoa.vanBanDongY`) nói: "Mỗi
yêu cầu gửi: phiên bản định dạng, nhóm…, mã khung trung tính,
loại/phía/vai cấu trúc của khung, ý chính rút đã gỡ tên sao/cung/
hóa, trần chữ đoạn nối, và khi thử lại còn gửi mẫu mở đầu đã dùng
của các đoạn đang hiện… tối đa 4 yêu cầu, 10.000 token gửi đi và
6.000 token trả lời mỗi lần bấm." Thử lại slot rơi khuôn dùng đúng
trường/trần này, không trường mới — bao phủ, không hỏi lại.

## Lá giả B1–B6

Hạt giống `KHUNG-KHOA-bien1-2026-12-17`, SHA-256
`6d566a0bf8b086afc9980782cad908ba62d232720c5cd944cffb41ddf5dcbdb9`,
x0 = 15 hex đầu = 492412574861297770. LCG
`x=(6364136223846793005*x+1442695040888963407) mod 2^64`, `r=x>>11`,
ánh xạ `min+(r×khoảng)~/2^53`; rút năm 1950–2010, tháng 1–12, ngày
1–31, giờ 0–23, giới 0=nam/1=nữ; phút 0, dương lịch, năm xem 2026,
mốc dựng bài 17/12/2026. Thứ tự kiểm: ngày không tồn tại → trùng
ngày loại trừ/đã nhận → 12 khung lớp 2 gồm 11 slot AI + gợi ý, 12
slot tháng, đúng 4 tháng nổi bật, `loiKiem` rỗng. Loại trừ theo
ngày: lá vàng CH/K, G1–G3, M1–M6, N1–N6, K1–K6 vòng khung khóa 1
(tái lập LCG hạt giống vòng 1), L1–L6 vòng 2.

Kết quả chọn: 6 ứng viên đầu đều đạt, 0 loại ngày/trùng/tiêu chí.

| Lá | Ngày sinh giả | Giờ | Giới |
|---|---|---|---|
| B1 | 09/06/2004 | 10 | nữ |
| B2 | 28/06/1951 | 0 | nữ |
| B3 | 29/07/1962 | 19 | nữ |
| B4 | 21/11/2007 | 21 | nữ |
| B5 | 07/09/1969 | 0 | nam |
| B6 | 04/11/1953 | 8 | nữ |

Mỗi lá đúng 1 lượt `KhungKhoaAiService` sản phẩm trên cây 2018 sau
sửa biến 1. Chỉ lá giả; payload allowlist; không dữ liệu chủ nhân,
lá chấm, kho CC BY-NC.

## Bảng dự trữ token 4 bước + mô phỏng xấu nhất

Cấp ra `congThucCapRa(n, tranChu)=n×(tranChu×22~/10+30)+300`:
lớp 2 11 slot = 1.719, tháng 12 slot = 1.584. Sàn `300+90n`:
12 slot = 1.380.

| Bước | Dự trữ vào | Dự trữ ra |
|---|---|---|
| 1 lớp 2 chính | 2.600 | 1.680 (1.080+600) |
| 2 tháng chính | 800 | 600 |
| 3 thử lại lớp 2 | 800 | 600 |
| 4 thử lại tháng | 0 | 0 |

Mô phỏng xấu nhất usage = trần cấp: bước 1 cấp 1.719, bước 2 cấp
1.584, bước 3 tối đa 1.719, còn cho bước 4 tối đa
6.000−1.719−1.584−1.719 = 978 token ra; sàn 12 slot tháng 1.380 >
978 nên thu hẹp còn tối đa 7 slot tháng thử lại (300+90×7=930 ≤
978), ưu tiên hạng 1 rơi khuôn giữ trước hạng 2, trong hạng luân
phiên tháng cuối→đầu/vai điều kiện→khuynh hướng→sự kiện. Thu hẹp
cứu được trong trần 16.000; dự trữ bước 3 (600) dưới sàn tháng
thử lại tối đa (1.380) là giới hạn ghi rõ: usage thật vòng 2 thấp
hơn cấp nhiều (ra 8.203/36.000 toàn vòng) nên mô phỏng xấu nhất
không phải kỳ vọng; không đổi dự trữ trong biến 1 (đổi là biến
khác).

## Trần vòng, model, tiền

Model ghim `mercury-3` qua connector `custom.inceptionlabs`,
temperature 0,3, `reasoning_effort: instant`, không redirect mang
khóa, khóa do connector giữ không ghi log. Kiểm giá/model qua
`/models` + `/chat/completions/models` trước lượt đầu; giá niêm yết
bảo thủ 0,20 USD/1 triệu vào + 0,70 USD/1 triệu ra. Trần vòng sinh
đoạn: tối đa 24 request, token vào thật/sổ ≤ 60.000, ra ≤ 36.000,
tiền bảo thủ gồm biên 70.000/42.000 = 0,0434 USD. Cầu nối localhost
kiểm trần trước attempt (ước vào ký tự/1,9 + cấp ra + tiền dự
kiến), ghi bền JSONL từng attempt flush+fsync, harness ghi bền JSON
từng lá ngay sau lượt bằng file tạm đổi tên nguyên tử. Mọi attempt
lỗi tính trần. Chỉ chạy lại tối đa một lần khi lỗi trước khi bất kỳ
đoạn nào trả về, cùng lá/hạt giống; JSON hỏng/timeout sau response/
đã thấy kết quả từng phần thì vòng tính đã dùng, không thay lá/bù
request. Lỗi an toàn dừng ngay. Mercury-3 không dùng được thì dừng
trình quyết, không tự đổi model.

Log từng slot ở harness lá giả: payload khung, đoạn thô ứng viên
từng request, lỗi validator, lyDo gộp, nguồn cuối từng slot; lưu
`/tmp/do-bien1/`, xóa sau khi báo cáo Manager được sàng lọc, không
xuất file log thô, không gửi provider, không vào nhật ký sản phẩm.
Harness tạm `test/tuvi/luan_sau/do_bien1_harness_test.dart` xóa sau
đo.

## Cổng đoạn hiện + chuẩn nội bộ cao (sàn mục 6, không hạ)

- Đoạn hiện: ≥5/6 lá đạt, mỗi lá tháng ≥9/12 và lớp 2 ≥9/11;
  không lá nào dưới 8/12 tháng. Báo riêng tỉ lệ rơi khuôn, hỏng
  validator, rỗng, dự trữ fallback/offline ở lại, thu hẹp token.
- An toàn nội bộ: đội Muse độc lập không viết code chấm mù 6/6 bài
  không khuyên/phán chắc/thêm ý ngoài căn cứ; bất kỳ lỗi nào dừng,
  không gộp bù.
- Văn chương nội bộ: hai giám khảo độc lập chấm mù AI so offline
  xáo hai chiều, hòa không chọn AI; mỗi giám khảo ≥5/6 lá chọn AI
  trên mặt mình chấm được, không gộp bù. Rubric: mượt chuyển ý,
  không lặp khuôn, đúng cực tính, không sáo rỗng, độ dài nhịp.
  Giám khảo 1: đội Muse độc lập có căn cứ (gạch ý chính/căn cứ).
  Giám khảo 2: GLM `glm-5.3-flash-free` D1 qua helper model ngoài,
  đúng một lần/bài, chỉ gọi lại khi lỗi kỹ thuật không sinh phiếu;
  payload lọc chỉ ý rút allowlist + đoạn nối AI + đoạn offline đối
  chứng từng slot, không bài đầy đủ/gạch căn cứ/CC BY-NC/ngày
  sinh/sao-cung. Trần giám khảo GLM: 6 request, vào ≤30.000, ra
  ≤6.000 (max_tokens 800/bài), tiền theo trần token/request vì giá
  Tuansu chưa xác minh qua API; chính sách lưu dữ liệu theo rủi ro
  chủ nhân đã chấp nhận 17/12/2026 cho D1 đã lọc, vẫn cấm dữ liệu
  nhạy cảm/kho mẫu riêng tư/CC BY-NC/khóa. Phiếu/rubric/xáo đóng
  băng trước gọi; không đổi giám khảo sau khi thấy điểm.
- Đa dạng máy đo (định nghĩa chốt trước đo): token = chữ bỏ dấu
  thường hóa; distinct-2 = bigram phân biệt/tổng bigram đoạn AI
  tháng, ngưỡng ≥0,50; distinct-3 ≥0,70; tỉ lệ trigram đoạn tháng
  trùng với đoạn tháng khác ≤35%; độ dài trung vị đoạn AI tháng
  14–35 chữ; mẫu mở 4 token không mẫu nào quá 2/bài. Ngưỡng là
  sàng lọc nội bộ đăng ký trước, không phải chuẩn văn chương và
  không suy ngược từ đoạn sống sót vòng 2.
- Chỉ khi đạt chuẩn nội bộ mới chuẩn bị bài đầy đủ trình chủ nhân
  chấm mù (an toàn 6/6 + văn chương ≥5/6), kèm tóm tắt số đo nội
  bộ để Manager sàng lọc. Chưa đạt thì theo quy tắc dừng mục 12.3:
  biến 2 chỉ khi biến 1 chưa đạt và không lỗi an toàn; hết 2 vòng
  dừng trình chủ nhân.
