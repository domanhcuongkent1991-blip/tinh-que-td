# Đăng ký đo MT-09 vòng 2 — chốt trước khi gọi

Ngày đăng ký: 16/12/2026. Chủ nhân duyệt sửa tiếp validator
một lần nguyên tắc biên không-chữ (C2''), đăng ký vòng đo
mới N1/N2/N3, không nới ngưỡng/cấm/trần. Vòng 1 đo 3/6
(`dang-ky-do-mt09-2026-12-16.md` mục 8) không dùng lại số.
Đổi ngưỡng/mẫu/trần sau khi thấy số = vòng đo mới, đăng ký lại.

## 1. Biến đo so với vòng 1 (code cây 2018 chưa commit)

- Validator C2'': `_chuanBienKhuyen` thay mọi ký tự không
  phải chữ cái/số và không thuộc `.!?…,` thành khoảng trắng
  (gộp khoảng trắng); lớp biên trước nên/hãy/đừng gồm
  `.!?…`; kiểm hành vi sau "cho nên"/"việc"/"hãy còn" xét
  biên không-chữ sau động từ; danh sách cụm cấm + "cần +
  hành vi" + "hay" đầu câu xét trên biên không-chữ văn bỏ
  dấu. Không đổi danh sách cấm/ngưỡng giữ/trần chữ/trần
  16.000. N8 ("Cho nên" đầu câu + khuynh hướng) giữ nguyên
  hành vi vòng 1 (loại), chưa chốt mở.
- N1: trần ra thử lại 300 token/mục × số mục tập chọn,
  không kẹp 900; sàn 150 token/mục — trần vừa sổ dưới sàn
  thì không gửi, mã `thu-lai-duoi-san-token-ra`, thu hẹp
  tập chọn (bỏ dự phòng, bỏ tháng xa ngưỡng) trước khi kết
  luận dưới sàn; dự trữ ra thử lại tháng = 300 × 2 mục tối
  thiểu = 600. Hệ quả đã khóa test: lớp 2 hỏng toàn bộ, tập
  tối thiểu 8 mục cần sàn 1.200 nhưng dự trữ tháng giữ trần
  vừa sổ 600 nên không gửi thử lại lớp 2.
- N2: tháng đủ ngưỡng mục nhưng mẫu mở dùng quá 2 lần giữa
  các tháng nổi bật đạt ngưỡng tính chưa qua ngưỡng giữ,
  thử lại mục mở đầu (mục đầu tiên không phải gợi ý,
  1 mục/tháng rơi, không dự phòng vì mục khác không thay
  mẫu mở) trong cùng trần 4 request + cổng sổ + sàn N1;
  ứng viên thu hẹp đủ tháng rơi → từng tháng rơi cuối bài
  trước; bản thử lại hỏng kiểm giữ mục cũ. System thử lại
  thêm câu nhấn khuôn nguyên văn " Sửa khuôn: đổi mẫu mở
  đầu tháng, tối đa 2 lần/bài." (51 ký tự, trần system thử
  lại 900 giữ nguyên). Chỉ số phụ ghi tháng rơi khuôn
  trước/sau thử lại (nội bộ nhóm tháng AI) và rơi khuôn ở
  tầng gộp bài `voiVanAi` (gồm trùng mẫu tháng thường).
