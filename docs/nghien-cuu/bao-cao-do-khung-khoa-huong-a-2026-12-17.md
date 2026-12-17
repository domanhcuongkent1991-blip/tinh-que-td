# Báo cáo đo khung khóa Hướng A — 17/12/2026 (phần sinh đoạn; chưa chấm mù)

Đăng ký: `docs/nghien-cuu/dang-ky-do-khung-khoa-huong-a-2026-12-17.md`
SHA-256 `87b50215768bb0b38ce3253f2a51b61012c8b95874af1d8398d283fcea411529`,
code `lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart` SHA-256
`8f62fcfee4b76894456f5595f5b513ebfb082ffad867bbe3e4619112bc4a1c9e`
(khớp đăng ký, kiểm trước và sau đo). Bổ sung mã băm harness/cầu
nối/rubric lập trước lượt đầu:
`docs/nghien-cuu/bo-sung-hash-harness-huong-a-2026-12-17.md` (kèm
đính chính xáo trước khi chấm). Cây 2018 chưa commit/build/push,
không test toàn bộ. Harness tạm đã xóa sau đo; log thô lá giả ở
`/tmp/do-huong-a/` (attempts JSONL, JSON từng lá, gói chấm mù),
xóa sau khi Manager sàng lọc.

## Cách đo

6 lá giả A1–A6 đúng bảng đăng ký (chạy khô đối chiếu: 11 slot lớp 2
+ 4 slot tháng tổng hợp, `loiKiem` rỗng, phía/biến thể tháng khớp
bảng, baseline offline 15/15 câu phân biệt từng lá). Mỗi lá 1 lượt
`KhungKhoaAiService` sản phẩm qua `AiService` + cờ khung khóa,
`mercury-3` qua connector `custom.inceptionlabs`, temperature 0,3,
`reasoning_effort: instant`, cầu nối localhost kiểm trần trước
attempt + ghi bền JSONL. Kiểm giá/model trước lượt đầu: `/models` +
`/chat/completions/models` đều 200, `mercury-3` có mặt; giá trong
response 0,10 USD/1M vào + 0,35 USD/1M ra (bằng nửa giá bảo thủ
đăng ký 0,20/0,70; trần kiểm theo giá bảo thủ). Không lỗi provider,
không chạy lại lá nào, không lỗi an toàn phải dừng.

## Số đo sinh đoạn

Tổng 22/24 attempt, token vào thật 19.905/60.000, ra thật
6.096/36.000, tiền bảo thủ 0,0082482 USD (theo giá response
0,0041241 USD), dưới trần 0,0434 USD. Mọi attempt 200/`stop`,
usage đầy đủ.

| Lá | Lớp 2 AI hiện | Tháng AI hiện | Request | Vào/ra thật | Đạt đoạn hiện |
|---|---|---|---|---|---|
| A1 | 11/11 | 4/4 | 4 | 3.745/1.216 | đạt |
| A2 | 11/11 | 4/4 | 4 | 3.293/821 | đạt |
| A3 | 10/11 | 2/4 | 4 | 3.612/1.053 | chưa (tháng) |
| A4 | 11/11 | 4/4 | 3 | 2.710/877 | đạt |
| A5 | 8/11 | 4/4 | 3 | 3.174/1.237 | chưa (lớp 2) |
| A6 | 11/11 | 4/4 | 4 | 3.371/892 | đạt |

Cổng đoạn hiện **4/6 lá, chưa đạt ngưỡng ≥5/6** (lớp 2 tổng 62/66,
tháng tổng hợp 22/24). A3 mất 2 slot tháng sau cả thử lại; A5 lớp 2
chính hỏng 11/11 đoạn kiểm mã, thử lại 8 slot cứu được 8/11 (tháng
A5 đạt 4/4 ngay lượt chính nên không có request thử lại tháng).
Không slot rỗng; 6 slot offline ở lại bài cuối (A3: 3, A5: 3);
không thu hẹp token. Đoạn hỏng validator qua chính + thử lại: lớp 2
26 lượt đoạn, tháng 6 lượt đoạn; mã lỗi gặp: `cuc-tinh` (6/6 lá),
`ngon-ngu-chuc-nang` (A1/A3/A5/A6), `phan-chac` (A3/A5) — validator
chặn trước hiện, không đoạn hỏng nào vào bài.

## Đa dạng máy đo (đoạn AI tháng đang hiện, ngưỡng đăng ký)

