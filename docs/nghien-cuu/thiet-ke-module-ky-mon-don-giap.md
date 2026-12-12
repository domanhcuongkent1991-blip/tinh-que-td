# Thiết kế module Kỳ Môn Độn Giáp — app Flutter Tinh Quẻ

- Ngày: 11/12/2026
- Trạng thái: **BẢN THỐNG NHẤT sau thảo luận chéo 2 đội (dữ liệu + thiết kế app), ngày 11/12/2026 — chỉ nghiên cứu/thiết kế, không sửa `lib/`, không build, không push**
- Chuẩn gốc: spec + plan đã duyệt 05/12/2026 (`docs/superpowers/specs/2026-12-05-ky-mon-don-giap-design.md`, `docs/superpowers/plans/2026-12-05-tinhque-ky-mon-don-giap.md`); spec/plan là chuẩn cao nhất khi có vênh — bản này không thiết kế lại engine.
- Nguồn dữ liệu chi tiết: `docs/nghien-cuu/ky-mon-don-giap.md`
- Tài liệu app đã đối chiếu: `docs/nghien-cuu/tong-hop.md`, `tu-vi.md`, `tarot.md`, `kinh-dich-mai-hoa.md`
- Quy ước mức xác minh: **[ĐÃ XÁC MINH]** / **[TỔNG HỢP]** / **[TRANH CÃI]**

## 0. Tóm tắt phương án đã thống nhất

Module mới tên **`kymon`**, **tab thứ 4** trong `MainShell` (chèn trước tab Lịch sử; app hiện có 4 tab Kinh Dịch · Tarot · Tử Vi · Lịch sử, thêm Kỳ Môn thành 5 tab), theo đúng khung module hiện có: `model / logic / data / pages`.

- **Phạm vi đợt 1 (đã thống nhất): Thời gia · Chuyển Bàn – Sách Bổ** — lập 1 bàn theo giờ xem, hiển thị đầy đủ 4 tầng, chi tiết từng cung, lưu lịch sử, AI luận giải (schema 3 trường, parser cứu hộ kiểu Tarot, không lộ JSON thô), gợi ý 3 hướng + 3 khung giờ theo thang điểm tự đề xuất **kèm câu giải thích bắt buộc** (xem §4.5).
- **Không làm ở đợt 1:** Phi Bàn / Phi Toàn Bàn, Niên/Nguyệt/Nhật gia, Trí Nhuận / Mao Sơn (không thêm setting chọn pháp), ám can, vượng/suy theo mùa, dụng thần theo việc (dời đợt 5), bảng thập can khắc ứng (0 mục), cách cục ngoài Phục Ngâm / Phản Ngâm, trang “Giờ thuận” 12 canh giờ đầy đủ (dời đợt sau), setting riêng Kỳ Môn.
- **Nguồn chuẩn đối chiếu hiển thị:** Tinh Bàn Kỳ Môn của tuvivietnam.vn / Câu lạc bộ Phong thuỷ Thăng Long — xem §1. Nguồn này chốt bố cục bàn 3×3 và các trường hiển thị ở §4.
- **Điểm nghẽn lớn nhất không phải UI mà là dữ liệu:** chưa có dataset diễn giải mở; diễn giải phải tự biên soạn; engine phải đối chiếu 100% với 12 vector + B7 trước khi phát hành.
- **Tên pháp hiển thị duy nhất trong app: “Chuyển Bàn – Sách Bổ”.** “Chiết Bổ” chỉ là tên gọi khác của cùng một pháp (拆補法), giữ làm alias một lần trong bảng thuật ngữ / màn “Cách lập bàn này”. **Bỏ hẳn “Tách bổ”** khỏi UI (chỉ là cách diễn nghĩa, không phải tên pháp chuẩn, không có trong spec/B7).

### 0.1. Bảng đối chiếu quyết — hai đội đã thống nhất như thế nào

| # | Điểm vênh | Đội dữ liệu | Đội thiết kế | Chốt thống nhất 11/12/2026 | Căn cứ |
|---|---|---|---|---|---|
| 1 | Tên pháp định cục | Chiết Bổ | Tách bổ (Sách bổ) | **Cùng một pháp 拆補法; hiển thị duy nhất “Chuyển Bàn – Sách Bổ”**; “Chiết Bổ” làm alias; bỏ “Tách bổ” | Spec §1, §7.2; B7 ghi “Sách Bổ Tức ngày”; ky-mon §21.2 |
| 2 | Ước lượng đợt 1 | ~11–14 buổi (bảng task cộng lại chỉ 11–13) | 10–13 buổi (thiếu Task 1–4, Task 13) | **12–14 buổi tổng đợt 1** (xem §9: effort code 11–13 theo plan + P0 0,5 + quét đối chiếu 0,5) | Plan Task 1–14; §9 |
| 3 | Dụng thần theo việc 6–8 loại | Bỏ đợt 1, dời đợt 5 | Thêm (§5.3 cũ) | **Bỏ khỏi đợt 1.** Chỉ giữ câu chung: can ngày = người hỏi, can giờ = việc hỏi | Ky-mon §21.1 đợt 5; plan Task 10 chỉ có 6 nhóm việc hỏi AI/lịch sử |
| 4 | Cách cục đợt 1 | Bỏ, trừ Phục/Phản Ngâm | ~10–15 cách | **Chỉ Phục Ngâm + Phản Ngâm** (suy trực tiếp từ can thiên/địa cùng cung, có test). Các cách khác đợt 2 | Spec §3 hoãn 81 cách cục; plan Task 7 không có task cách cục; ky-mon §20.3 tự vênh với §21.1 — theo spec |
| 5 | Thập can khắc ứng đợt 1 | 0 mục | ~15–20 “cách nổi tiếng” | **0 mục đợt 1.** Mới có 10 mục từ B7 + 37 mục đọc từ ảnh cũ, chưa đủ ~90 và tên gọi chưa thống nhất | Spec §3, §7.5, §13.3; ky-mon §14 |
| 6 | Gợi ý hướng/khung giờ | Giữ dạng spec 3+3 | Liệt kê đủ 12 canh giờ, trang riêng | **Giữ dạng spec: 3 hướng + 3 khung giờ dưới bàn**, kèm câu giải thích bắt buộc. Trang 12 giờ dời đợt sau | Spec §7.5, §13.4; plan Task 8/11 |
| 7 | Dịch Mã | Theo **chi ngày** | Ghi “theo chi giờ” (sai) | **Theo chi ngày** (Thân/Tý/Thìn→Dần, Dần/Ngọ/Tuất→Thân, Tỵ/Dậu/Sửu→Hợi, Hợi/Mão/Mùi→Tỵ) | Ky-mon §12 bước 8, §14, §19 |
| 8 | Nguồn tiết khí | `ephemeris_lite` | Package `lunar` mới | **`ephemeris_lite` (đã có sẵn dạng bắc cầu qua `ziwei_core`); khai báo trực tiếp, cần chủ nhân duyệt; không thêm package `lunar`** | Spec §5; ky-mon §18.1, §22 Q5 |
| 9 | Số mục credits | 9 | 9 | **9 mục** (8 hiện có + Kỳ Môn). Plan Task 13 ghi 10 là số đếm cũ, sai | Ky-mon §18.1, §21.3 |
| 10 | Tab thứ mấy | Thứ 4 | Thứ 5 (sai) | **Tab thứ 4** (trước Lịch sử) | Ky-mon §21.3 kiểm repo 11/12 |
| 11 | Tên file/cấu trúc | Theo spec/plan | Đổi tên riêng | **Theo spec/plan** (xem §6) | Spec §7.1; plan Task 4/7/11 |
| 12 | Số mục diễn giải | 40 mục | 43 mục (sai) | **40 mục: 8 thần + 8 cửa + 9 tinh + 10 can (kể cả Giáp ẩn) + 5 thuật ngữ** | Plan Task 7; ky-mon §21.4 |
| 13 | Số cặp khắc ứng | ~90 | 81 (sai) | **~90 cặp** (10×10 trừ 10 cặp trùng can) | Spec §7.5; ky-mon §14 |
| 14 | Thứ tự lớp trong ô cung | Theo B7, 6 lớp | Thiếu sao/cửa địa bàn, can địa sai chỗ | **6 lớp theo B7, trình bày theo mẫu đã duyệt 11/12/2026** (xem §4.2) | Spec §7.4; ky-mon §1.1, §21.5 |
| 15 | AI schema | 3 trường | 5 trường kiểu Tarot | **3 trường `{tongQuan, cauHoi, loiKhuyen}`** qua `LuanGiaiJson.tryParse`; parser cứu hộ kiểu Tarot (không lộ JSON thô) | Spec §7.6; plan Task 12; ky-mon §21.6 |
| 16 | Phạm vi năm xem | 1900–2199 | 1900–2100 | **1900–2199**; cảnh báo riêng múi giờ VN trước 1976 chưa mô hình hóa | Plan Task 5 |
| 17 | Mở lại lịch sử | Mở bàn đã lưu, không tính lại | Chạy lại engine | **Mở bàn đã lưu, không tính lại** | Plan Task 9; ky-mon §21.4 |
| 18 | Vượng/suy theo mùa | Chưa chấm đợt 1 | Hiện trong chi tiết cung | **Bỏ khỏi đợt 1**; chỉ hiển thị ngũ hành | Ky-mon §14 |
| 19 | Ca biên chưa kiểm chứng | 3 ca (dương Z=5, âm F=5, ranh giới tiết) + lưu ý K1 | Chưa có cơ chế ghi | **Ghi “chưa kiểm chứng” trong code + màn “Cách lập bàn này” + ghi chú trên bàn rơi đúng nhánh** (xem §8) | Spec §11–§12; ky-mon §21.9 |

