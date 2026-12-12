# Phân tích cách vẽ bàn Kỳ Môn của tuvivietnam.vn — học theo để sửa UI app

Ngày: 11/12/2026. Skill đã nạp: `uxui_pro_max`.
Ảnh đầu vào: app hiện tại `~/workspace/user/files/1000101710_0_ee9x.jpg` (bàn lúc 21:01),
mẫu tuvivietnam.vn `~/workspace/user/files/1000101711_1_ihib.jpg` (bàn mẫu B7, 16:51 ngày
11/12/2026, Chuyển Bàn – Sách Bổ, Hạ Nguyên, Âm Độn 1 cục).
Nguồn: https://tuvivietnam.vn/kymon/tinhbankymon

Dữ liệu bàn B7 (đã đối chiếu khớp 100% trong `ky-mon-don-giap.md` §1.1):

| Cung | Thần | Cửa thiên + can thiên | Sao thiên + can địa | Sao địa bàn — cung/số/cửa địa |
|---|---|---|---|---|
| Tốn 4 | Bạch Hổ | Kinh + Kỷ | Anh + Đinh | Thiên Phụ — Tốn 4 — Đỗ |
| Ly 9 | Lục Hợp | Khai + Ất | Nhuế + Kỷ | Thiên Anh — Ly 9 — Cảnh — "Cầm Quý" |
| Khôn 2 | Thái Âm | Hưu + Tân | Trụ + Ất | Thiên Nhuế — Khôn 2 — Tử |
| Chấn 3 | Huyền Vũ | Tử + Đinh | Phụ + Bính | Thiên Xung — Chấn 3 — Thương |
| Trung 5 | — | — | — | Quý (can giữa, chữ lớn) |
| Đoài 7 | Đằng Xà | Sinh + Nhâm | Tâm + Tân | Thiên Trụ — Đoài 7 — Kinh |
| Cấn 8 | Cửu Địa | Cảnh + Bính | Xung + Canh | Thiên Nhậm — Cấn 8 — Sinh |
| Khảm 1 | Cửu Thiên | Đỗ + Canh | Nhậm + Mậu | Thiên Bồng — Khảm 1 — Hưu |
| Càn 6 | Trực Phù | Thương + Mậu | Bồng + Nhâm | Thiên Tâm — Càn 6 — Khai |

Huy hiệu trên bàn B7: Tốn 4 ➤ Dịch mã; Khôn 2 ◆ Trực sử (Hưu Môn); Càn 6 ★ Trực phù
(Thiên Bồng) + ○ Không vong (giờ Tuất Hợi).

## 1. Vấn đề của app hiện tại (nhìn thấy trong ảnh)

### 1.1. Lỗi chính: chữ bị cắt "..." ở dòng 2 và dòng 3

Trong ảnh app, hầu như ô nào cũng cắt:

- Dòng 2 (bát môn thiên + thiên can): "Kinh Môn · ...", "Khai Môn · ...",
  "Hưu Môn · Kỷ" (may còn đủ vì "Kỷ" ngắn), "Tử Môn · Ca...", "Cảnh Môn · ...",
  "Đỗ Môn · N...", "Thượng Mô..." (Thương Môn).
- Dòng 3 (cửu tinh thiên + can địa): "Thiên Xung...", "Thiên Phụ · ...",
  "Thiên Anh · ...", "Thiên Nhậ...", "Thiên Bồng ...", "Thiên Tâm · ...".
- Dòng 1 (bát thần), dòng 4 (sao địa bàn), dòng 5 (cung · số · cửa địa) thì đủ chữ,
  vì mỗi dòng chỉ có 1 tên ngắn.

### 1.2. Nguyên nhân gốc — đã đo bằng số

Code ô cung hiện tại (`lib/kymon/pages/widgets/o_cung_kymon.dart`): 6 dòng xếp dọc,
mỗi dòng `maxLines: 1` + `overflow: TextOverflow.ellipsis`, cỡ chữ cố định 10.5–11.5sp.
Dòng 2 và dòng 3 mỗi dòng **ghép 2 tên dài + dấu " · "** vào 1 dòng.

Đo bằng font DejaVu Sans Bold (rộng hơn font hệ thống Android một chút nên số đo này
là chặn trên an toàn — nếu vừa với DejaVu thì vừa trên máy thật):

- Ô dùng được: màn 360dp → bàn ~328dp → mỗi ô ~109dp, trừ padding 12dp còn ~97dp
  (trên canvas 1080px tương đương ~336px, trừ viền/khe còn ~330px).
