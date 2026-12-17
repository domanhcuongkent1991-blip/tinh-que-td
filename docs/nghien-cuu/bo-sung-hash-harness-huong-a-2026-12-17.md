# Bổ sung mã băm harness Hướng A — 17/12/2026 (lập trước lượt gọi đầu tiên)

Trỏ đăng ký gốc `docs/nghien-cuu/dang-ky-do-khung-khoa-huong-a-2026-12-17.md`
SHA-256 `87b50215768bb0b38ce3253f2a51b61012c8b95874af1d8398d283fcea411529`
(code `8f62fcfe…`); không sửa đăng ký gốc. Theo đăng ký, trước lượt
gọi đầu tiên ghi mã băm ba file đo:

- Harness tạm `test/tuvi/luan_sau/do_huong_a_harness_test.dart`
  SHA-256 `9f8b43a5a752cad8235ec088074550f64b982c93732b40c65fe489bf2ccb8b55`
  (lá A1–A6 đúng bảng đăng ký, mỗi lá 1 lượt `KhungKhoaAiService`
  sản phẩm qua `AiService` + cờ khung khóa, ghi JSON từng lá nguyên
  tử `/tmp/do-huong-a/la-Ax.json`; chạy khô dựng lá khớp bảng đăng
  ký: 11 slot lớp 2 + 4 slot tháng, `loiKiem` rỗng, baseline offline
  15/15 phân biệt từng lá; harness xóa sau đo).
- Cầu nối localhost `/tmp/do-huong-a/cau-noi.py`
  SHA-256 `3090b346a5b17ffe264fc9c388d90bfef937afe868290a1b7b461e41d6951c63`
  (kiểm giá/model qua `/models` + `/chat/completions/models` trước
  lượt đầu, kiểm trần 24 attempt/60.000 vào/36.000 ra/0,0434 USD
  trước attempt theo ước ký tự/1,9 + cấp ra + tiền dự kiến, ghi bền
  JSONL từng attempt flush+fsync `/tmp/do-huong-a/attempts.jsonl`,
  ghim `mercury-3`/temperature 0,3/`reasoning_effort: instant`,
  không redirect mang khóa, khóa do connector
  `custom.inceptionlabs` giữ).
- Phiếu/rubric GLM `/tmp/do-huong-a/cham-mu/rubric-phieu-glm.md`
  SHA-256 `6a5c7fec90a120be6935dce288e38a978e3da01bdd0dc2a3b0126b098fdf1da1`
  (rubric 5 tiêu chí, payload lọc `loai/phia/vai/yChinhRut` + đoạn
  X/Y từng slot, xáo ẩn nhãn hạt giống cố định, đáp án tách riêng;
  đóng băng trước gọi, chưa gọi GLM chấm trong nhiệm vụ đo này).

Kiểm GLM `glm-5.3-flash-free` trước vòng: model còn trong danh sách
TuansuAPI (179 model, đọc vô hại qua connector, không gọi chat);
response không có trường giá/số dư nên không kiểm được 0 phí qua
API; helper model ngoài `totals` neo `e61cd3b3…` đạt (25 request
tháng, tiền tháng ghi nhật ký 0,03300424 USD). Bằng chứng
`/tmp/do-huong-a/kiem-glm-truoc-vong.json`. Thấy trừ phí bất kỳ khi
kiểm sau vòng/trước chấm thì dừng ngay trình chủ nhân theo đăng ký.

Đính chính xáo (sau đo, trước khi chấm, chưa giám khảo nào thấy gói):
cách bit chẵn/lẻ cho cả 6 lá X=AI, không phải xáo hai chiều theo
đăng ký; đổi sang xếp lá theo SHA-256(hạt giống + mã lá), 3 đầu
X=AI, 3 sau X=offline. Rubric sửa đúng đoạn xáo, mã băm mới
`b03fe414470dd8a2550a28c40c536814389a00000c3693bbe989ec0daf7caa15`
thay `6a5c7fec…` ở trên; tiêu chí/trần/giám khảo không đổi.
