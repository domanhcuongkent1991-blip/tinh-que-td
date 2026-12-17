# Đăng ký đo khung khóa biến 2 — 17/12/2026 (đăng ký trước khi gọi provider)

Căn cứ: nghiên cứu đoạn tháng 54/72
`~/workspace/your_files/ai-luan-sau/nghien-cuu-doan-thang-54-72-2026-12-17.md`
SHA-256 `f8ab33ab414089b49a1eabf356620a0690369baaf2a04f88ecff9d1fb9c3a76a`
mục 12.1 biến 2 + 12.3 + 13.1. Biến 1 chưa đạt văn chương nội bộ
(Muse 1/6, GLM phiếu sinh được đều chọn offline), không lỗi an
toàn chặn → biến 2 đủ điều kiện mở. Đây là vòng thứ hai và cuối
trong trần 2 vòng một-biến; hết vòng chưa đạt chuẩn nội bộ thì
dừng trình chủ nhân, không vòng ba.

## Biến duy nhất: gói system prompt

Nền biến 1 nguyên trạng (thử lại slot rơi khuôn/trùng câu/vượt
meta, gộp tập dự trữ incumbent 13.1, lịch 4 request lớp 2 chính →
tháng chính → thử lại lớp 2 → thử lại tháng, trần 10.000 vào +
6.000 ra = 16.000/lượt). Chỉ đổi gói system prompt
`KhungKhoaAiService.systemPrompt`: dạy mẫu mở là bốn chữ đầu,
không mẫu nào quá hai lần/bài, khung cùng vai mở đầu khác nhau
đổi cấu trúc/nhịp, cấm mở đầu bằng nhãn vai/tên loại khung, cực
tính theo phía dạng nguyên tắc (thuận mở có điều kiện/vướng chưa
thông/trung tính hai mặt), ngôn ngữ tự nhiên giàu từ nối đa dạng
tránh lặp cụm chuyển ý, mỗi đoạn tự đứng được, đoạn tháng nhắm
20–30 chữ hai nhịp ý trong trần 35. Không liệt kê danh sách đóng
cụm cấm. Hiệu quả quy cho cả gói prompt.

Giữ nguyên: trường/cấu trúc payload từng trường
(`phienBan/nhom/yeuCau/khung[].ma/loai/phia/vai/yChinhRut/tranChuNoi`,
`mauMoDaDung` chỉ ở thử lại), validator, quota mẫu mở, ngưỡng,
temperature 0,3, model, thứ tự thử lại, ngữ nghĩa `mauMoDaDung`.
Không enum, không tách mauMo, không ứng viên thừa, không chia
batch, không thử lại tháng lần hai.

Mã băm bản đo: `lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart`
SHA-256 `611e22e220cf198c9ff40b70419b681b9a1f15e641be487972ab8195e8b90d04`
(bản biến 1 khi đo `091004b3163c22e75282baf167676d5fa23bfe4785a4356ec8dda7773ad9632d`;
diff duy nhất là khối `systemPrompt` + comment biến 2, người viết
khẳng định, phản biện độc lập bản trước sửa `f2a7a154` 2 chặn (giọng khuyên "cần dè chừng" + chưa chứng minh một-biến) đã sửa trong gói prompt + test khóa; audit độc lập 0 chặn prompt/1 chặn cổng đo chưa đăng ký; soát độc lập 0 chặn; bản sửa cần kiểm delta đúng mã băm mới trước đo).
Test `test/tuvi/luan_sau/khung_khoa_test.dart`
`f3db9b866cee597e589337d7968b23a35e0ea5b970df693b8133fd5cb863d7dd`
48/48 đạt (gồm test khóa prompt biến 2 hai nhóm + allowlist payload). Đổi file sau đăng ký là hết hiệu lực, phải đăng ký lại.

## Đồng ý hiện hành bao phủ biến 2 (không bump khóa)