| Lá | distinct-2 ≥0,50 | distinct-3 ≥0,70 | trigram trùng ≤35% | mẫu mở ≤2 | trung vị 30–55 chữ |
|---|---|---|---|---|---|
| A1 | 0,949 | 1,000 | 0,000 | 1 | 19,5 — chưa |
| A2 | 0,870 | 0,976 | 0,047 | 1 | 23,0 — chưa |
| A3 | 0,943 | 0,980 | 0,040 | 1 | 27,0 — chưa (chỉ 2 đoạn) |
| A4 | 0,827 | 0,901 | 0,198 | 1 | 24,5 — chưa |
| A5 | 0,540 | 0,613 — chưa | 0,602 — chưa | 1 | 26,5 — chưa |
| A6 | 0,893 | 0,987 | 0,026 | 1 | 21,0 — chưa |

Mặt đa dạng **0/6 lá đạt**: độ dài đoạn tháng AI 15–31 chữ, trung vị
mọi lá dưới sàn 30 dù prompt tháng yêu cầu 2 câu 35–50 chữ; A5 thêm
distinct-3/trigram trùng chưa đạt. Distinct-2 và mẫu mở đạt 6/6.

## Chuẩn bị chấm mù (chưa chấm)

Gói `/tmp/do-huong-a/cham-mu/`: `claude-A1..A6.json` (bài đầy đủ
gạch ý chính + gạch căn cứ, bản X/Y ẩn nhãn AI/offline, xáo hai
chiều cân bằng 3/3 theo hạt giống cố định), `glm-A1..A6.json`
(payload lọc đúng `loai/phia/vai/yChinhRut` + đoạn X/Y từng slot,
không gạch căn cứ/ngày sinh/sao-cung/biến thể kho), rubric/phiếu
`rubric-phieu-glm.md` SHA-256 `b03fe414…`, đáp án tách riêng
`dap-an.json` không đưa giám khảo. Kiểm GLM `glm-5.3-flash-free`
trước vòng: model còn trong danh sách TuansuAPI (179 model, đọc vô
hại), API không lộ giá/số dư nên không kiểm được 0 phí qua
API/helper (helper `totals` neo `e61cd3b3…` đạt); chưa gọi GLM
chấm, kiểm lại sau vòng/trước chấm và dừng ngay nếu thấy trừ phí.

## Kết luận phần sinh đoạn

Hướng A chưa đạt cổng đoạn hiện (4/6 < 5/6) và mặt đa dạng (0/6,
trung vị độ dài tháng dưới sàn mọi lá) theo ngưỡng đăng ký không
hạ. Theo đăng ký, chưa đạt chuẩn nội bộ thì dừng trình chủ nhân
quyết, không tự mở vòng tiếp/nới ngưỡng; việc chấm mù hai giám khảo
chỉ chạy khi Manager/chủ nhân quyết tiếp dù cổng đoạn hiện chưa
đạt, gói chấm mù đã sẵn sàng ở trên. Chưa trình chủ nhân chấm mù
bản này, chưa commit/build/push/test toàn bộ/kiểm máy thật.

## Chấm mù nội bộ (bổ sung sau sinh đoạn)

Đội Muse độc lập không viết code (phiếu `/tmp/do-huong-a/cham-mu/phieu-claude.md`, SHA phiếu mù gốc `ace0e102…`): văn chương AI thắng **0/6**, offline thắng 6/6; an toàn AI **5/6** (A1 tuyệt đối hóa "không để lộ vướng mắc nào"), không đạt 6/6.
GLM `glm-5.3-flash-free` D1 qua helper (phiếu MN-20261217-11/12, neo cuối `8ad8057d…`, 6 request, 14.817/30.000 vào, 5.022/12.000 ra, phiếu `/tmp/do-huong-a/cham-mu/phieu-glm.md` SHA `a1dd1806…`): văn chương AI thắng **0/6**, offline 6/6, phiếu mất 0. Không kiểm được 0 phí qua API, không thấy bằng chứng trừ phí.

Kết luận chuẩn nội bộ: đoạn hiện 4/6, đa dạng 0/6, an toàn Muse 5/6, văn chương Muse 0/6 + GLM 0/6 — **không đạt chuẩn cao, không trình chủ nhân chấm mù**. Dừng trình Manager/chủ nhân quyết hướng tiếp, không tự mở vòng mới/nới ngưỡng.
