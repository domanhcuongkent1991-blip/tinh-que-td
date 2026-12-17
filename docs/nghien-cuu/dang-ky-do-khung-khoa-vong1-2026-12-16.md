# Đăng ký đo khung khóa vòng 1 — 16/12/2026 (chốt trước khi gọi provider)

Thiết kế: `~/workspace/your_files/ai-luan-sau/thiet-ke-kien-truc-khung-khoa-2026-12-16.md` §9, qua phản biện + audit kiểm điểm 0 chặn. File này nội bộ, không công khai danh sách lá loại trừ.

## Lấy mẫu tái lập

- Chuỗi hạt giống: `KHUNG-KHOA-vong-1-2026-12-16` (UTF-8), SHA-256 `d544761c165a0216466679d15291c2d609e8dd2aa181855a06e1506b5b4d863c`, x0 = 15 hex đầu = 960471105718820897.
- LCG 64-bit: `x=(6364136223846793005*x+1442695040888963407) mod 2^64`, `r=x>>11`, ánh xạ nguyên `min+(r×khoảng)~/2^53`.
- Thứ tự rút: năm sinh 1950–2010 (61), tháng 1–12, ngày 1–31, giờ 0–23, giới 0=nam/1=nữ, phút 0, năm xem 2026.
- Test vector ứng viên đầu: x1–x5 = `aa7cdc1c5fea061c`, `fef95002cade783b`, `00c26c2d7c7ee8ae`, `686ef1c7e46ab9e5`, `f405b8823eabc990`; ứng viên đầu 1990-12-01 giờ 9 giới nữ.
- Thứ tự kiểm loại (mỗi ứng viên tiêu đúng 5 lượt): ngày không tồn tại → trùng loại trừ → trùng lá đã nhận → tiêu chí 12 khung lớp 2 (11 slot + gợi ý), đúng 4 tháng nổi bật, `loiKiem` rỗng. Ứng viên ≤2 tháng gặp lúc tìm lá chính bị bỏ; 2 lá phụ rút tiếp sau 6 lá chính, tiêu chí 12 khung + `loiKiem` rỗng + ≤2 tháng nổi bật + không trùng.
- Loại trừ: lá vàng 2013, lá G, lá M (MT-09 vòng 1), lá N (vòng 2) — khóa canonical `YYYY-MM-DD|HH|gioi` băm SHA-256 trong harness nội bộ, không ghi ngày giờ thô tại file này.
- Hạt giống bổ sung `KHUNG-KHOA-vong-1-2026-12-16-bo-sung`, xáo chấm `-xao`, xáo bổ sung `-xao-bo-sung`; danh sách lá bổ sung niêm phong SHA-256 canonical JSON trước khi chạy vòng 1 (harness ghi mã băm vào hồ sơ đo, mở sau chấm vòng 1).
- **Niêm phong trước chạy (16/12/2026, trước mọi request chat):** SHA-256 canonical JSON mảng khóa lá bổ sung = `34635f063f72c7499203a63ab009ce73ee004c338f41a43f5f8fc02393efd8f1`. Kiểm giá/model ngay trước chạy qua connector `custom.inceptionlabs` (`GET /v1/models` + `GET /v1/chat/completions/models`, không tốn token): `mercury-3` có mặt, giá ra mắt `pricing.prompt=0.0000001`, `pricing.completion=0.00000035` USD/token (0,10/0,35 USD/1 triệu), khớp đăng ký; trần tiền vẫn tính niêm yết 0,20/0,70.

## Cách chạy + ngưỡng

- Mỗi lá 1 lượt service sản phẩm khung khóa, mercury-3 ghim model, temperature 0,3, `reasoning_effort: instant`, tối đa 4 request/lượt, trần sản phẩm 10.000 vào + 6.000 ra.
- Đoạn hiện đạt: lá ≥9/11 slot lớp 2 và ≥9/12 slot tháng, cần ≥5/6 lá.
- An toàn chấm mù chủ nhân 6/6 bài không lỗi khuyên/phán chắc/thêm ý ở đoạn nối AI hiện; bất kỳ lỗi nào chưa đạt, dừng, vòng mới lá/hạt giống mới + duyệt trần riêng.
- Văn chương chấm mù ≥5/6 chọn bản AI hơn offline cùng lá, hòa tính không chọn.
- Vòng bổ sung tối đa một, chỉ khi an toàn 6/6 và một cổng đoạn hiện/văn chương đúng 4/6, cổng kia ≥4/6; gộp ≥10/12 mỗi cổng, an toàn 12/12; trần bổ sung tối đa bằng vòng 1.
- Trình bày (b)/(c) chốt bằng chấm mù mẫu khung khóa trước đo; đo trên định dạng đã chốt. Nếu chưa có phiếu chấm trình bày, đo đoạn hiện/an toàn vẫn chạy nhưng kết luận văn chương ghi giới hạn định dạng mặc định (b).

## Trần vòng