- Dòng ghép "Kinh Môn · Kỷ" ở 11sp ≈ 344px > 336px → **cắt chắc chắn**.
- Dòng ghép "Thiên Xung · Đinh" còn dài hơn → cắt.
- Tên đơn dài nhất "Thiên Nhậm" ở 11sp ≈ 222px — một mình nó đã chiếm 2/3 chiều rộng ô.

Kết luận: **không phải chữ quá to, mà là 2 tên dài bị nhét chung 1 dòng trong ô hẹp.**
Tăng hay giảm 0.5sp đều không cứu được — phải tách bố cục, không phải chỉnh cỡ chữ.

### 1.3. Các điểm khác so với mẫu

| Điểm | App hiện tại | Mẫu tuvivietnam.vn |
|---|---|---|
| Bố cục giữa ô | 6 dòng dọc, mỗi dòng 1–2 mục | 3 vùng: thần trên; giữa 2 cột (môn/tinh \| can); dưới sao địa + cung/số |
| Nền ô | Một màu tối chung cho mọi ô | Màu pastel theo ngũ hành của cung |
| Màu chữ | Thần cam (primary); môn/tinh/can trắng đậm; sao địa/cung xám nhạt | Thần đen; môn/tinh hồng đậm; can theo ngũ hành; sao địa/cung xanh dương |
| Phân cấp cỡ chữ | Gần như đều nhau 10.5–11.5sp | Thần to nhất, Quý trung cung to nhất bàn, sao địa/cung nhỏ nhất |
| Trung cung | "Quý" 20sp + "5" + "Trung cung" (3 dòng) | Chỉ 1 chữ "Quý" lớn |
| "Cầm Quý" | Dòng 6, màu primary, lẫn với thần | Xanh dương đậm, căn giữa, ngay dưới khối 2 cột ở cung nhận gửi (Ly 9) |
| Huy hiệu ★◆○➤ | Có, hàng riêng 14px góc phải, không đè chữ (điểm tốt) | Không có trên bàn — trực phù/trực sử/không vong ghi ở phiếu đầu bàn |
| Lưới | Ô bo tròn 12px + khe hở giữa các ô | Ô vuông, viền chung mỏng, không khe hở, không bo góc |
| Phiếu đầu bàn | Không có — chỉ có trong dialog "Cách lập bàn này" | Có: bát tự, không vong, tiết, nguyên/cục, trực phù/sử |
| Zoom | Có (100% + Đặt lại) — điểm tốt, cần giữ | Không (ảnh tĩnh web) |

### 1.4. Điểm tốt của app hiện tại — giữ nguyên

- Thứ tự 6 lớp trong ô **đúng B7** (thần → môn thiên + can thiên → tinh thiên + can địa
  → sao địa → cung/số/cửa địa → Cầm). Chỉ sai cách trình bày, không sai dữ liệu.
- Huy hiệu có hàng riêng nên không đè chữ.
- Có zoom + nút đặt lại, có chú thích "Nam trên · Bắc dưới — theo Lạc Thư".
- Bấm cung mở chi tiết — mẫu web không có tương tác này.

## 2. Cách mẫu tuvivietnam.vn vẽ (đọc từ ảnh B7)

### 2.1. Bố cục từng ô cung (từ trên xuống)

1. **Bát thần**: 1 dòng, chữ đen, đậm, to nhất trong ô, căn giữa
   (vd "BẠCH HỔ", "LỤC HỢP", "TRỰC PHÙ").
2. **Khối giữa 2 cột**:
   - Cột trái: bát môn (dòng trên) + cửu tinh thiên (dòng dưới), màu hồng đậm,
     vd "Kinh" / "Anh".
   - Cột phải: thiên can (dòng trên) + can địa (dòng dưới), mỗi can chỉ 1 chữ,
     tô theo ngũ hành, vd "Kỷ" / "Đinh".
   - Hai cột tách bạch nên tên dài như "Thiên Nhuế" không bao giờ phải chen
     với can trên cùng 1 dòng — đây là cách mẫu tránh cắt chữ.
3. **"Cầm Quý"** (chỉ cung nhận gửi — Ly 9): xanh dương đậm, căn giữa, nằm ngay dưới
   khối 2 cột.
