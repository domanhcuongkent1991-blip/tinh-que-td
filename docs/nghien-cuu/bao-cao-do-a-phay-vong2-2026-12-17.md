# Báo cáo đo A′ vòng 2 — 17/12/2026

Áp thử S1–S6 SHA `b9e8f248…`. Đăng ký vòng 2
`441cfbd7ff72d65afabc64f0ef4b454dfa2bbb09bb82c41c9294e93e0004dd63`,
code `9baed093…`, kiểm độc lập phản biện+audit+soát gộp 0 chặn
trước đo. Model `mercury-3`, temperature 0,3,
`reasoning_effort: instant`, lá giả Q1–Q6 + stress S2.

## Kết quả: không đạt, dừng theo máy trạng thái

| Lá | Mục AI đạt/15 | Request | Token vào/ra sổ |
|---|---:|---:|---:|
| Q1 | 0 | 3 | 8.443/3.417 |
| Q2 | 0 | 3 | 8.265/3.446 |
| Q3 | 0 | 3 | 8.615/2.924 |
| Q4 | 0 | 3 | 8.564/3.615 |
| Q5 | 0 | 3 | 8.352/3.691 |
| Q6 | 1 | 3 | 8.370/3.378 |
| S2 | 0 | 3 | 8.412/3.882 |

Cổng mục hiện **0/6 lá** (cần lớp 2 ≥9/11 + tháng 4/4 ở ≥5/6).
Tổng vòng 2: 21 request, vào thật 59.021, ra thật 24.353, tiền
niêm yết 0,0288513 USD, trong trần 28/70.000/42.000/0,05 USD.
Cộng vòng 1: 42 request, vào 116.187, ra 49.501, tiền
0,0578881 USD, trong trần gốc 56/140.000/84.000/0,10 USD.

Không chấm an toàn/văn chương: chỉ 1 mục AI đạt trên 6 lá chính,
phần còn lại fallback offline; panel 26 phiếu không lập. Cổng
an toàn 6/6 và văn ≥5/6 chưa phân xử, không trình chủ nhân chấm mù.

Lỗi validator theo mục: `do-dai-ngan` 79, `khuyen` 25,
`nhan-qua-thoi-gian-ngoai-goi` 22, `json-hong` 13,
`thuc-the-ngoai-allowlist` 5, còn lại ≤3 mỗi loại. Biến prompt độ
dài vòng 2 không cứu được sàn độ dài; R3 planner rỗng giữ sổ,
request thứ ba là R4 gộp mục hỏng, không còn retry.

## Kết luận

Vòng 1 hỏng + vòng 2 sửa một biến vẫn hỏng: **dừng, không vòng ba
tự ý, không nới ngưỡng/cấm/trần**, trình Manager/chủ nhân quyết
hướng tiếp (offline mặc định 2018 / kiến trúc khác / model khác
baseline riêng). Chưa commit/build/push/kiểm máy thật; code A′
chưa nối UI/production. Log thô `/tmp/a-phay-vong1-live` +
`/tmp/a-phay-vong2-live` xóa sau khi Manager sàng lọc.