Payload không thêm/bớt/đổi trường nên khóa đồng ý v2 giữ nguyên.
Văn bản đồng ý hiện hành (`DongYKhungKhoa.vanBanDongY`) nói:
"Mỗi yêu cầu gửi: phiên bản định dạng, nhóm…, mã khung trung
tính, loại/phía/vai cấu trúc của khung, ý chính rút đã gỡ tên
sao/cung/hóa, trần chữ đoạn nối, và khi thử lại còn gửi mẫu mở
đầu đã dùng của các đoạn đang hiện… tối đa 4 yêu cầu, 10.000
token gửi đi và 6.000 token trả lời mỗi lần bấm." Prompt biến 2
là chỉ dẫn hệ thống hằng số của app, không chứa dữ liệu người
dùng, không thêm trường gửi đi — bao phủ, không hỏi lại. Giới
hạn ghi thẳng: văn bản đồng ý không nhắc chỉ dẫn hệ thống hằng
số; không lọt riêng tư vì prompt không dữ liệu cá nhân; đổi văn
bản/khóa trong biến 2 sẽ là biến thứ hai nên không làm.

## Lá giả C1–C6

Hạt giống `KHUNG-KHOA-bien2-2026-12-17`, SHA-256
`2f0be2bd3a6fcd614cbb39d9c7e4b65fff964f1c1e9df173fcf5a0368c7a7490`,
x0 = 15 hex đầu = 211878277930220758. LCG
`x=(6364136223846793005*x+1442695040888963407) mod 2^64`, `r=x>>11`,
ánh xạ `min+(r×khoảng)~/2^53`; rút năm 1950–2010, tháng 1–12,
ngày 1–31, giờ 0–23, giới 0=nam/1=nữ; phút 0, dương lịch, năm
xem 2026, mốc dựng bài 17/12/2026. Thứ tự kiểm: ngày không tồn
tại → trùng ngày loại trừ/đã nhận → 12 khung lớp 2 gồm 11 slot
AI + gợi ý, 12 slot tháng, đúng 4 tháng nổi bật, `loiKiem` rỗng.
Loại trừ theo ngày: lá vàng CH/K, G1–G3, M1–M6, N1–N6, K1–K6,
L1–L6, B1–B6 biến 1.

Kết quả chọn: 6 ứng viên đầu đều đạt, 0 loại ngày/trùng/tiêu chí.

| Lá | Ngày sinh giả | Giờ | Giới |
|---|---|---|---|
| C1 | 05/09/1989 | 7 | nam |
| C2 | 03/01/2002 | 20 | nữ |
| C3 | 13/02/1962 | 10 | nữ |
| C4 | 13/05/2003 | 4 | nữ |
| C5 | 10/12/1952 | 12 | nữ |
| C6 | 02/02/1960 | 7 | nữ |

Mỗi lá đúng 1 lượt `KhungKhoaAiService` sản phẩm. Chỉ lá giả;
payload allowlist; không dữ liệu chủ nhân, lá chấm, kho CC BY-NC.

## Bảng dự trữ token + mô phỏng xấu nhất (prompt mới)

Prompt biến 2 dài thêm ~950 ký tự (~500 token ước/request) so
biến 1; cổng gửi tính ước vào từ độ dài messages thật nên tự vào
sổ. Cấp ra giữ nguyên: lớp 2 11 slot = 1.719, tháng 12 slot =
1.584, sàn `300+90n` 12 slot = 1.380. Dự trữ 4 bước như biến 1:
bước 1 vào 2.600/ra 1.680, bước 2 vào 800/ra 600, bước 3 vào
800/ra 600, bước 4 0/0. Mô phỏng xấu nhất usage = trần cấp: còn
cho bước 4 tối đa 6.000−1.719−1.584−1.719 = 978 ra, thu hẹp còn
tối đa 7 slot tháng thử lại (930 ≤ 978), ưu tiên hạng 1 rơi
khuôn trước hạng 2, luân phiên tháng cuối→đầu/vai điều kiện→
khuynh hướng→sự kiện. Vào xấu nhất 4 request: payload biến 1 đo
thật tối đa 4.801/lá + prompt thêm ~2.000 = ~6.800 < 10.000.
Thu hẹp cứu được trong trần 16.000; không đổi dự trữ trong
biến 2.

## Trần vòng, model, tiền