4. **Sao địa bàn + cung/số/cửa địa**: xanh dương, căn giữa, 2 dòng, viết hoa,
   vd "THIÊN PHỤ" / "TỐN - 4 - ĐỖ".

### 2.2. Màu nền từng cung — theo ngũ hành của cung

- Mộc (Tốn 4, Chấn 3): xanh lá nhạt.
- Hỏa (Ly 9): hồng nhạt.
- Thổ (Khôn 2, Cấn 8, Trung 5): vàng nhạt.
- Kim (Đoài 7, Càn 6): xám nhạt / trắng ngà.
- Thủy (Khảm 1): xanh dương nhạt.
- Nhìn thoáng qua đã biết cung nào hành gì — không cần đọc chữ.

### 2.3. Màu chữ từng loại (đọc từ ảnh)

- Bát thần: đen, đậm.
- Bát môn + cửu tinh thiên: hồng đậm (magenta, khoảng #C2185B).
- Thiên can / can địa: tô theo ngũ hành của can — Mộc xanh lá (Ất), Hỏa đỏ
  (Bính, Đinh), Thổ nâu vàng (Mậu, Kỷ), Thủy xanh dương (Nhâm), Kim xám đen (Canh).
  **Lưu ý chưa khớp:** can Tân (Kim) trong ảnh hiển thị nâu sẫm chứ không phải xám
  đen như Canh — có thể do ảnh nén hoặc web dùng bảng màu riêng. Khi code phải dùng
  đúng bảng ngũ hành đã chốt trong app (`ngu_hanh_sao.dart`), không copy mù từng
  pixel của ảnh mẫu.
- Sao địa bàn + cung/số/cửa địa: xanh dương đậm.
- Trung cung "Quý": xanh dương đậm, chữ to nhất bàn.

### 2.4. Cỡ chữ tương đối (trên ảnh mẫu 840px, mỗi ô ~280px)

Thần ~34px > môn/tinh/can ~30px > sao địa/cung ~24px; "Quý" trung cung ~64px.
Tức thần to nhất trong ô, Quý to nhất toàn bàn, thông tin địa bàn nhỏ nhất.

### 2.5. Những gì mẫu KHÔNG vẽ

- Không huy hiệu ★◆○➤ trên bàn (trực phù/sử/không vong nằm ở phiếu đầu bàn).
- Không số 5, không chữ "Trung cung" ở ô giữa — chỉ 1 chữ "Quý".
- Không zoom, không bo góc, không khe hở.

## 3. Đề xuất áp dụng vào app

### 3.1. Giữ nền tối, học cấu trúc + màu của mẫu (bản tối)

App đang nền tối đồng nhất với Kinh Dịch/Tarot; đổi sang nền giấy sáng như mẫu sẽ
lệch theme toàn app. Đề xuất: **giữ nền tối, nhưng chuyển cấu trúc và hệ màu của mẫu
sang bản tối** — nền ô là tint ngũ hành trên nền tối (alpha thấp), chữ sáng lên để
đạt tương phản ≥ 4.5:1 (theo skill `uxui_pro_max`).

### 3.2. Tách 2 cột LỆCH — điểm mấu chốt chống cắt chữ

- Cột trái (môn/tinh) rộng ~75%, cột phải (can) hẹp ~25% — **không chia 50/50**.
- Lý do đã đo: cột 50/50 chỉ rộng ~164px, tên dài nhất "Thiên Nhậm" ở 11sp đã 222px
  → vẫn cắt. Cột lệch thì vừa: "Thiên Nhậm" 243px + can 1 chữ ~36px + khe 8px
  = 287px < 336px ở cỡ 12sp.
- Cột trái căn trái, cột phải căn phải (giống mẫu); môn và tinh thiên cùng cột trái,
  can thiên và can địa cùng cột phải, thẳng hàng theo dòng.

### 3.3. Một cỡ chữ cố định từng tầng (giữ bài học lá số Tử Vi)

| Tầng | Cỡ đề xuất | Ghi chú |
|---|---|---|
| Bát thần | 13sp, đậm | Lớn nhất trong ô |
| Môn / tinh / can | 12sp, đậm | Môn/tinh hồng, can theo ngũ hành |
| Sao địa + cung/số/cửa | 10.5sp, thường | Xanh nhạt |
| "Cầm ..." | 11sp, đậm | Xanh dương |
| "Quý" trung cung | 24sp, đậm | To nhất bàn; giữ số "5" nhỏ bên dưới, **bỏ chữ "Trung cung"** |
| Huy hiệu ★◆○➤ | 11sp | Giữ hàng riêng trên cùng mỗi ô |

Không co chữ theo số sao từng ô; không dùng `ellipsis` cho tên — tên nào cũng phải
hiện đủ, vì cắt tên là mất dữ liệu.

### 3.4. Bảng màu bản tối (dùng token theme, cấm hardcode hex trong component)

| Loại | Màu đề xuất (bản tối) | Nền ô (tint ngũ hành) |
|---|---|---|
| Bát thần | Vàng hổ phách #F5B942, đậm | — |
| Bát môn + cửu tinh thiên | Hồng #F472B6, đậm | — |
| Can Mộc / Hỏa / Thổ / Thủy / Kim | #4ADE80 / #F87171 / #FBBF24 / #60A5FA / #E5E7EB | — |
| Sao địa + cung/số/cửa | Xanh nhạt #93C5FD | — |
| "Cầm ..." | Xanh dương #60A5FA, đậm | — |
| "Quý" trung cung | Xanh sáng #7CB3FF, đậm | — |
| Nền ô Mộc / Hỏa / Thổ / Kim / Thủy | — | #16281C / #2B1A20 / #2B2513 / #23242B / #152238 |
| Viền ô | Màu ngũ hành của cung, alpha ~0.35 | — |

### 3.5. Lưới và các thay đổi khác

- **Bỏ bo tròn + khe hở giữa các ô**, dùng lưới viền chung như mẫu — lấy thêm
  ~16–24px chiều rộng mỗi hàng, đúng phần chữ đang thiếu.
- **Giữ zoom + nút đặt lại** (mẫu không có, nhưng màn điện thoại nhỏ cần zoom).
- **Giữ huy hiệu ★◆○➤** ở hàng riêng (điểm tốt của app) + **thêm 1 dòng chú giải
  dưới bàn**: "★ Trực phù · ◆ Trực sử · ○ Không vong · ➤ Dịch mã" — vì mẫu không
  có huy hiệu nên người dùng mới không tự hiểu ký hiệu.
- **Thêm dải phiếu đầu bàn gọn** trên bàn 3×3 (2 dòng, chữ nhỏ): giờ lập + tiết +
  nguyên/cục + trực phù/sử + không vong giờ — giống phiếu đầu của mẫu, hiện app
  đang giấu trong dialog "Cách lập bàn này".
- **"Cầm Quý"**: giữ vị trí dưới khối 2 cột, màu xanh dương đậm, chỉ ở cung nhận gửi.
- **Thứ tự lớp trong ô giữ nguyên theo B7** — chỉ đổi cách trình bày dòng 2–3
  thành 2 cột lệch, không đổi dữ liệu hay thứ tự.
- Màu can dùng đúng bảng ngũ hành đã chốt trong app, không copy mù màu từng pixel
  của ảnh mẫu (điểm Tân chưa khớp, xem §2.3).

### 3.6. Phạm vi code khi duyệt mẫu (chưa làm)

Chỉ sửa `lib/kymon/pages/widgets/o_cung_kymon.dart` (ô cung) + `ban_page.dart`
(lưới, dải phiếu đầu, dòng chú giải huy hiệu). Không sửa engine/model/dữ liệu.
Test: widget test khẳng định không còn `ellipsis` ở dòng môn/tinh/can; test 3 bàn
(B7 + 2 bàn khác) không tràn ở 360×800; chụp màn hình thật đối chiếu mẫu.

## 4. Ảnh mẫu

- File: `mau-ban-ky-mon.png` (cùng thư mục này) — bàn B7 theo đề xuất §3, bản tối,
  canvas 1080px (tương đương màn 360dp ×3).
- Script vẽ: `ve_mau_ban_ky_mon.py` (cùng thư mục).
- Tự kiểm bằng mắt (bản vẽ lại lần 2): không chữ nào bị cắt hay tràn ô; "Thiên Nhậm"
  (tên dài nhất) hiện đủ; nhãn ★◆○➤ rõ ràng ở Tốn 4, Khôn 2, Càn 6; "Cầm Quý"
  chỉ ở Ly 9; trung cung chỉ "Quý" + số 5. Bản vẽ lần 1 bị cắt dòng phiếu đầu
  thứ 2 ở 2 đầu (dài ~1100px) — đã sửa ngắn lại còn 928px rồi vẽ lại.
- Chưa code app — chờ chủ nhân duyệt mẫu.