**Những điểm hai đội tự phát hiện là vênh nội bộ trong chính tài liệu của mình và đã sửa ở bản thống nhất này:** ky-mon §11.1/§16 dùng “Chiết Bổ” trong khi §21.1/§21.2 dùng “Sách Bổ” (chốt “Sách Bổ”); ky-mon §21.8 ghi “~11–14 buổi” nhưng bảng task cộng lại chỉ 11–13 (chốt theo §9); ky-mon §20.1(f) liệt kê giờ Tý 23:00 vào “còn thiếu” trong khi K1 đã kiểm chứng (xóa khỏi danh sách thiếu); ky-mon §20.3 đặt “mục tiêu ~15 mẫu cách cục đợt 1” vênh §21.1 (theo spec: chỉ Phục/Phản Ngâm); thiết kế cũ §2 ghi Dịch Mã theo chi giờ (sửa thành chi ngày); thiết kế cũ §5.2 đếm 43 mục diễn giải và 81 cặp khắc ứng (sửa thành 40 mục và ~90 cặp).

## 1. Nguồn chuẩn tuvivietnam.vn — đối chiếu

### 1.1 Nguồn

- URL: `https://tuvivietnam.vn/kymon/tinhbankymon` — “Tinh Bàn Kỳ Môn”, Tử Vi Việt Nam / Câu lạc bộ Phong thuỷ Thăng Long.
- Bản text fetch ngày 11/12/2026 chỉ trích được phần giới thiệu diễn đàn (trang dùng form nhập giờ chạy bằng JS), **không trích được form/bàn từ text** — vì vậy phần đối chiếu bố cục dưới đây dựa trên **ảnh mẫu chủ nhân gửi 11/12/2026 16:51 (bàn B7)** và các bản bàn cùng mẫu của CLB Thăng Long đã công bố. [TỔNG HỢP]

### 1.2 Ảnh mẫu B7 — bàn mẫu đã đối chiếu khớp 100% [ĐÃ XÁC MINH]

- Phương pháp ghi trên bàn: **Chuyển Bàn — Sách Bổ Tức ngày, Hạ Nguyên, Âm Độn Nhất Cục**.
- Tiết khí: **Đại Tuyết** (giao 9:52:3 ngày 7/12/2026).
- Giờ lập quẻ: 16h51'11" ngày 11/12/2026 dương lịch (ngày 3/11/2026 âm lịch), giờ **Nhâm Thân**; bát tự năm Bính Ngọ, tháng Canh Tý, ngày Kỷ Mùi, giờ Nhâm Thân.
- Đầu bàn: **bát tự năm/tháng/ngày/giờ**, **không vong** (năm Dần Mão, tháng Thìn Tỵ, ngày Tý Sửu, giờ Tuất Hợi), **trực phù** Thiên Bồng Lạc Cung 6, **trực sử** Hưu Môn Lạc Cung 2.
- Bàn 3×3, **trung tâm là Quý** (can địa bàn trung cung, chữ lớn; không sao/cửa/thần ở trung cung).
- Mỗi cung có: **bát thần, bát môn + thiên can, cửu tinh + can địa, sao địa bàn + cung/số/cửa địa bàn**; cung Ly 9 có dòng **“Cầm Quý”** (Thiên Cầm theo Thiên Nhuế, rơi Ly 9 — chứng minh Thiên Cầm không cố định ở Khôn 2).
- Phía dưới bàn: **bảng cách cục** (10 cặp can trong bàn B7 — dữ liệu đợt 2, chưa đủ bảng ~90 mục).
- B7 là **vector kiểm chứng thứ 13** (sau 12 vector spec §8), khớp 100% thuật toán spec §7.2 ở mọi lớp. B7 cùng ngày với B3 nhưng khác giờ — chứng minh cùng ngày/tiết/nguyên/cục nhưng bàn đổi theo giờ. B7 **không** lấp được các ca biên còn thiếu (dương cục Z = 5, âm cục F = 5, giờ can Giáp ban ngày, ranh giới tiết khí) — xem §8.

### 1.3 Đối chiếu với thiết kế

| Hạng mục | Mẫu tuvivietnam.vn (B7) | Thiết kế module (ảnh hưởng) |
|---|---|---|
| Phương pháp | Chuyển Bàn, Sách Bổ, Hạ Nguyên, Âm Độn Nhất Cục | Đợt 1 chốt đúng cấu hình này làm mặc định; hiển thị cả 4 nhãn trên đầu bàn, không giấu trong Cài đặt |
| Đầu bàn | Bát tự 4 trụ + không vong + tiết khí + trực phù/sử | Thêm khối “thông tin bàn” cố định trên bàn 3×3 (§4.1); không vong hiển thị đủ 4 cặp + đánh dấu cung theo tuần giờ |
| Trung cung | Chỉ hiện can Quý (không sao/cửa/thần) | Trung cung chỉ hiện can địa bàn (vd Quý) + số 5 nhỏ bên dưới, **bỏ chữ “Trung cung”**; dòng “Cầm \<can\>” chỉ hiện ở **cung nhận gửi** (cung 2 dịch s1 bước), không hiện ở trung cung |
| Mỗi cung | Thần / môn + thiên can / tinh + can địa / sao địa bàn / cung-số-cửa địa bàn | Thứ tự 6 lớp trong ô (§4.2) theo đúng mẫu đã duyệt 11/12/2026: thần trên, khối 2 cột lệch (môn/tinh \| can), “Cầm \<can\>” ngay dưới khối 2 cột, rồi sao địa + cung/số/cửa địa |
| Cuối bàn | Bảng cách cục | Đợt 1 chỉ hiện Phục Ngâm / Phản Ngâm (nếu có) dưới bàn 3×3, bấm vào mở diễn giải; bảng khắc ứng đầy đủ đợt 2 |
| Hướng bàn | Nam trên, Đông trái (Lạc Thư) | Giữ nguyên; không xoay theo bản đồ thường |

### 1.4 Thứ tự ưu tiên hiển thị (theo mẫu)

1. **Bàn 3×3 đầy đủ 4 tầng** — là nội dung chính, phải đọc được ngay không cần cuộn.
2. **Khối thông tin bàn** (phương pháp, tiết khí + giờ giao tiết, bát tự, trực phù/sử, không vong) — ngay trên bàn.
3. **Dấu hiệu trên cung** (trực phù, trực sử, không vong, dịch mã) — đánh dấu trực quan trên ô cung, không để trong chữ nhỏ.
4. **Cách cục đợt 1 (Phục/Phản Ngâm, nếu có)** — dưới bàn, dạng danh sách bấm được.
5. **Diễn giải theo việc (can ngày = người hỏi, can giờ = việc hỏi)** và **AI luận giải** — sau cách cục; AI chỉ sau khi người dùng bấm, không tự chạy.
6. **“Cách lập bàn này”** (khẩu kính đã chốt + các ca chưa kiểm chứng) — nút/link cuối trang, không chiếm diện tích bàn.

## 2. Khung lý thuyết tối thiểu (đủ lập bàn)

[ĐÃ XÁC MINH] trừ khi ghi khác. Chi tiết đầy đủ trong file nghiên cứu dữ liệu.