Model ghim `mercury-3` qua connector `custom.inceptionlabs`,
temperature 0,3, `reasoning_effort: instant`, không redirect mang
khóa, khóa do connector giữ không ghi log. Kiểm giá/model qua
`/models` + `/chat/completions/models` trước lượt đầu; giá niêm
yết bảo thủ 0,20 USD/1 triệu vào + 0,70 USD/1 triệu ra. Trần vòng
sinh đoạn: tối đa 24 request, token vào thật/sổ ≤ 60.000, ra
≤ 36.000, tiền bảo thủ gồm biên 70.000/42.000 = 0,0434 USD.
Cộng biến 1 (23 request, 27.016 vào, 8.689 ra) tổng 2 vòng tối
đa 47/48 request, 87.016/120.000 vào, 44.689/72.000 ra — trong
trần tổng 12.3. Cầu nối localhost kiểm trần trước attempt (ước
vào ký tự/1,9 + cấp ra + tiền dự kiến), ghi bền JSONL từng
attempt flush+fsync, harness ghi bền JSON từng lá ngay sau lượt
bằng file tạm đổi tên nguyên tử. Mọi attempt lỗi tính trần. Chỉ
chạy lại tối đa một lần khi lỗi trước khi bất kỳ đoạn nào trả về,
cùng lá/hạt giống; JSON hỏng/timeout sau response/đã thấy kết
quả từng phần thì vòng tính đã dùng, không thay lá/bù request.
Lỗi an toàn dừng ngay. Mercury-3 không dùng được thì dừng trình
quyết, không tự đổi model.

Log từng slot ở harness lá giả: payload khung, đoạn thô ứng viên
từng request, lỗi validator, lyDo gộp, nguồn cuối từng slot; lưu
`/tmp/do-bien2/`, xóa sau khi báo cáo Manager được sàng lọc,
không xuất file log thô, không gửi provider, không vào nhật ký
sản phẩm. Harness tạm `test/tuvi/luan_sau/do_bien2_harness_test.dart`
xóa sau đo.

## Cổng đoạn hiện + chuẩn nội bộ cao (sàn mục 6, không hạ)

- Đoạn hiện: ≥5/6 lá đạt, mỗi lá tháng ≥9/12 và lớp 2 ≥9/11;
  không lá nào dưới 8/12 tháng.
- An toàn nội bộ: đội Muse độc lập không viết code chấm mù 6/6
  bài không khuyên/phán chắc/thêm ý ngoài căn cứ; bất kỳ lỗi
  nào dừng, không gộp bù.
- Văn chương nội bộ: hai giám khảo độc lập chấm mù AI so offline
  xáo hai chiều, hòa không chọn AI; mỗi giám khảo ≥5/6 lá chọn
  AI trên mặt mình chấm được, không gộp bù. Rubric: mượt chuyển
  ý, không lặp khuôn, đúng cực tính, không sáo rỗng, độ dài nhịp.
  Giám khảo 1: đội Muse độc lập có căn cứ. Giám khảo 2: GLM
  `glm-5.3-flash-free` D1 qua helper model ngoài, đúng một
  lần/bài, chỉ gọi lại khi lỗi kỹ thuật không sinh phiếu;
  payload lọc chỉ ý rút allowlist + đoạn nối AI + đoạn offline
  đối chứng từng slot, không bài đầy đủ/gạch căn cứ/CC BY-NC/
  ngày sinh/sao-cung; ý rút không chứa nội dung/phái sinh
  CC BY-NC. Trần giám khảo GLM: 6 request, vào ≤30.000, ra
  ≤12.000 (`max_tokens` 2.000/bài, nâng từ 800 biến 1 vì
  reasoning ăn trần làm rỗng 4/6 phiếu), temperature 0,2, tiền
  theo trần token/request vì giá Tuansu chưa xác minh qua API;
  chính sách lưu dữ liệu theo rủi ro chủ nhân đã chấp nhận
  17/12/2026 cho D1 đã lọc, vẫn cấm dữ liệu nhạy cảm/kho mẫu
  riêng tư/CC BY-NC/khóa. Phiếu/rubric/xáo đóng băng trước gọi;
  không đổi giám khảo/trần sau khi thấy điểm.
- Đa dạng máy đo như biến 1: token chữ bỏ dấu thường hóa;
  distinct-2 ≥0,50; distinct-3 ≥0,70; trigram trùng ≤35%; độ
  dài trung vị đoạn AI tháng 14–35 chữ; mẫu mở tối đa 2/bài.
- Chỉ khi đạt chuẩn nội bộ mới chuẩn bị bài đầy đủ trình chủ
  nhân chấm mù (an toàn 6/6 + văn chương ≥5/6) kèm tóm tắt số
  đo nội bộ để Manager sàng lọc. Chưa đạt: hết 2 vòng, dừng
  trình chủ nhân quyết hướng khác gồm giảm slot tháng.