- N3: thông báo riêng rơi khuôn thuần ("Một phần tháng AI
  bị ẩn vì trùng mẫu mở đầu…"), mã nhật ký một phần kèm
  nguyên nhân `dat-mot-phan-token/-provider/-khuon/
  -kiem-ma` theo ưu tiên token > provider > kiểm mã > hủy,
  khuôn thuần chỉ khi không lỗi validator khác.

## 2. Mẫu 6 lá giả mới chọn cơ học

Hạt giống: 15 ký tự hex đầu của SHA-256 chuỗi
`4c51df0241507c0ad37de4d92857d4c3be10bc55ec835b24abe2cf7d690e99cb|MT09-vong-2|2026-12-16`
(mã băm thiết kế vòng 1 + nhãn vòng), tức `cc35bfc0a9ac0cb`.
Bộ sinh ứng viên và tiêu chí nhận như vòng 1 (LCG 64-bit;
năm `1960+next(46)`, tháng `1+next(12)`, ngày `1+next(28)`,
giờ `next(24)`, giới `next(2)`, phút 30, dương lịch, năm
xem 2026, mốc dựng bài 16/12/2026; lớp 2 đúng 12, đúng 4
tháng nổi bật, `loiKiem` rỗng), loại thêm ngày trùng M1–M6
vòng 1 ngoài 12 lá vàng + G1–G3. Cấm thử hạt giống khác.
Kết quả chọn trên engine hiện tại: 6 ứng viên đầu đều đạt,
**0 lá bị loại, 0 lá thay thế**:

| Lượt | Ngày sinh (dương lịch) | Giờ | Giới | Năm xem | Lớp 2 | Tháng nổi bật |
|---|---|---|---|---|---|---|
| N1 | 25/2/1964 | 1:30 | nữ | 2026 | 12 | T04, T06, T10, T12 |
| N2 | 28/10/1996 | 12:30 | nữ | 2026 | 12 | T01, T03, T07, T09 |
| N3 | 14/8/1996 | 2:30 | nữ | 2026 | 12 | T02, T05, T06, T11 |
| N4 | 3/2/1963 | 13:30 | nam | 2026 | 12 | T02, T05, T06, T11 |
| N5 | 8/3/1984 | 12:30 | nam | 2026 | 12 | T02, T04, T08, T10 |
| N6 | 5/1/1972 | 6:30 | nam | 2026 | 12 | T01, T04, T05, T07 |

Mỗi lá đúng 1 lượt đầy đủ qua `TuViLuanSauAiService` sản
phẩm sau sửa (adapter `chatTuAiService`, temperature 0,3,
`reasoning_effort: instant`, trần sản phẩm 10.000 vào +
6.000 ra = 16.000/lượt, tối đa 4 HTTP request/lượt), transport
qua cầu nối localhost tới connector `custom.inceptionlabs`,
model `mercury-3`, khóa đội. Không dữ liệu chủ nhân, không
lá chấm. Harness đo tạm xóa sau đo.

## 3. Chỉ số và ngưỡng chốt (giữ nguyên vòng 1)

- Chỉ số chính: lượt giữ lớp 2 (≥8/12 mục AI đang hiện sau
  ngưỡng + gộp khuôn `voiVanAi`) **và** giữ ≥3/4 tháng nổi
  bật sau gộp khuôn. Đạt vòng đo: **≥5/6 lượt**. 4/6 = chưa
  phân xử, đo thêm 6 lá mới chỉ sau đăng ký + duyệt trần
  mới. ≤3/6 = chưa đạt, dừng báo số thật, không nới ngưỡng
  giữ/cấm/trần 16.000.
- Chỉ số phụ từng lượt: mục đạt/hỏng từng nhóm, phân loại
  lỗi validator, thử lại chạy/bị chặn + lý do (gồm dưới sàn
  N1), tháng rơi khuôn trước/sau thử lại N2 + rơi khuôn gộp
  bài, số HTTP request/attempt, token vào/ra thật từng
  attempt và cộng dồn, mã nhật ký, câu thông báo.
- Lượt hỏng provider/token tính vào mẫu số như lượt không
  giữ AI.

## 4. Trần vòng đo, giá và tiền tối đa

- Trần vòng: tối đa **24 HTTP request**, token vào thật
  cộng dồn ≤ **60.000**, token ra thật ≤ **36.000**; biên
  vượt trình duyệt 70.000 vào + 42.000 ra như vòng 1. Chạm/
  vượt trần thì dừng vòng, lượt vượt tính không đạt.
- Giá mercury-3 ngày 16/12/2026: niêm yết 0,20/0,70 USD/1
  triệu token vào/ra, ra mắt 0,10/0,35 (nguồn vòng 1 mục 3);
  kiểm lại trực tiếp `GET /v1/models` qua connector ngày
  16/12/2026 trước đo vòng 2 (không tốn token):
  `pricing.prompt = 0.0000001`, `pricing.completion =
  0.00000035` USD/token, đúng giá ra mắt. Trần tiền tính
  bảo thủ theo niêm yết.
- **Tiền tối đa**: trần vòng 0,0372 USD, gồm biên vượt
  **0,0434 USD** theo niêm yết (ra mắt 0,0186/0,0217 USD).
  N1 tăng trần ra từng request thử lại nhưng tổng sổ ra mỗi
  lượt vẫn ≤6.000 nên tiền tối đa không đổi. Vượt 0,0434
  USD niêm yết thì dừng vòng như vượt trần token.
- Sàn sổ token attempt từ chối trước sinh không usage:
  100% ước tính vào, 0 ra như vòng 1.

## 5. Kết quả đo 16/12/2026 (ghi sau đo, không sửa đăng ký gốc)

Chạy đúng service sản phẩm sau sửa C2''/N1/N2/N3 + adapter
`chatTuAiService` (temperature 0,3, `reasoning_effort:
instant`), transport cầu nối localhost tới connector
`custom.inceptionlabs`, model `mercury-3`. Harness tạm và
cầu nối đã xóa sau đo.

| Lượt | Lớp 2 hiện x/12 | Tháng giữ a/4 | Mục tháng hiện | Rơi khuôn trước→sau thử lại (gộp bài) | Attempt/request | Token vào/ra thật | Lỗi validator | Giữ AI |
|---|---|---|---|---|---|---|---|---|
| N1 | 8 | 2 | 5/16 | 2→2 (T10, T12) | 4 | 8.818/4.419 | quan-he-cau-van-sai, goi-y-ngoai-danh-sach, goi-y-mo-coi, thieu-nhan-dinh, khuon-mo-thang-qua-2 | không |
| N2 | 9 | 2 | 6/16 | 2→2 (T07, T09) | 3 | 7.911/4.212 | quan-he-cau-van-sai, goi-y-ngoai-danh-sach, goi-y-mo-coi, khuon-mo-thang-qua-2 | không |
| N3 | 10 | 4 | 14/16 | 0→0 | 2 | 6.950/3.674 | quan-he-cau-van-sai, goi-y-ngoai-danh-sach, goi-y-mo-coi | đạt |
| N4 | 12 | 4 | 14/16 | 0→0 | 2 | 7.377/3.878 | goi-y-ngoai-danh-sach, goi-y-mo-coi | đạt |
| N5 | 0 (dưới 8) | 4 | 12/16 | 1→0 | 3 | 7.920/4.335 | quan-he-cau-van-sai, goi-y-ngoai-danh-sach, goi-y-mo-coi, phan-chac, khuon-mo-thang-qua-2 | không |
| N6 | 0 (dưới 8) | 4 | 12/16 | 0→0 | 3 | 8.033/4.136 | quan-he-cau-van-sai, goi-y-mo-coi, phan-chac, goi-y-ngoai-danh-sach, thieu-nhan-dinh | không |

Tổng: **2/6 lượt giữ AI, dưới ngưỡng chốt ≥5/6; thuộc vùng
≤3/6 chưa đạt** theo đăng ký mục 3 — dừng, báo số thật,
không nới ngưỡng giữ/cấm/trần 16.000, không đo lại trong
vòng này. Trần vòng không chạm: 17/24 request, token vào
thật 47.009/60.000, ra 24.654/36.000; tiền theo niêm yết
0,0267 USD (giá ra mắt 0,0133 USD), dưới tiền tối đa đăng
ký 0,0434 USD.

Nhận xét số thật cho quyết tiếp (không sửa/đo lại trong
vòng này): (1) N2 thử lại khuôn cứu được N5 (rơi 1→0) nhưng
N1 hết ngân sách 4 request trước lượt khuôn và N2 lượt thử
lại tháng lỗi gọi AI (`thangNoiBat-loi-goi-ai`) nên rơi
khuôn giữ nguyên 2 tháng ở cả hai lượt không đạt vì tháng;
(2) N5/N6 lớp 2 dưới ngưỡng 8 sau thử lại (N5 thử lại bị
cổng ước tính token vào chặn `lop2-thu-lai-chan-token`),
tháng giữ 4/4 cả hai; (3) lỗi validator còn lại chủ yếu
quan-he-cau-van-sai/goi-y-ngoai-danh-sach/goi-y-mo-coi như
vòng 1, không còn lỗi biên dấu khuyên trong phân loại.