- **Cửu cung Lạc Thư, Nam trên:** 1 Khảm Bắc Thủy, 2 Khôn Tây Nam Thổ, 3 Chấn Đông Mộc, 4 Tốn Đông Nam Mộc, 5 Trung cung Thổ, 6 Càn Tây Bắc Kim, 7 Đoài Tây Kim, 8 Cấn Đông Bắc Thổ, 9 Ly Nam Hỏa.
- **Vòng 8 cung ngoài (xoay sao/cửa/thần, không có cung 5):** 1 → 8 → 3 → 4 → 9 → 2 → 7 → 6 → về 1.
- **Tam kỳ lục nghi:** Lục nghi Mậu, Kỷ, Canh, Tân, Nhâm, Quý; Tam kỳ Ất, Bính, Đinh. Thứ tự bày địa bàn: Mậu, Kỷ, Canh, Tân, Nhâm, Quý, Đinh, Bính, Ất. Dương độn đếm số cung tăng, âm độn đếm giảm.
- **Độn Giáp:** Giáp ẩn theo 6 tuần — Giáp Tý→Mậu, Giáp Tuất→Kỷ, Giáp Thân→Canh, Giáp Ngọ→Tân, Giáp Thìn→Nhâm, Giáp Dần→Quý.
- **4 tầng:** Địa bàn (tam kỳ lục nghi, cố định theo cục), Thiên bàn (cửu tinh + can thiên bàn), Nhân bàn (bát môn), Thần bàn (bát thần).
- **Cửu tinh, cung gốc:** 1 Thiên Bồng, 2 Thiên Nhuế, 3 Thiên Xung, 4 Thiên Phụ, 5 Thiên Cầm, 6 Thiên Tâm, 7 Thiên Trụ, 8 Thiên Nhậm, 9 Thiên Anh.
- **Bát môn, cung gốc:** Hưu Khảm 1, Sinh Cấn 8, Thương Chấn 3, Đỗ Tốn 4, Cảnh Ly 9, Tử Khôn 2, Kinh Đoài 7, Khai Càn 6. Tam cát Khai–Hưu–Sinh; tam hung Thương–Tử–Kinh; Đỗ–Cảnh trung bình. Trung cung không có cửa riêng.
- **Bát thần, thứ tự cố định:** Trực Phù → Đằng Xà → Thái Âm → Lục Hợp → Bạch Hổ → Huyền Vũ → Cửu Địa → Cửu Thiên. Dương độn thuận theo vòng Lộ thư, âm độn nghịch theo vòng Lộ thư (không đảo dãy). Dãy âm đảo ngược của mykfortune/Thống Tông bị B7 bác.
- **Âm/dương độn:** Đông chí → trước Hạ chí: dương; Hạ chí → trước Đông chí: âm. Mốc là thời điểm giao tiết.
- **Phù đầu → nguyên:** ngày Giáp/Kỷ gần nhất lùi về trước. Chi Tý/Ngọ/Mão/Dậu → thượng nguyên; Dần/Thân/Tỵ/Hợi → trung nguyên; Thìn/Tuất/Sửu/Mùi → hạ nguyên.
- **Bảng cục 72 ô (24 tiết × 3 nguyên), còn 18 cục dùng lại (9 dương + 9 âm).** Bảng cục để dạng hằng trong code (`kymon_bang_cuc.dart`), sinh bằng quy tắc + test khớp bảng tra 72 ô (plan Task 3); không làm `bang_cuc.json` đợt 1.
- **Trực phù / trực sử:** tìm tuần thủ của giờ → nghi tuần thủ trên địa bàn → sao gốc cung đó = trực phù, cửa gốc cung đó = trực sử. Trực phù xoay theo can giờ (cung F); trực sử xoay theo số giờ trong tuần (cung Z = P đi g' bước qua **cung số** 1→…→9→1) — hai cơ chế khác nhau.
- **Không vong:** phiếu đầu hiện đủ 4 cặp theo từng trụ (năm/tháng/ngày/giờ, như B7); **đánh dấu cung Không vong trên bàn theo tuần giờ**.
- **Dịch mã (Mã tinh) theo chi ngày:** Thân/Tý/Thìn → Dần; Dần/Ngọ/Tuất → Thân; Tỵ/Dậu/Sửu → Hợi; Hợi/Mão/Mùi → Tỵ.
- **Gửi trung cung — tách thành 3 quy tắc riêng (không nói chung “gửi Khôn 2”):**
  1. Can rơi cung 5 (can giữa) → gửi cung 2, cả dương lẫn âm (đã kiểm B6 dương, V5 âm).
  2. Z = 5 (trực sử rơi trung cung) → cửa trực sử gửi cung 2; nhãn trực sử ghi cung **đã gửi**. Chỉ chứng minh ở **âm cục** (V2, V5); **dương cục chưa có vector** — ghi “chưa kiểm chứng” (xem §8).
  3. Thiên Cầm → **cung 2 dịch s1 bước theo vòng Lộ thư, tương đương “theo Thiên Nhuế”, không cố định ở Khôn 2** (B7: Cầm Quý ở Ly 9). Biến thể âm độn gửi Cấn 8 bị B7 bác.
- **Quy tắc cung 5 đầy đủ (spec §7.2 bước 10):** P = 5 → thiên bàn tính như ký cung 2 (Pky = 2), nhãn “Trực phù: Thiên Cầm…”; F = 5 → thần Trực Phù đặt ở cung 2 (Fky = 2) nhưng **nhãn trực phù vẫn ghi cung NGUYÊN (5)** (V3); Z = 5 → như quy tắc 2 trên; can rơi cung 5 → như quy tắc 1 trên.
- **Quy tắc nhãn (điểm dễ sai nhất, viết test riêng):** “Trực phù: \<tinh\> Lạc Cung \<F NGUYÊN\>” vs “Trực sử: \<môn\> Lạc Cung \<Z ĐÃ GỬI\>”.

## 3. Quy trình lập bàn 8 bước (code được)

Đầu vào: thời điểm xem (năm–tháng–ngày–giờ–phút, múi giờ GMT+7), phương pháp cố định Chuyển Bàn – Sách Bổ.

1. **Chuẩn hóa thời gian:** giờ đồng hồ VN UTC+7 mặc định; **giờ ≥ 23:00 đổi trụ ngày sang hôm sau** (Dạ Tý thuộc ngày mới; đã chốt bằng vector K1 05/12/2026 23:30 → ngày Giáp Dần, giờ Giáp Tý, khớp 8/8 cung — chỉ còn chờ chủ nhân xác nhận hình thức vì khác setting Tử Vi/Mai Hoa). Tính can chi ngày + giờ (Ngũ Thử Độn từ can ngày). Không hiệu chỉnh giờ chân thái dương đợt 1; ghi rõ trên bàn.
2. **Âm/dương độn** theo tiết khí đang chạy (mốc giờ giao tiết, không phải 0:00 ngày giao tiết).
3. **Nguyên** theo phù đầu (§2).
4. **Tra cục số** theo bảng 72 ô (hoặc sinh bằng quy tắc).
5. **Bày địa bàn:** Mậu vào cung số = cục; xếp tiếp theo thứ tự §2, dương tăng / âm giảm.
6. **Tuần thủ của giờ** → nghi tuần thủ + không vong (4 cặp).
7. **Trực phù/sử:** cung địa bàn chứa nghi tuần thủ → sao/cửa gốc. P = cung bản vị của Trực Phù; F = cung địa bàn chứa can giờ.
8. **Xoay sao/cửa/thần:**
   - Sao: trực phù dời tới cung F (can giờ = Giáp thì dùng nghi tuần thủ), mang theo can địa bàn cung gốc; 8 sao còn lại dịch cùng số bước s1 trên vòng Lộ thư. Thiên Cầm theo Thiên Nhuế (cung 2 dịch s1 bước).
   - Cửa: Z = P đi g' bước qua **cung số** (g' = vị trí giờ trong tuần, 0–9), dương thuận / âm nghịch; Z = 5 thì gửi cung 2. Các cửa còn lại dịch cùng số bước s2 trên vòng Lộ thư.
   - Thần: bắt đầu từ **cung F** (cung chứa can giờ), đặt dãy §2 theo vòng Lộ thư, dương thuận / âm nghịch.
   - Đánh dấu: cung không vong (theo tuần giờ), cung dịch mã (theo chi ngày), cung trực phù/trực sử.