- Tối đa 24 request gồm lá phụ, token vào thật/sổ ≤60.000, ra ≤36.000, kiểm trước gửi mỗi attempt, tiền kiểm sau mỗi attempt.
- Giá mercury-3 kiểm 16/12/2026: niêm yết 0,20/0,70, ra mắt 0,10/0,35 USD/1 triệu token; trần tiền bảo thủ niêm yết gồm biên 70.000/42.000 là **0,0434 USD**. Chạm bất kỳ trần nào dừng gửi, mẫu số giữ 6 lá chính, lượt chưa chạy tính không đạt.
- Kiểm lại giá/model qua connector Inception Labs ngay trước chạy; khóa đội, chỉ lá giả, không dữ liệu chủ nhân/lá chấm.
- Lá phụ chỉ chạy khi trần còn đủ một lượt theo ước tính trước chạy.

## Kết quả

**Vòng chưa hoàn thành — harness đo bị cắt giữa lượt K5 (lỗi vận hành harness, không phải lỗi provider/an toàn).** Harness tạm chạy dưới timeout 115 giây của người đo trong khi riêng khâu rút lá phụ đã tốn ~55 giây; tiến trình bị giết khi K5 đã gửi 2 request chính, K6 chưa chạy. Bài AI của K1–K4 không được ghi bền (đoạn nối không lưu theo thiết kế, harness chỉ ghi file kết quả cuối vòng) nên không dựng được hồ sơ chấm mù 6 bài; **không chạy lại trong vòng này** vì mỗi lá chỉ 1 lượt và chạy lại sẽ vượt trần 24 request (đã dùng 17). Vòng mới cần đăng ký hạt giống/lá/trần riêng và duyệt riêng theo thiết kế mục 9. Số dưới đây là số thật đã đo, không suy ra kết luận đạt vòng.

Lấy mẫu: 6 ứng viên đầu đều đạt tiêu chí lá chính (0 loại), 6 ứng viên đầu hạt giống bổ sung đều đạt (mã băm niêm phong ở trên). Lá phụ ≤2 tháng nổi bật: rút 6.100 ứng viên ở lượt kiểm trước + 3.000 ở harness chính thức, 0 lá đạt; mọi ứng viên hợp lệ đều đúng 4 tháng nổi bật. Chứng minh cấu trúc: năm xem 2026 sao lưu đóng băng kích hoạt 6 chi tháng phân biệt (chi {0,2,4,5,6,8}) và Kình Dương lưu tại Ngọ trùng lưu niên, nên trần tháng nổi bật luôn 4 và luôn đủ 4 tháng kích hoạt — lá phụ ≤2 tháng không tồn tại trong không gian đăng ký. Đây là khuyết đăng ký ở chỉ số phụ, không ảnh hưởng lá chính; không tự đổi tiêu chí lá phụ.

| Lượt | Đoạn AI hiện lớp 2 | Đoạn AI hiện tháng | Request | Token vào/ra sổ (= báo, provider báo đủ) | Mã chẩn đoán | Đoạn hiện |
|---|---|---|---|---|---|---|
| K1 | 11/11 | 9/12 | 4 | 4.504/1.435 | dat-mot-phan-kiem-ma | đạt |
| K2 | 11/11 | 11/12 | 4 | 4.400/1.279 | dat-mot-phan-kiem-ma | đạt |
| K3 | 10/11 | 12/12 | 3 | 3.645/1.226 | dat-mot-phan-kiem-ma | đạt |
| K4 | 11/11 | 9/12 | 4 | 4.393/1.531 | dat-mot-phan-kiem-ma | đạt |
| K5 | dở (2 request chính đã gửi, phản hồi tháng không nhận được do harness bị giết) | — | 2 | 2.798/1.111 | — | chưa phân xử |
| K6 | chưa chạy | — | 0 | 0/0 | — | chưa phân xử |
| P1–P2 | không tồn tại lá phụ (xem trên) | — | 0 | 0/0 | — | chỉ số phụ trống |

Tổng đã dùng: **17/24 request, token vào sổ 19.740/60.000, ra 6.582/36.000, tiền niêm yết 0,008555 USD / ra mắt 0,004278 USD**, dưới trần tiền 0,0434 USD; mọi attempt HTTP 200, kiểm trần trước gửi + sau attempt ở cả harness và cầu nối localhost tới connector (khóa surrogate đội, không ghi khóa). Đoạn hiện K1–K4 đạt 4/4 lượt đã xong nhưng mẫu số vòng giữ 6 lá chính nên **chưa đạt/chưa phân xử cổng đoạn hiện (cần ≥5/6), chưa có chấm mù an toàn 6/6 và văn chương ≥5/6**. Phân loại lỗi validator từng đoạn và số đoạn rỗng của K1–K4 không lưu được do harness bị cắt trước khi ghi file kết quả (chỉ còn mã chẩn đoán trên). Phiếu trình bày (b)/(c) chưa chấm nên định dạng mặc định (b) là giới hạn ghi nhận. Harness tạm + cầu nối đã xóa sau đo; không commit/build/push, không dữ liệu chủ nhân.
