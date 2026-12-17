# Báo cáo đo A′ vòng 1 — 17/12/2026 (KHÔNG ĐẠT cổng mục hiện 0/6)

Nguồn: snapshot live `/tmp/a-phay-vong1-live` (P1–P6 + stress
S1, manifest đăng ký vòng 1
`dang-ky-do-a-phay-vong1-2026-12-17.md`, model `mercury-3`,
temperature 0.3, `reasoning_effort: instant`). Báo cáo này
không gọi provider, không chấm lại bằng giám khảo.

## Kết quả cổng

| Lá | Mục AI hiện | Lớp 2 AI | Tháng AI | Request | Token vào/ra (sổ) |
|---|---|---:|---:|---:|---|
| P1 | 0 | 0/10 gửi | 0/4 | 3 | 8.248 / 3.536 |
| P2 | 0 | 0/10 gửi | 0/4 | 3 | 8.053 / 3.761 |
| P3 | 1 (M12) | 0/10 gửi | 1/4 | 3 | 8.210 / 3.875 |
| P4 | 1 (M06) | 1/10 gửi | 0/4 | 3 | 8.092 / 4.153 |
| P5 | 0 | 0/10 gửi | 0/4 | 3 | 8.249 / 2.951 |
| P6 | 0 | 0/10 gửi | 0/4 | 3 | 8.141 / 2.706 |
| S1 (stress) | 0 | 0/10 gửi | 0/4 | 3 | 8.173 / 4.166 |

(M05 thiếu căn cứ fail-closed offline mọi lá nên lớp 2 gửi AI
là 10/11 mục; cổng mục hiện vẫn xét lớp 2 ≥9/11 + tháng 4/4
theo đăng ký.)

- **Cổng mục hiện: 0/6 lá đạt — KHÔNG ĐẠT.** Không lá nào gần
  ngưỡng ≥5/6 lá (lớp 2 ≥9/11 và tháng 4/4); lá tốt nhất chỉ
  có 1 mục AI hiện.
- **Không chấm văn chương, không chấm an toàn vòng này.**
  Chỉ có đúng 2 mục AI còn lại sau validator trên 6 lá chính
  (P3-M12, P4-M06), mọi mục còn lại là fallback offline, nên
  gói phiếu giám khảo (26 phiếu/vòng theo rubric) không được
  lập và không có kết luận văn/an toàn nào được rút ra. Các
  mã lỗi cơ học dưới đây là cờ validator trên mục hỏng,
  không phải phán quyết giám khảo; riêng cờ `sao-nhay-cam`
  xuất hiện 1 lần (P3-M06) ở văn đã bị validator loại,
  không hiện ra bài.
- **Token/request/tiền trong trần vòng:** 21/28 request,
  57.166/70.000 token vào, 25.148/42.000 token ra,
  0,0290368/0,05 USD (giá đăng ký 0,20 USD/1M vào,
  0,70 USD/1M ra). Từng lá 3/4 request, sổ ≤10.000 vào +
  6.000 ra. Cổng token/tiền đạt nhưng không cứu cổng mục
  hiện; vòng 1 kết luận **không đạt**.

## Lỗi validator cuối lượt (7 lá, 98 mục gửi, 2 đạt, 96 hỏng)

Đếm trên `loiTheoMuc` snapshot cuối lượt, một mục có thể mang
nhiều mã: `do-dai-ngan` 71, `thieu-muc` 19, `khuyen` 16,
`nhan-qua-thoi-gian-ngoai-goi` 15, `so-thoi-gian-ngoai-goi`
7, `chieu-phia` 6, `thuc-the-ngoai-allowlist` 5,
`danh-tu-vai-tro-ngoai-allowlist` 3, `sao-nhay-cam` 1,
`khuyen-phan-tuyet-doi` 1. `thieu-muc` dồn ở P5 (9 mục) và
P6 (10 mục) — phản hồi request gộp cuối thiếu hẳn các mục
lớp 2 đó.

## Nguyên nhân

1. **Độ dài ngắn là lỗi trội (71/96 mục hỏng).** Prompt vòng
   1 chỉ nói viết "trong khung độ dài" kèm `doDaiChu=[min,
   max]` trong payload, không nói rõ đó là **tổng chữ của cả
   mục**, không cho số câu tối thiểu theo số E và không yêu
   cầu tự đếm chữ. Model viết khoảng một câu ngắn cho mỗi E
   nên tổng chữ mục hụt sàn phân tầng (1E 45, 2E 70, ≥3E 90
   chữ) ở hầu hết mục, kể cả sau lượt sửa.
2. **Lượt sửa gộp hết mục hỏng ăn sổ, mất retry.** Cả 7 lá
   chỉ có attempt `chiSoRequest` 0, 1, 3: R3 logic planner
   chọn rỗng để giữ sổ cho R4 (`token-khong-du-bound`), nên
   request thứ ba thực gửi là R4 gộp gần như toàn bộ mục
   hỏng còn lại (ước vào khoảng 5,0–5,3 nghìn token/request)
   và ăn phần lớn sổ còn lại. Sau request gộp đó không còn
   lượt retry nào trong lịch 4 request: mục vẫn ngắn/thiếu
   là hết cơ hội sửa, rơi offline. Đây là hệ quả của gần như
   mọi mục cùng hỏng ở R1/R2, không phải planner tự ý bỏ
   tháng — nhưng nó làm một lượt sửa duy nhất phải gánh quá
   nhiều mục cùng lúc.

## Một biến sửa cho vòng 2

Theo máy trạng thái đăng ký (vòng 1 hỏng → sửa đúng một
biến, đăng ký trước, vòng 2 lá mới): chỉ sửa **gói prompt độ
dài** — prompt nêu `doDaiChu=[sàn,trần]` là tổng chữ mọi
câu/mục, số câu tối thiểu theo E (1E:2, 2E:3, 3E:4, từ 4E
bằng số E; mỗi E ≥1 câu, 22–28 chữ/câu), yêu cầu tự đếm
tổng chữ/mục và chỉ trả khi sàn≤tổng≤trần; repair lỗi
`do-dai-ngan` gửi sàn cụ thể dạng
`do-dai-ngan:can-toi-thieu-<sàn>-chu` trong trường
`loiGanCo` sẵn có. Không đổi validator, ngưỡng độ dài,
trần token/tiền/request, trường payload, rubric hay cổng.
Chi tiết + lá Q1–Q6/S2 + hash mới ở
`dang-ky-do-a-phay-vong2-2026-12-17.md`. Vòng 2 chưa gọi
provider; vòng 2 đạt vẫn chưa trình chủ nhân theo đăng ký
gốc, vòng 2 hỏng thì dừng, không vòng ba tự ý.