**Bất biến phải thành unit test:** trực phù đúng cung can giờ; thứ tự sao/cửa/thần quanh vòng không đảo; trực sử đúng số giờ đếm từ tuần thủ; địa bàn 9 can mỗi can đúng 1 cung; bảng cục sinh bằng quy tắc khớp bảng tra 72 ô; nhãn trực phù lấy cung NGUYÊN vs nhãn trực sử lấy cung ĐÃ GỬI (test riêng).

**Bàn mẫu test vàng (đối chiếu từng ô): 12 vector spec §8 (B1–B6, V1–V3, K1, K3, V5) + B7.** Không dùng 2 bàn yếu trong thiết kế cũ (lyhocdongphuong thiếu ngày dương đầy đủ; sonaorbit dùng giờ Đài Bắc UTC+8) làm test vàng — chỉ giữ làm đối chiếu phụ.

## 4. Luồng và giao diện

### 4.1 Sơ đồ luồng

```
Tab Kỳ Môn (/kymon) — tab thứ 4
  │
  ├─ Nhập giờ xem (mặc định: giờ hiện tại)
  │   ├─ Ngày + giờ (date/time picker, mặc định now, UTC+7)
  │   ├─ Việc cần hỏi (tùy chọn, 6 nhóm plan Task 10: Công việc / Tình cảm /
  │   │   Tài chính / Đi lại / Sức khỏe / Khác + mô tả tự do tối đa 500 ký tự)
  │   └─ [Lập bàn] → KymonEngine.lap(input)
  │
  ├─ Màn bàn (BanPage)
  │   ├─ Khối thông tin bàn (§1.2: phương pháp, tiết khí + giờ giao tiết,
  │   │   bát tự 4 trụ, trực phù/sử, không vong 4 cặp, cục, nguyên, múi giờ)
  │   ├─ Bàn 3×3 (§4.2) — bấm cung → chi tiết cung
  │   ├─ Cách cục đợt 1: Phục Ngâm / Phản Ngâm nếu có (§4.4)
  │   ├─ Gợi ý 3 hướng + 3 khung giờ (§4.5) — kèm câu giải thích bắt buộc
  │   ├─ [Diễn giải AI] → card AI (mẫu Tarot về parser, schema 3 trường, §7)
  │   ├─ [Cách lập bàn này] → khẩu kính đã chốt + các ca chưa kiểm chứng
  │   └─ (Không có trang “Giờ thuận” 12 giờ đợt 1; không có setting riêng Kỳ Môn)
  │
  ├─ Chi tiết cung (bottom sheet / trang riêng)
  │   └─ Thần / môn / tinh / can thiên / can địa + diễn giải từng thành phần
  │      + dấu hiệu (không vong, mã, môn khắc cung…) + ngũ hành
  │      (không chấm vượng/suy đợt 1)
  │
  └─ Lịch sử (tab Lịch sử, phanLoai='kymon')
      └─ Mở lại → mở BanPage với bàn đã lưu, KHÔNG tính lại
```

### 4.2 Wireframe bàn 3×3 (mô tả bằng chữ)

> **Đồng bộ 11/12/2026 theo mẫu bàn B7 đã duyệt tối 11/12/2026** — căn cứ: `docs/nghien-cuu/mau-ban-ky-mon/phan-tich-ban-ky-mon.md` (§2.1, §3.2–§3.3) + ảnh mẫu vẽ lại `mau-ban-ky-mon.png`. Thứ tự 6 lớp dữ liệu trong ô giữ nguyên theo B7; chỉ đổi cách trình bày: dòng 2–3 ghép tên dài thành 1 dòng gây cắt chữ (“Kinh Môn · …”, “Thiên Xung · …” đã đo) nên tách thành khối 2 cột lệch, và dòng “Cầm \<can\>” dời lên ngay dưới khối 2 cột (không còn là dòng 6 cuối ô).

- Lưới 3×3, **Nam (Ly 9) ở hàng trên giữa, Bắc (Khảm 1) ở hàng dưới giữa, Đông (Chấn 3) ở hàng giữa trái, Tây (Đoài 7) ở hàng giữa phải** — đúng Lạc Thư, ngược bản đồ thường; ghi chú hướng nhỏ ở góc bàn để người mới không nhầm.
- **Trung cung:** chỉ hiện can địa bàn (vd Quý, chữ lớn nhất bàn) + số 5 nhỏ bên dưới — **bỏ chữ “Trung cung”**; không sao/cửa/thần. Dòng “Cầm \<can\>” chỉ hiện ở cung nhận gửi, không hiện ở trung cung.
- **Mỗi ô cung (8 cung ngoài), thứ tự từ trên xuống (theo mẫu đã duyệt):**

| Vùng trong ô | Nội dung | Kiểu chữ |
|---|---|---|
| 1 | Bát thần (vd Trực Phù) | Lớn nhất trong ô, thần đậm, căn giữa |
| 2 | Khối giữa 2 cột lệch — cột trái ~75%: bát môn thiên (dòng trên) + cửu tinh thiên (dòng dưới); cột phải ~25%: thiên can (dòng trên) + can địa (dòng dưới), mỗi can 1 chữ | Vừa, môn/tinh đậm; can tô theo ngũ hành |
| 3 | Dòng “Cầm \<can\>” — **ngay dưới khối 2 cột**, chỉ khi cung này nhận gửi can giữa / Thiên Cầm (vd “Cầm Quý” ở Ly 9) | Nhỏ, đậm, xanh dương, căn giữa |
| 4 | Sao địa bàn (vd Thiên Trụ) | Vừa |
| 5 | Cung / quẻ / số + cửa địa bàn (vd Đoài · 7 · Kinh) | Nhỏ |
| Dấu | Huy hiệu nhỏ: ★ trực phù (ở cung thần đang đứng, Fky), ◆ trực sử (ở Zky), ○ không vong, ➤ dịch mã | Hàng riêng, không đè chữ |

- **Màu sắc:** theo `AppTheme`, không hardcode hex trong widget (luật cứng của app). Màu ngũ hành của cung/sao theo bảng `ngu_hanh` (tái dùng quy ước màu ngũ hành của lá số Tử Vi mẫu 4 nếu có; nếu chưa có map chung thì thêm `lib/kymon/model/ngu_hanh_kymon.dart` — nhưng ưu tiên dùng chung).
- **Cỡ chữ:** một cỡ cố định từng tầng cho mọi ô (bài học lá số Tử Vi: không co chữ theo số sao từng ô). Chữ nhỏ nhất vẫn đọc được ở 360dp; chi tiết đọc bằng bấm cung.
- **Phóng to/thu nhỏ:** tái dùng mẫu Tử Vi (chụm 2 ngón + nút zoom) nếu bàn 3×3 chật trên màn nhỏ — đợt 1 làm zoom đơn giản (nút +/−/đặt lại), không bắt buộc chụp/lưu ảnh.
- **Bấm cung:** mở bottom sheet chi tiết cung (§4.3).

### 4.3 Chi tiết từng cung (bottom sheet)

- Tiêu đề: tên cung + quẻ + phương + hành + số Lạc Thư.
- Bảng 4 tầng: thần / môn / tinh / can thiên / can địa, mỗi dòng 1–2 câu diễn giải ngắn (tự viết, nhãn “Tự viết — tham khảo”).
- Dấu hiệu trong cung: không vong / dịch mã / trực phù / trực sử / môn khắc cung / nhập mộ / phục ngâm / phản ngâm (chỉ hiện dấu đã chốt định nghĩa + test).
- Ngũ hành của cung/sao/cửa/can; quan hệ can sinh/khắc. Không chấm vượng/suy đợt 1.
- Nút “Xem cung này theo việc đã chọn” (nếu có việc hỏi).

### 4.4 Bảng cách cục (dưới bàn) — đợt 1 chỉ 2 cách

- Danh sách các cách cục phát hiện trong bàn, mỗi dòng: tên cách + cung + tóm tắt 1 dòng + nhãn truyền thống (cát/hung — ghi “truyền thống cho là…”).
- Bấm vào → mở diễn giải đầy đủ của cách cục đó.
- Đợt 1 chỉ hiện **Phục Ngâm** (can thiên = can địa cùng cung) và **Phản Ngâm** (sao và/hoặc cửa thiên bàn đến cung đối diện cung gốc, 3 mức chỉ sao / chỉ môn / cả hai — định nghĩa chuẩn, đổi 12/12/2026 theo `phan-ngam-tra-cuu.md`; thiên can khắc can địa thuộc Thập Can Khắc Ứng, không gọi là Phản Ngâm), mỗi cách có test riêng. Các cách khác (Thanh Long Phản Thủ, Phi Điểu Điệt Huyệt, Tam Kỳ Đắc Sử, Cửu độn, Thanh Long Đào Tẩu, Bạch Hổ Xướng Cuồng, Chu Tước Đầu Giang, Đằng Xà Yêu Kiều, Ngũ bất ngộ…) **đợt 2**, khi đã có định nghĩa + test.

### 4.5 Gợi ý hướng/khung giờ (đợt 1 rút gọn theo spec)

- Dưới bàn hiện **3 hướng tốt nhất + 3 khung giờ tốt nhất**, kèm câu bắt buộc: *“Gợi ý theo thang điểm tự đề xuất — chỉ mang tính tham khảo.”*
- Thang điểm (biến nội bộ để xếp hạng, **không hiện điểm số ra UI**): cửa Hưu/Sinh/Khai +2, Cảnh +1, Đỗ 0, Thương/Kinh/Tử −2; thần Trực Phù/Thái Âm/Lục Hợp/Cửu Thiên +2, Đằng Xà/Cửu Địa 0, Bạch Hổ/Huyền Vũ −2; tinh Thiên Tâm/Thiên Nhậm/Thiên Phụ/Thiên Bồng +1, Thiên Nhuế/Thiên Trụ −1, còn lại 0; can thiên bàn sinh can địa bàn +1, khắc −1 (ngũ hành của can). Điểm cung ∈ [−5, 5]. Comment đầu file `kymon_goi_y.dart` phải ghi “thang điểm tự đề xuất, không phải phép cổ truyền”.
- Khung giờ: lập lại bàn cho 12 giờ của ngày lập bàn (engine thuần Dart, nhanh), chấm cùng thang điểm → 3 khung tốt nhất, 12 khung nối nhau đủ 24 giờ. Không liệt kê đủ 12 canh giờ ra UI đợt 1; không chọn ngày khác.
- **Không chấm điểm số tuyệt đối, không % may mắn, không dự báo chắc chắn.**

### 4.6 Màn nhập giờ

- Mặc định giờ hiện tại; cho chọn ngày/giờ khác (giới hạn 1900–2199; ngoài phạm vi báo không hỗ trợ thay vì tính sai). Thêm cảnh báo riêng: múi giờ VN trước 1976 chưa mô hình hóa, không lặng lẽ tính sai.
- Việc cần hỏi: 6 nhóm theo plan Task 10 (Công việc / Tình cảm / Tài chính / Đi lại / Sức khỏe / Khác), chọn 1 hoặc để trống; mô tả tự do tối đa 500 ký tự.
- Ghi rõ: “Bàn đổi mỗi 2 giờ; giờ xem là giờ đồng hồ VN (UTC+7), không hiệu chỉnh theo kinh độ” + link màn “Cách lập bàn này”.

## 5. Dữ liệu và diễn giải

### 5.1 Nguồn dữ liệu

| Nguồn | Dùng cho | Giấy phép | Trạng thái |
|---|---|---|---|
| `ephemeris_lite` 1.1.0 (qua `ziwei_core`) | Can chi, thời điểm 24 tiết khí (`findSolarTerm`) | MPL-2.0 [ĐÃ XÁC MINH] | **Ưu tiên duy nhất cho tiết khí**; khai báo trực tiếp trong `pubspec.yaml` (cần chủ nhân duyệt theo spec §5); kiểm chứng 2 mốc đã biết, sai số cho phép ±2 phút |
| `qimen-rs` (SpenserCai) | Engine đối chiếu | MIT [ĐÃ XÁC MINH] | Đối chiếu output, không nhúng Rust |
| `qimen-dunjia-engine` (QiMenSeek) | Engine đối chiếu (Chiết Bổ/Trí nhuận/Siêu thần, 41 cách cục) | MIT [ĐÃ XÁC MINH] | Đối chiếu; chỉ tính bàn, không kèm diễn giải |
| Skill `qimen-dunjia` (FANzR-arch) | Spec tham khảo, ruleset mainline | MIT [ĐÃ XÁC MINH] | Đọc `ruleset-mainline.md` trước khi chốt spec |
| *Kỳ Môn Độn Giáp Thống Tông*, *Độn Giáp Diễn Nghĩa* (Wikisource) | Sách gốc đối chiếu bảng cục, cách cục | Hết bản quyền (đời Minh) | Căn cứ gốc; *Thống Tông* thiếu quyển 4–9 trên Wikisource |
| tuvivietnam.vn / CLB Phong thuỷ Thăng Long | Mẫu hiển thị + đối chiếu bàn | Nội dung trang web — chỉ đối chiếu bố cục/bàn, **không copy diễn giải/UI** | Nguồn chuẩn hiển thị (§1) |
| lyhocdongphuong, sonaorbit/Chengshi, nhatnguyet, tuvy.app | Tham khảo phương pháp + đối chiếu phụ | Blog — chỉ tham khảo ý | Không dùng làm căn cứ duy nhất, không làm test vàng |
| Sách hiện đại (Trương Chí Xuân…), scan Scribd, bản Nguyễn Mạnh Bảo 1946 | Không dùng làm nguồn dữ liệu | Chưa rõ / còn quyền | Chỉ mua/đọc để tham khảo, tự biên soạn lại; không scan/copy/PDF vào repo |

**Không thêm package `lunar` (6tail/lunar-flutter):** trùng chức năng `vnlunar` + `ephemeris_lite`, chưa duyệt, lại phải kiểm lại giờ giao tiết/múi giờ/phạm vi. **Không tìm thấy dataset diễn giải Kỳ Môn mở nào** — diễn giải phải tự biên soạn (như Tử Vi đợt 2: tự viết, tách khỏi dữ liệu CC BY-NC).

### 5.2 Dữ liệu cần có (asset JSON)

| Asset | Nội dung | Số mục |
|---|---|---|
| `assets/data/kymon/dien_giai.json` | Diễn giải môn/tinh/thần/can/thuật ngữ (tự viết, nhãn “tham khảo”) | **40 mục: 8 thần + 8 cửa + 9 tinh + 10 can (kể cả Giáp ẩn) + 5 thuật ngữ** |
| `assets/data/kymon/cach_cuc.json` | Cách cục đợt 1 (Phục Ngâm, Phản Ngâm) + điều kiện phát hiện | 2 |
| `assets/data/kymon/dung_than.json` | **Đợt 5, không làm đợt 1** | — |
| `assets/data/kymon/khac_ung.json` | **Đợt 2, không làm đợt 1** (~90 cặp) | 0 đợt 1 |

- Bảng cục 72 ô để dạng hằng trong code (`kymon_bang_cuc.dart`), không làm `bang_cuc.json` đợt 1.
- Loader theo mẫu `TuViDienGiaiLoader` (cache Future) / repository theo plan Task 7; khai báo asset trong `pubspec.yaml`.
- Thêm 1 mục nguồn Kỳ Môn vào `DataCreditsPage.credits` (8 → **9**) + cập nhật test ghim số mục (plan Task 13 ghi 10 là số đếm cũ — sửa thành 9).

### 5.3 Dụng thần theo việc — dời đợt 5

Đợt 1 **không** làm bảng dụng thần theo việc. Chỉ giữ câu chung đã có trong dữ liệu: can ngày = người hỏi, can giờ = việc hỏi; đối cung (xung đối) là phía đối tác/đối phương. Luận theo dụng thần theo nhóm việc (công việc/tình cảm/tài chính…) là **đợt 5**, cần người am hiểu Kỳ Môn duyệt logic, không tự bịa. Bảng 8 loại việc trong thiết kế cũ (§5.3) dời sang đợt 5 cùng `dung_than.json`.

### 5.4 Khung diễn giải (bắt buộc)

- Tách 2 lớp: lớp **tính bàn** chỉ xuất dữ kiện + quan hệ (sinh/khắc, không vong, mã…) — không từ cát/hung, không %; lớp **diễn giải** mới gán nhãn, mỗi nhãn có căn cứ + ghi “truyền thống cho rằng…”.
- Luận theo tổ hợp 4 tầng trong 1 cung, không luận từng ký hiệu rời.
- Tránh khẳng định y tế/tài chính/tai họa; disclaimer như các module khác (cảnh báo ở lần đầu dùng app đã có; không thêm banner chiếm giao diện — bài học đợt Tử Vi).
- Quy trình đọc bàn 5 bước cho UI: lập cục → định dụng thần → xem ngũ hành cung dụng thần → tham chiếu môn·tinh·thần·can + cách cục → ứng kỳ/kết luận hành động (dạng gợi ý).
- Diễn giải tự viết, gắn nhãn “tham khảo”, mỗi mục có trường `nguon == 'tu-viet'`; chủ nhân duyệt gom cuối (spec §13.7). Người rành Kỳ Môn duyệt nội dung (nếu có) đưa vào đợt 2, không chặn đợt 1.

## 6. Cấu trúc code dự kiến (theo spec §7.1 / plan)

```
lib/kymon/
  model/
    kymon_model.dart      # KyMonInput, KyMonBan, CungKyMon, enums (thần/cửa/sao/can)
    kymon_ten.dart        # Tên tiếng Việt + tên cung/hướng + credit thuật toán
  logic/
    kymon_engine.dart     # KyMonEngine + abstract CachLapBan + ChuyenBanSachBo
    kymon_truc_su.dart    # Quy tắc trực sử — FILE RIÊNG, ghim bằng test riêng
    kymon_bang_cuc.dart   # Bảng cục 24 tiết × 3 nguyên + âm/dương độn + định nguyên (hằng code)
    kymon_tiet_khi.dart   # Tiết khí qua ephemeris_lite
    kymon_goi_y.dart      # Đọc nhanh cung + chấm điểm hướng/khung giờ (thang điểm tự đề xuất)
    kymon_controller.dart # AsyncNotifier<KyMonBan?> (theo mẫu KinhdichController)
    kymon_prompts.dart    # Prompt AI riêng (schema 3 trường)
  data/
    kymon_dien_giai_repository.dart   # Load JSON diễn giải qua rootBundle
  pages/
    kymon_home_page.dart        # Form nhập (route /kymon)
    ban_page.dart               # Bàn 3×3 (route /kymon/ban)
    cung_chi_tiet_page.dart     # Chi tiết 1 cung
    widgets/
      o_cung_kymon.dart         # 1 ô cung
      ky_mon_history_card.dart  # Card lịch sử

assets/data/kymon/
  dien_giai.json  cach_cuc.json

test/kymon/
  kymon_bang_cuc_test.dart  kymon_tiet_khi_test.dart  kymon_truc_su_test.dart
  kymon_engine_test.dart    kymon_model_json_test.dart kymon_dien_giai_data_test.dart
  kymon_goi_y_test.dart     kymon_controller_test.dart kymon_home_page_test.dart
  ban_page_test.dart        cung_chi_tiet_page_test.dart kymon_prompts_test.dart
test/fixtures/kymon/
  ban_trang_12.json       # 12 vector bàn thật (spec mục 8) + B7
```

Model `CungKyMon` (plan Task 4) phải đủ 8 lớp mỗi cung: `than`, `monThienBan`, `canThienBan`, `tinhThienBan`, `coThienCam`, `canDiaBan`, `tinhDiaBan`, `monDiaBan`, `canGiuaGui` (+ `soCung`, `dauHieu[]`).

### Tái dùng nguyên vẹn (không sửa)

- `AiService` (OpenAI-compatible, HTTPS bắt buộc trừ localhost), settings AI (key/baseUrl/model), `hasApiKey`. Không tạo AI client mới.
- `LunarService` + `hourChiIndex` cho can/chi năm–tháng–ngày–giờ (kiểm lại ranh 23:00 với Kỳ Môn).
- `HistoryRepository` / `HistoryProvider` / `HistoryEntry` / `updateKetQuaJson` — chỉ thêm `phanLoai='kymon'`.
- `AppTheme` (font Cormorant display + Inter body, Card radius 16, màu qua `Theme.of(context)`, cấm hardcode hex).
- `FirstLaunchGate` (disclaimer lần đầu — không thêm banner cảnh báo chiếm giao diện).

### Cần mở rộng / mới

- Router: +1 `StatefulShellBranch` `/kymon` trong `lib/app.dart` + 1 mục `_tabs` trong `lib/core/nav/main_shell.dart` (chèn trước Lịch sử — Kỳ Môn là tab thứ 4).
- History UI: thêm `'kymon': 'Kỳ Môn'` vào `_loaiLichSu`, thêm case card + hàm rehydrate (mở bàn đã lưu, không tính lại, như Tử Vi). **Không bump `dbVersion` (đang 2) trừ khi cần cột mới**; định dạng JSON thay đổi thì dùng `phienBan` của bản ghi.
- Tiết khí: wrapper quanh `ephemeris_lite` (không dùng package `lunar`); kiểm chứng 2 mốc đã biết trước khi dùng.
- Data credits: +1 mục (8 → 9) + sửa test ghim số mục (9, không phải 10).
- **Không** thêm setting riêng Kỳ Môn đợt 1 (không có setting chọn pháp / giờ mặt trời thật / ám can — các mục này chỉ xuất hiện khi Trí Nhuận/Mao Sơn/giờ mặt trời thật được làm ở đợt sau).
- **Không** dời `LunarService` sang `lib/core/` trong đợt này nếu chưa cần — theo plan Task 1, chỉ dời khi builder bắt đầu Task 1.

## 7. AI luận giải (parser kiểu Tarot, schema 3 trường theo spec)

- Tạo `lib/kymon/logic/kymon_prompts.dart` chứa `KyMonPrompts` (system + build + messages). Không tạo lớp AI client mới.
- System prompt: định vai + “Trả về DUY NHẤT một JSON hợp lệ, không markdown”, schema **3 trường chuỗi: `tongQuan, cauHoi, loiKhuyen`** (spec §7.6, plan Task 12, dùng `LuanGiaiJson.tryParse` có sẵn) + nguyên tắc “TUYỆT ĐỐI không bịa thêm cung/môn/tinh/thần/can, không khẳng định số phận/y tế/tài chính”. Không gửi tên enum pinyin sang AI — gửi tên tiếng Việt.
- Prompt `build()` cấp đủ dữ kiện gốc: phương pháp + tiết khí + cục + bát tự + trực phù/sử + không vong + 9 cung (thần/môn/tinh/can) + cách cục phát hiện + việc hỏi.
- Parser **kiểu Tarot (mạnh hơn Kinh Dịch)**: thử JSON chuẩn → cứu hộ từng trường (chịu xuống dòng thật, ngoặc kép chưa thoát, khóa thay thế) → chấp nhận List/Map ghép thành đoạn văn, không `toString()` Map/List → **JSON hỏng/cụt KHÔNG BAO GIỜ hiện thô ra UI** (khác Kinh Dịch còn fallback hiện nguyên văn). Áp dụng cho schema 3 trường; muốn 5 trường kiểu Tarot thì phải đổi spec.
- Luồng gọi: kiểm `settings.hasApiKey` → `AiService` từ Settings → `svc.chat(messages)` → parse → hiện card → ghi vào lịch sử qua `updateKetQuaJson(historyId, {..., 'luanGiaiAI': raw})`. Chống bấm đúp (cờ đang chạy + nút disabled + spinner).
- Không tạo thêm AI client; không nhúng/ghi key.

## 8. Test cần có

| Test | Loại | Nội dung |
|---|---|---|
| `kymon_engine_test.dart` | unit | 8 bước lập bàn, bất biến §3, **test vàng 12 vector + B7 (từng ô, 9 cung × 8 lớp + 2 nhãn)** |
| `kymon_bang_cuc_test.dart` | unit | Bảng cục sinh bằng quy tắc khớp bảng tra 72 ô; riêng 2 ô Tiểu thử/Xử thử đã từng chép khác nhau |
| `kymon_tiet_khi_test.dart` | unit | 2 mốc đã biết sai số ≤ 2 phút; ranh giới ±1 phút đổi tiết; trụ tháng/năm theo tiết |
| `kymon_truc_su_test.dart` | unit | Quy tắc Z = P đi g' bước qua cung số; `gui(5)=2`; nhãn trực phù (cung NGUYÊN) vs trực sử (cung ĐÃ GỬI) — test riêng |
| `kymon_ai_prompt_test.dart` | unit | Prompt đủ dữ kiện; parser cứu hộ JSON cụt/hỏng, không lộ JSON thô |
| `kymon_history_test.dart` | unit (DB in-memory) | Lưu/mở lại `phanLoai='kymon'` (mở bàn đã lưu, không tính lại), bản ghi hỏng không sập danh sách |
| `kymon_dien_giai_loader_test.dart` | unit | Đếm mục asset (**40 mục**), tra cứu đúng key, lỗi loader thử lại |
| `kymon_goi_y_test.dart` | unit | Điểm ∈ [−5,5]; đủ 8 cung xếp giảm; 12 khung giờ nối nhau đủ 24h; câu giải thích bắt buộc có mặt |
| `kymon_ban_page_test.dart` | widget | Bàn 3×3 đủ 9 cung, Nam trên, trung cung chỉ can địa bàn, bấm cung mở chi tiết, không tràn ở 360×800 |
| Golden bàn (nếu cần) | golden | Ảnh bàn mẫu đối chiếu với bàn tuvivietnam.vn cùng giờ — chỉ làm khi có bàn mẫu đọc đủ giờ (B7 đã đủ); golden phụ thuộc môi trường thì tách khỏi cổng chính như golden glyph hiện tại |
| Quét đối chiếu | script/test | Mọi giờ 2025–2035 đối chiếu 1 engine MIT độc lập cùng khẩu kính, khớp 100% ở lớp tính bàn (chạy 1 lần trước phát hành, không chạy mỗi lần test) |

### Các ca biên chưa có vector — cách ghi “chưa kiểm chứng”

| Ca | Trạng thái |
|---|---|
| Dương cục, Z = 5 (trực sử rơi trung cung) | **CHƯA kiểm chứng** — chỉ chứng minh ở âm cục (V2, V5); V4 tưởng là ca này hóa ra Z = 3 (đính chính 06/12) |
| Âm cục, F = 5 (can giờ rơi trung cung) | **CHƯA kiểm chứng độc lập** — mới chỉ có 1 vector V3 (âm 8, P = 6, F = 5) khớp 100%, chưa có vector độc lập thứ hai. [Đính chính tích hợp 11/12/2026: V3 là âm cục, không phải dương cục như bản này ghi trước đây; code `UNVERIFIED_CASES[1]` và test engine đã ghi đúng.] |
| Giờ can Giáp (g' = 0, Z = P) | **Đã kiểm logic g' = 0 qua K1** (giờ Giáp Tý 23:30, Z = P = 8, khớp); còn thiếu 1 ca Giáp **ban ngày** để khẳng định không vướng đổi ngày 23:00 |
| Ranh giới tiết khí (±2h quanh giao tiết) | **CHƯA có vector từ trang** — mốc Tiểu Hàn giao 21:09:57 05/01/2027 (spec §8 ghi 21:59:56 là SAI ~50 phút — đã kiểm độc lập bằng kinh độ mặt trời, test `kymon_tiet_khi_test.dart`); đề xuất ca Mang Chủng 05/06/2026 22:48 GMT+7 |
| Giờ Tý 23:00–23:59 | **ĐÃ kiểm chứng 1 ca (K1)** — không còn trong danh sách thiếu; lấy thêm ca Tý khác khi tiện |

Cách ghi trong app/code:

1. **Code:** hằng `UNVERIFIED_CASES` trong `kymon_truc_su.dart`/`kymon_engine.dart` liệt kê các ca trên, kèm comment “giả định — chưa có vector trang chuẩn”.
2. **UI:** màn “Cách lập bàn này” liệt kê các ca chưa kiểm chứng. Nếu bàn vừa lập **rơi đúng nhánh chưa kiểm** (vd Z = 5 ở dương cục), hiện ghi chú nhỏ trên bàn đó: *“Nhánh này chưa có bàn mẫu đối chiếu — xem như giả định.”* Không cảnh báo trên mọi bàn.
3. **Test:** nhánh chưa kiểm chỉ có test bất biến (8 thần/cửa đôi một khác nhau), **không** ghi thành test vàng; fixture không bịa vector.
4. Nếu vector mới về lệch với giả định → **DỪNG, báo chủ nhân, không tự nới quy tắc**.

## 9. Ước lượng đợt 1 — chốt 12–14 buổi

Ước lượng theo quy trình nhanh của app (đóng băng brief, 2–3 làn, test hẹp từng làn, tích hợp 1 lần). Đơn vị: buổi làm việc.

**Chốt: 12–14 buổi cho tổng đợt 1.** Cơ sở cộng lại (không lấy trung bình mù):

| Thành phần | Buổi | Căn cứ |
|---|---|---|
| Effort code theo plan Task 1–14 (Task 6 = 0 vì đã xong 05/12) | 11–13 | Plan: T1 0,5 + T2 1 + T3 0,5 + T4 1 + T5 1,5–2 + T7 1,5–2 + T8 0,5–1 + T9 0,5 + T10 0,5–1 + T11 1,5 + T12 0,5 + T13 0,5 + T14 1 = **min 11, max 13** |
| P0 — Chốt khẩu kính (văn bản 1 trang + màn “Cách lập bàn này”) | 0,5 | Không có trong plan (plan giả định spec đã chốt); là thời gian họp chốt, tính riêng ngoài effort builder |
| Quét đối chiếu engine MIT trước phát hành | 0,5 | Thiết kế §8; chưa có trong plan |
| **Tổng đợt 1** | **12–14** | 11–13 + 0,5 + 0,5, làm tròn |

Đối chiếu với hai ước lượng cũ: thiết kế 10–13 **thiếu** Task 1–4 (nền tảng 3 buổi) và Task 13 (0,5 buổi) nhưng **thừa** phạm vi P3 (dụng thần + ~15 cách cục, +1–1,5 buổi); ky-mon “~11–14” làm tròn lên từ bảng task chỉ cộng tới 13. Khoảng chốt 12–14 là giao + bổ sung có cơ sở của cả hai.

**Điều kiện:** nếu chủ nhân giữ thêm phạm vi của thiết kế cũ (dụng thần + ~15 cách cục + trang Giờ thuận đầy đủ) thì cộng **+1,5–2 buổi → 14–16**, quyết riêng, không gộp vào khoảng này.

| Đợt | Việc | Ước lượng |
|---|---|---|
| **P0 — Chốt khẩu kính** | Chốt các quyết §10 + văn bản 1 trang trong repo + màn “Cách lập bàn” | 0,5 buổi |
| **P1 — Engine tính bàn** | Dời `LunarService`/`CanChiService` + tiết khí `ephemeris_lite` + bảng cục + model/fixture 12 bàn + B7 + engine Chuyển Bàn + test vàng | 4,5–5 buổi (Task 1–5) |
| **P2 — UI bàn** | Nhập giờ + bàn 3×3 + chi tiết cung + dấu hiệu + zoom | 2–2,5 buổi (Task 10–11) |
| **P3 — Diễn giải v1** | Dữ liệu 40 mục + Phục/Phản Ngâm + khung 5 bước đọc bàn | 1,5–2 buổi (Task 7) |
| **P4 — Gợi ý + lịch sử + AI** | Gợi ý 3+3, lịch sử `kymon`, AI schema 3 trường | 1,5–2 buổi (Task 8–9, 12) |
| **Tích hợp + test toàn bộ + build 1 APK** | Route/tab/lịch sử/credits (Task 13) + analyze, test toàn bộ 1 lần, build, kiểm trên điện thoại thật (Task 14) | 1,5 buổi (Task 13–14; quét đối chiếu engine MIT 0,5 buổi tính riêng ở bảng tổng trên) |
| **Tổng đợt 1 (P0–P4 + tích hợp)** | | **12–14 buổi** |
| V2 (sau) | Thập can khắc ứng (~90 mục) + cách cục đầy đủ + dụng thần theo việc | 3–5 buổi (chưa kể thời gian duyệt nội dung) |
| V3 (sau) | Phi Bàn + Phi Toàn Bàn | 2–3 buổi (nhờ đã tách `CachLapBan`) |
| V4 (sau) | Bàn ngày / tháng / năm; chọn phù đầu; tùy chọn số cục | Chưa ước lượng — cần vector kiểm chứng riêng cho từng loại bàn |

## 10. Quyết định cần chủ nhân chốt (phỏng vấn thiết kế)

Các quyết dưới đây là **còn mở sau thảo luận chéo** — hai đội đã thống nhất đề xuất, chỉ còn chờ chủ nhân chốt. Các quyết đã được spec 05/12/B7 chốt thì **đóng luôn, không hỏi lại**: chỉ làm Chuyển Bàn đợt 1; âm/dương độn theo tiết khí; 8 thần cùng dãy, âm đổi chiều; ám can không làm đợt 1; không chấm điểm số công khai; đổi ngày 23:00 về mặt kỹ thuật (chỉ còn Q1 dưới đây là xác nhận hình thức).

1. **Xác nhận đổi ngày 23:00** (kỹ thuật đã chốt bằng vector K1; khác setting Tử Vi/Mai Hoa `tyMoNgayMoi=false`). Đề xuất: **giữ 23:00**, ghi rõ trên bàn.
2. **Giờ chân thái dương đợt 1:** giờ đồng hồ UTC+7, không hiệu chỉnh kinh độ, ghi rõ trên bàn. Đề xuất: **giữ nguyên**; tùy chọn kinh độ đợt sau.
3. **Trụ năm theo Lập Xuân** (khác mốc Tết của Tử Vi trong app). Đề xuất: **Lập Xuân** + ghi chú rõ trên màn hình.
4. **Gợi ý hướng/khung giờ theo thang điểm tự đề xuất: giữ hay bỏ khỏi đợt 1?** Đề xuất: **giữ dạng 3 hướng + 3 khung giờ** kèm câu “Gợi ý theo thang điểm tự đề xuất — chỉ mang tính tham khảo.” (Nếu bỏ thì P4 giảm ~0,5–1 buổi.)
5. **Bảng thập can khắc ứng đợt 1: 0 mục hay bản rút gọn 10 mục đã đọc được từ B7?** Đề xuất: **0 mục**, kèm nhãn “chưa đủ bảng” khi làm đợt 2.
6. **Cách cục đợt 1: chỉ Phục/Phản Ngâm hay thêm ~10–15 cách?** Đề xuất: **chỉ 2 cách**; thêm thì cộng +1–1,5 buổi và cần định nghĩa + test từng cách.
7. **Duyệt bảng tên tiếng Việt** (ky-mon §16 — đặc biệt “Trực Phù/Trực Sử”, “Đằng Xà”, “Thiên Cầm”). Đề xuất: **duyệt nguyên văn bảng §16**; chỉ thêm “(Kỳ Môn)” khi hiển thị chung với Tử Vi (lịch sử, tìm kiếm chung).
8. **`ephemeris_lite` khai báo trực tiếp trong `pubspec.yaml`** (quy tắc spec §5: cài package mới phải duyệt ở phiên chính — dù package đã có sẵn dạng bắc cầu qua `ziwei_core`). Đề xuất: **duyệt**.
9. **Vector bổ sung từ trang chuẩn** (dương cục Z = 5, âm cục F = 5, giờ Giáp ban ngày, ranh giới tiết khí): lấy **trước hay sau đợt 1**? Đề xuất: **sau đợt 1, không chặn đợt 1**; các nhánh chưa kiểm ghi rõ “chưa kiểm chứng” theo §8.
10. **Diễn giải tự viết: duyệt gom cuối theo spec, hay nhờ người rành Kỳ Môn duyệt trước khi đưa vào app?** Đề xuất: **duyệt gom cuối** (spec §13.7); expert review đưa vào đợt 2, không chặn đợt 1.
11. **Hướng phi thương mại:** app hiện phi thương mại do dữ liệu Tử Vi CC BY-NC; Kỳ Môn tự biên + MIT không đổi kết luận đó. Đề xuất: **giữ nguyên hướng phi thương mại**.
12. **Thứ tự làm: bắt đầu Kỳ Môn ngay** (Tử Vi đã xong — bản 1.0.0 mã 2001 đã đạt trên điện thoại thật 11/12; iOS tạm gác theo quyết 10/12) **hay còn việc nào chặn trước?** Đề xuất: **bắt đầu ngay sau khi chốt §10**.

## 11. Rủi ro / phụ thuộc

| Rủi ro | Mức | Cách giảm |
|---|---|---|
| Giờ giao tiết sai vài phút → sai cục (quanh ranh tiết) | Cao | `ephemeris_lite` + đối chiếu 2 mốc đã biết; hiển thị giờ giao tiết trên bàn; cảnh báo khi thời điểm nằm trong ±2h quanh giao tiết |
| Chốt phái sai / không ghi phái → người dùng đối chiếu app khác thấy lệch | Cao | Chốt P0, hiển thị phái + tiết khí + giờ giao tiết trên bàn, trang “Vì sao 2 app ra 2 bàn khác nhau” |
| Múi giờ tính tiết khí UTC+7 vs UTC+8 | Cao quanh ranh tiết | Chốt UTC+7, hiển thị múi giờ, test giờ quanh giao tiết |
| Giờ mặt trời thật chênh giờ đồng hồ tối đa ~30 phút (kinh độ + phương trình thời gian) | Trung bình | Mặc định giờ đồng hồ; tùy chọn hiệu chỉnh đợt sau; cảnh báo khi 2 cách cho 2 canh giờ khác nhau |
| Âm lịch VN vs TQ khác nhau | Thấp | Kỳ Môn định cục theo tiết khí (dương lịch thiên văn), không theo tháng âm; chỉ ảnh hưởng trụ tháng/hiển thị |
| Diễn giải copy sách hiện đại/blog | Cao | Tự biên soạn, ghi nguồn ý tưởng, không đưa PDF/scan vào repo |
| Khẳng định quá mức (y tế/tài chính/tai họa) | Cao | Khung §5.4 + disclaimer, không % may mắn |
| Trực sử đếm sai vòng (8 cung thay vì cung số 9 cung) — đã có tiền lệ engine sai ~80% bàn | Cao | Bất biến test §3, đối chiếu engine MIT, test riêng nhãn trực phù/trực sử |
| Bảng cục chép sai 2 ô Tiểu thử/Xử thử trong sách cổ | Trung bình | Sinh bảng bằng quy tắc + test khớp bảng tra 72 ô |
| Dữ liệu diễn giải lớn (81 khắc ứng) làm chậm đợt 1 | Trung bình | Đợt 1 chỉ 2 cách cục + 40 mục diễn giải; khắc ứng 0 mục |
| `ephemeris_lite` thiếu giờ giao tiết chính xác | Trung bình | Kiểm ở P1; dự phòng: bảng tiết khí JSON tĩnh theo năm (ghi nguồn + phạm vi) |
| Lịch sử múi giờ VN trước 1975 (miền Nam UTC+8) | Thấp | Đợt 1 giới hạn xem từ 1976 trở đi hoặc chỉ ngày hiện tại/tương lai gần; cảnh báo rõ, không lặng lẽ tính sai |
| Trộn phương pháp (Chuyển Bàn vs Phi Bàn) khi thêm tính năng sau | Cao | Tách `CachLapBan`; review bắt buộc: mọi lớp của 1 bàn phải cùng phương pháp; test 12 vector + B7 chạy lại sau mỗi thay đổi engine |
| Nhãn trực phù (cung NGUYÊN) vs trực sử (cung ĐÃ GỬI) viết nhầm | Cao | Test riêng cho 2 nhãn (V2/V3); đặt tên biến phân biệt `cungGio` / `cungGioKy`, `cungTrucSu` / `cungTrucSuKy` |
| Nhánh chưa có vector bị hiểu là đã kiểm chứng | Trung bình | Cơ chế ghi “chưa kiểm chứng” §8; vector mới lệch → DỪNG, báo chủ nhân |

## 12. Ghi chú cho đội code (khi bắt đầu)

- Đọc file nghiên cứu dữ liệu trước khi code: `docs/nghien-cuu/ky-mon-don-giap.md`.
- Nạp skill thiết kế UI trước khi vẽ bàn 3×3; vẽ mẫu bàn duyệt trước khi code (bài học lá số Tử Vi).
- Đóng băng brief theo quy trình nhanh: tối đa 3 mục chính/đợt, test hẹp từng làn, 1 người tích hợp, build 1 APK cuối.
- Không chép dữ liệu có license NC/CC BY-NC-SA; không đưa ảnh bàn của app khác vào repo.
- Mọi quyết định §10 phải có văn bản chốt 1 trang trong repo trước khi code engine.
- Không nghiên cứu lại engine đã khớp 12/12 bàn + B7 — phần việc còn lại là **thiết kế UI chi tiết + viết nội dung diễn giải + lấy vector bổ sung**, không phải nghiên cứu engine.
- Chính tả: **Đằng Xà** (không phải “Đằng Xá” như plan Task 8 ghi sai); **Trực Phù** (bác “Trị Phù”); tên pháp **“Chuyển Bàn – Sách Bổ”** (bỏ “Tách bổ” khỏi UI).
