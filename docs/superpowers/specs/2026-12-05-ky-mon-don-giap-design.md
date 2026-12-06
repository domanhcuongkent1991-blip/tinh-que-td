# Tinh Quẻ — Spec: Module Kỳ Môn Độn Giáp (Chuyển Bàn)

Ngày: 2026-12-05
Trạng thái: ĐÃ DUYỆT 2026-12-05 — module mới; bổ sung cho doc tổng
`2026-11-29-app-tinh-que-design.md` (quyết định 7.27–28, 7.30–31). Plan triển
khai: `docs/superpowers/plans/2026-12-05-tinhque-ky-mon-don-giap.md`.

---

## 1. Ý định và lý do

Chủ nhân muốn thêm bộ môn **Kỳ Môn Độn Giáp** vào app: nhập một thời điểm (thường
là "ngay bây giờ") và việc cần hỏi → lập bàn 9 cung → biết từng thành phần nghĩa là
gì, hướng nào / khung giờ nào thuận. Chuẩn để so là bàn trên tuvivietnam.vn/kymon
(ảnh chủ nhân cung cấp). Các phương pháp lập bàn **cho kết quả khác nhau**; giai
đoạn này chỉ làm một phương pháp: **Chuyển Bàn – Sách Bổ (tháo bù)**, mặc định của
trang. Không có package Dart nào làm việc này → tự viết engine.

## 2. Mục tiêu

- Lập bàn Kỳ Môn thời gia (theo giờ) đúng như trang mẫu, chạy offline.
- Hiển thị bàn 9 cung: bát thần, bát môn, cửu tinh, thiên can + địa bàn; phần đầu
  (bát tự, không vong, tiết, nguyên, cục, trực phù, trực sử).
- Giải nghĩa từng thành phần theo cung; gợi ý phương hướng và khung giờ trong ngày.
- AI luận sâu theo việc cần hỏi (tùy chọn, cần key).
- Lưu/xem lại trong Lịch sử.

## 3. Không mục tiêu (để sau)

- "Phi Bàn", "Phi Toàn Bàn", phi bát thần / phi bát môn — các lựa chọn khác của trang.
- Bàn theo năm / tháng / ngày; lựa chọn phù đầu cho người dùng; tùy chọn số cục.
- La kinh, trạch, phong thủy; chọn ngày giờ hoàng đạo phức tạp.
- Diễn giải 81 cách cục và thập can khắc ứng đầy đủ (làm đợt sau nếu đủ dữ liệu).

## 4. Anti-goals (thất bại dù chạy được)

- **Ra bàn khác trang mẫu ở các bàn đã lấy làm chuẩn** (mục 8) mà không giải thích.
- **Trộn phương pháp** (ví dụ lấy trực sử theo cách phi bàn, cửa theo cách chuyển
  bàn) — mọi lớp phải thuộc đúng một phương pháp.
- Gọi mạng tới tuvivietnam.vn lúc chạy — app không phụ thuộc trang.
- Đưa ra "quy tắc trực sử" bịa ra từ 1–2 ví dụ (bàn mẫu là ca trùng hợp: cung trực
  phù theo cục = cung can giờ = 2).

## 5. Ràng buộc

- Flutter/Dart, offline-first, theme "Đêm huyền bí", tiếng Việt, không GetX.
- Thuần Dart, không package mới ngoài: tính thời điểm tiết khí bằng
  `ephemeris_lite` (`findSolarTerm` / `getPreviousSolarTerm`, MPL-2.0) — đi kèm
  khi thêm `ziwei_core` cho module Tử Vi; nếu Kỳ Môn làm trước thì thêm
  `ephemeris_lite` trực tiếp. **Cài package mới phải được chủ nhân duyệt ở phiên
  chính.**
- Lịch âm/dương + can chi dùng lại những gì app có (`vnlunar`,
  `lib/kinhdich/logic/lunar_service.dart` — cần nâng lên `lib/core/` để dùng chung).
- Cấu trúc module theo mẫu sẵn có: `model` + `logic` (Riverpod) + `data` + `pages`;
  test song song trong `test/`.
- Nếu có code gọi URL (không có trong spec này): chỉ http/https, kiểm host, từ chối
  localhost/ringback/địa chỉ riêng/giữ chỗ.

## 6. Approaches (các cách đã cân nhắc)

| Cách | Mô tả | Đánh giá |
|---|---|---|
| A. Tự viết engine theo trang mẫu | tái tạo đúng cách tuvivietnam.vn điền bàn; vector lấy từ trang | **ĐÃ CHỌN** (chủ nhân chốt 2026-12-05) |
| B. Port `qimen_dunjia` (JS, MIT) | dịch engine có sẵn | Bỏ — cách phù đầu (tháo bù có, nhưng nhiều chi tiết khác trang); vẫn phải đối chiếu từng lớp với trang |
| C. Gọi API/third-party | dùng dịch vụ web | Bỏ — vi phạm offline, phụ thuộc bên ngoài |
| D. Làm cả 3 phương pháp ngay | Chuyển Bàn + Phi Bàn + Phi Toàn Bàn | Bỏ — chủ nhân chốt: Chuyển Bàn trước, các cách khác để sau |

## 7. Cách làm (đã chọn)

### 7.1 Kiến trúc lớp

```
lib/kymon/
  model/      KyMonBan (9 cung + phần đầu), Cung, BatThan, BatMon, CuuTinh, ThienCan
  logic/      kymon_engine.dart      ← lập bàn "Chuyển Bàn – Sách Bổ"
              kymon_truc_su.dart     ← quy tắc vị trí trực sử (riêng, ghim bằng test)
              kymon_bang_cuc.dart    ← bảng cục 24 tiết × 3 nguyên
              kymon_tiet_khi.dart    ← thời điểm tiết khí qua ephemeris_lite
              kymon_controller.dart  (Riverpod)
              kymon_prompts.dart     ← prompt AI riêng
  data/       kymon_dien_giai_repository.dart (nghĩa thần/cửa/sao/can qua rootBundle)
  pages/      kymon_home_page.dart (nhập), ban_page.dart (bàn 3×3),
              cung_chi_tiet_page.dart
assets/data/kymon/   nghĩa thành phần + gợi ý (JSON, viết tay, có "nguồn")
test/kymon/          test song song + test/fixtures/kymon/*.json (vector)
```

Tách `kymon_truc_su.dart` và phần "phương pháp lập bàn" thành lớp riêng để sau này
thêm Phi Bàn mà không sửa engine chính.

### 7.2 Thuật toán "Chuyển Bàn – Sách Bổ" (tái dựng từ 12 bàn thật)

Bảng ghi tắt: vòng Lộ thư thuận: **1 Khảm → 8 Cấn → 3 Chấn → 4 Tốn → 9 Ly → 2
Khôn → 7 Đoài → 6 Cần** (idx 0..7). Bản vị: 1 Bồng/Hưu, 8 Nhậm/Sinh, 3 Xung/Thương,
4 Phụ/Đỗ, 9 Anh/Cảnh, 2 Nhuế/Tử, 7 Trụ/Kinh, 6 Tâm/Khai (tinh/môn); trung cung:
Thiên Cầm. Bát thần: Trực Phù, Đằng Xá, Thái Âm, Lục Hợp, Bạch Hổ, Huyền Vũ, Cửu
Địa, Cửu Thiên. Khớp Giáp → 6 nghi: Giáp Tý→Mậu, Giáp Tuất→Kỷ, Giáp Thân→Canh,
Giáp Ngọ→Tân, Giáp Thìn→Nhâm, Giáp Dần→Quý.

Việc đã khớp 12/12 bàn (6 bàn đầu + 6 bàn sau, trong đó 6 bàn sau được DỰ ĐOÁN
trước khi mở trang rồi mới đối chiếu):

1. **Bát tự + không vong**: trụ theo ngày dương lịch GMT+7; không vong = 2 chi
   thiếu trong thập cú chứa can chi đó.
2. **Tiết khí, nguyên, cục**: tìm tiết hiện hành; phù đầu = ngày Giáp/Kỷ gần nhất
   không sau ngày sinh; chi phù đầu Tý/Ngọ/Mão/Dậu → thượng, Dần/Thân/Tỵ/Hợi →
   trung, Thìn/Tuất/Sửu/Mùi → hạ. Cục = bảng [tiết][nguyên]. **Âm/dương theo khoảng
   tiết: từ Đông chí (gồm) đến trước Hạ chí = dương độn; từ Hạ chí (gồm) đến trước
   Đông chí = âm độn.** (Bảng cục ở Phụ lục A.)
3. **Địa bàn can**: Mậu ở cung = số cục; cả chuỗi Mậu, Kỷ, Canh, Tân, Nhâm, Quý,
   Đinh, Bính, Ất đi qua CUNG SỐ 1→2→…→9→1: dương thuận, âm nghịch. Can rơi vào
   cung 5 in ở ô giữa và **gửi cung 2 Ở CẢ DƯƠNG CỤC LẪN ÂM CỤC** (đã kiểm ở B6
   dương cục và V5 âm cục), kèm dòng "Cầm <can>".
4. **Địa bàn sao + cửa** = bản vị (bảng trên).
5. **Trục**: can ẩn của lục giáp **của trụ giờ**; P = cung có trục trên địa bàn;
   trực phù tinh = sao bản vị P; trực sử môn = cửa bản vị P.
6. **Trực phù**: F = cung có CAN GIỜ trên địa bàn. Thần Trực Phù ở F; 7 thần kia
   đi vòng Lộ thư từ F: dương thuận / âm nghịch.
7. **Thiên bàn can + sao** (gồm can giữa + Thiên Cầm): dịch thuận vòng Lộ thư
   `s1 = (idx Fky − idx Pky) mod 8` bước, với Pky/Fky = 2 nếu rơi cung 5.
8. **Nhãn**: "Trực phù: <trực phù tinh> Lạc Cung <F **NGUYÊN**>"; "Trực sử:
   <trực sử môn> Lạc Cung <Z **ĐÃ GỬI**>". P = 5 → tên "Thiên Cầm" / "Trung Môn".
   (Sai lệch dễ sai nhất: trực phù lấy cung NGUYÊN, trực sử lấy cung ĐÃ GỬI.)

Việc đã tìm ra SAU khi chủ nhân duyệt spec (2026-12-05) — đã kiểm trên 6 bàn mới,
tất cả khớp:

9. **Vị trí trực sử Z** (quyết định lớp cửa thiên bàn): thiên bàn cửa = bản vị
   dịch thuận `s2 = (idx Z − idx P) mod 8`. Quy tắc: **Z = P đi g' bước qua CUNG
   SỐ 1→…→9→1, dương thuận / âm nghịch**, với g' = vị trí giờ trong cú lục giáp
   của trụ giờ (Giáp X = 0 … 9). Kiểm: B1 giờ Tân Dậu (g' 7): 9 → 2; B2 Nhâm Tý
   (g' 8): 1 → 2; B3 Ất Sửu (g' 1): 1 → 9; B4 Kỷ Tỵ (g' 5): 2 → 6; B5 Quý Tỵ
   (g' 9): 6 → 6; B6 Ất Mão (g' 1, dương): 3 → 4. Đây là quy tắc cổ "trực phù tùy
   thời can, trực sử tùy giờ giáp". Giả thuyết cũ (gốc = số cục, bước = giờ tính
   từ giờ Tý) sai gốc và sai cách đếm — khớp 4/6 chỉ nhờ trùng hợp ở bàn mẫu.

10. **Quy tắc cung 5** (rút ra từ 6 bàn mới — trước đây mới là giả định):
    - **P = 5** (trục rơi cung 5): thiên bàn tính như "ký cung 2" (Pky = 2). Nhãn ghi
      "Trực phù: Thiên Cầm Lạc Cung F" và "Trực sử: Trung Môn Lạc Cung Zky".
    - **F = 5** (can giờ rơi cung 5): thần Trực Phù đặt ở **cung 2** (Fky = 2); nhưng
      nhãn trực phù vẫn ghi cung **NGUYÊN** (F = 5). Ví dụ V3: nhãn "Thiên Tâm Lạc
      Cung 5" trong khi thần Trực Phù nằm ở cung 2.
    - **Z = 5** (trực sử rơi cung 5): cửa trực sử **gửi cung 2** (Zky = 2). Ví dụ V2:
      nhãn "Tử Môn Lạc Cung 2" (Z nguyên = 5). Đúng ở **âm cục** (V2 và V5).
      > **ĐÍNH CHÍNH 2026-12-06 (đã đọc ảnh thật):** bản spec cũ ghi "Đúng ở cả âm cục (V2)
      > và dương cục (V4)" — **phần dương cục SAI**. V4 (18/01/2027 02:00) là bàn **dương cục 2**
      > (Tiểu Hàn, Thượng nguyên) với **Z = 3** (không phải 5); ảnh thật
      > `web/kymon-trang-v4-2027-01-18-0200.png` ghi **"TRỰC SỬ: Trung Môn Lạc Cung 3"**, và
      > bản dự đoán in trước khi mở trang (21:04) cũng ghi cung 3 ⇒ V4 **không** kiểm chứng
      > quy tắc "Z = 5 → gửi 2". Ở **dương cục**, quy tắc này **chưa có vector** (cần lấy thêm).
      > V5 (15/12/2026 21:00, âm cục 1) là ca Z = 5 → gửi 2: ảnh `out/v5-2026-12-15-2100.png`
      > ghi "Trung Môn Lạc Cung 2" ✓.
11. **Giờ ≥ 23:00 → đổi trụ ngày sang hôm sau**. Ví dụ K1: 05/12/2026 23:30 → ngày
    Giáp Dần, giờ Giáp Tý. Trang làm vậy.

### 7.3 Dữ liệu vào (form)

| Trường | Ghi chú |
|---|---|
| Thời điểm | mặc định "ngay bây giờ"; nhập được ngày/tháng/năm + giờ:phút (dương lịch) |
| Việc cần hỏi | tùy chọn: chọn nhóm (công việc, tình cảm, tài chính, đi lại, sức khỏe, khác) + ô mô tả tự do |
| Nút "Lập bàn" | tính ngay, không cần mạng |

### 7.4 Giao diện

Bàn 3×3 theo đúng vị trí của trang (Nam ở trên):

```
[Tốn 4] [Ly  9] [Khôn 2]
[Chấn 3][ giữa ][Đoài 7]
[Cấn 8] [Khảm 1][Cần 6]
```

- Phần đầu: thời điểm lập quẻ (dương + âm), bát tự, không vong, tiết khí (kèm giờ
  giao tiết), nguyên, cục, trực phù, trực sử.
- Mỗi ô cung: tên thần (đậm); cửa thiên bàn + can thiên bàn; sao thiên bàn + can
  địa bàn; sao địa bàn; dòng cuối "cung + số + cửa địa bàn". Chữ trang in lỗi
  ("Kinhh") app ghi đúng ("Kinh"); trang ghi "Kỳ" cho can Kỷ, app ghi "Kỷ".
- Bấm ô → trang chi tiết cung + giải nghĩa từng lớp.
- Bàn cuộn + thu phóng hai ngón; hỗ trợ xoay ngang; màu từ theme, icon không emoji.
- Dưới bàn: mục "Gợi ý" (phương hướng, khung giờ) và nút "Luận giải sâu (cần key)".

### 7.5 Diễn giải và gợi ý (tự viết)

KHÔNG có nguồn tiếng Việt mở sẵn cho Kỳ Môn (đã kiểm: Nhat Nguyệt không có). Nội
dung dưới đây do tôi soạn từ kiến thức phổ biến, **chưa đối chiếu sách**, gắn nhãn
"tham khảo" và chủ nhân duyệt trước khi đưa vào app:

- **Từ điển thành phần**: 8 thần, 8 cửa, 9 tinh, 10 can (6 nghi + 3 kỳ + Giáp ẩn),
  cung (8 hướng + trung), thuật ngữ (trực phù, trực sử, cục, nguyên, không vong).
- **Đọc nhanh một cung**: cửa tốt/xấu (Sinh, Khai, Hưu, + Cảnh tùy) + thần tốt/xấu
  + tinh + quan hệ can (sinh khắc) → 1–2 câu.
- **Gợi ý phương hướng**: xếp hạng 8 cung theo điểm (cửa tốt + thần tốt + can
  tương sinh, trừ cung bị "xung") → 2–3 hướng tốt nhất kèm lý do.
- **Gợi ý khung giờ**: lập lại bàn cho 12 giờ của ngày (engine nhanh, thuần Dart),
  chấm điểm từng giờ bằng cùng thang điểm → 3 khung giờ tốt nhất.
- **Bảng khắc ứng** (dưới ảnh của trang): đợt sau — cần bảng ~90 mục; đã đọc được
  37 mục từ 6 ảnh; nguồn tham khảo `perfhelf/bigfishmarquis-qimen` (MIT, tiếng
  Trung). Nếu chưa đủ thì không hiển thị, không để ô trống.

### 7.6 AI luận sâu

- Prompt riêng `kymon_prompts.dart`: gửi JSON rút gọn (bát tự, cục, trực phù/trực
  sử, 9 cung × 4 lớp, gợi ý nhanh) + việc cần hỏi; chỉ gọi khi bấm nút; output lưu
  vào lịch sử.

### 7.7 Lịch sử, điều hướng, credits

- Lưu `phanLoai: 'kymon'` (input: thời điểm + việc cần hỏi; ket_qua_json: cả bàn).
  Tận dụng phần lịch sử đa module của spec Tử Vi (mục 7.7 spec Tử Vi).
- `lib/app.dart`: thay `PlaceholderPage(tieuDe: 'Kỳ Môn')` bằng route của module;
  `main_shell.dart` đã có 5 tab.
- Credits: thêm `ephemeris_lite` (MPL-2.0) nếu thêm riêng; ghi "Thuật toán: tái
  tạo theo Chuyển Bàn – Sách Bổ, đối chiếu tuvivietnam.vn".

## 8. Vector kiểm chứng (bắt buộc) — 12 bàn lấy trực tiếp từ trang

Cột: thần | cửa thiên bàn | can thiên bàn | sao thiên bàn | can địa bàn | sao địa
bàn | cửa địa bàn. `(+ Cầm X)` = dòng can giữa gửi. Trang ghi "Kỳ" = Kỷ.

**B1 — 05/12/2026 18:18:09** (ảnh mẫu chủ nhân). Bát tự Bính Ngọ / Kỷ Hợi / Quý
Sửu / Tân Dậu. Không vong Dần Mão / Thìn Tỵ / Dần Mão / Tý Sửu. Tiểu Tuyết (giao
14:22:41 22/11/2026), Thượng, **Âm 5**. Giữa: Mậu. Trục Quý → P=9; F=2; g=9; Z=2;
s1=+1; s2=+1. Nhãn: Trực phù "Thiên Ấn" Lạc Cung 2; Trực sử Cảnh Môn Lạc Cung 2.
```
Tốn 4  | Thái Âm   | Thương | Canh | Xung | Kỷ   | Phụ  | Đỗ
Ly 9   | Đằng Xá   | Đỗ     | Kỷ   | Phụ  | Quý  | Anh  | Cảnh
Khôn 2 | Trực Phù  | Cảnh   | Quý  | Anh  | Tân  | Nhuế | Tử
Chấn 3 | Lục Hợp   | Sinh   | Đinh | Nhậm | Canh | Xung | Thương
Đoài 7 | Cửu Thiên | Tử     | Tân  | Nhuế | Bính | Trụ  | Kinh   (+ Cầm Mậu)
Cấn 8  | Bạch Hổ   | Hưu    | Nhâm | Bồng | Đinh | Nhậm | Sinh
Khảm 1 | Huyền Vũ  | Khai   | Ất   | Tâm  | Nhâm | Bồng | Hưu
Cần 6  | Cửu Địa   | Kinh   | Bính | Trụ  | Ất   | Tâm  | Khai
```
**B2 — 05/12/2026 00:30:00**. Bính Ngọ / Kỷ Hợi / Quý Sửu / Nhâm Tý. Không vong
Dần Mão / Thìn Tỵ / Dần Mão / Dần Mão. Tiểu Tuyết, Thượng, Âm 5. Giữa: Mậu. Trục
Nhâm → P=1; F=1; g=0; Z=2; s1=0; s2=+5. Nhãn: Trực phù Thiên Bồng Lạc Cung 1;
Trực sử Hưu Môn Lạc Cung 2.
```
Tốn 4  | Huyền Vũ  | Kinh   | Kỷ   | Phụ  | Kỷ   | Phụ  | Đỗ
Ly 9   | Bạch Hổ   | Khai   | Quý  | Anh  | Quý  | Anh  | Cảnh
Khôn 2 | Lục Hợp   | Hưu    | Tân  | Nhuế | Tân  | Nhuế | Tử   (+ Cầm Mậu)
Chấn 3 | Cửu Địa   | Tử     | Canh | Xung | Canh | Xung | Thương
Đoài 7 | Thái Âm   | Sinh   | Bính | Trụ  | Bính | Trụ  | Kinh
Cấn 8  | Cửu Thiên | Cảnh   | Đinh | Nhậm | Đinh | Nhậm | Sinh
Khảm 1 | Trực Phù  | Đỗ     | Nhâm | Bồng | Nhâm | Bồng | Hưu
Cần 6  | Đằng Xá   | Thương | Ất   | Tâm  | Ất   | Tâm  | Khai
```
**B3 — 11/12/2026 01:30:00** (bát tự + nhãn trực phù bị quảng cáo che — chưa đọc
được; ngày Kỷ Mùi, giờ Ất Sửu). Đại Tuyết, Hạ, Âm 1. Giữa: Quý. Trục Mậu → P=1;
F=2; g=1; Z=9; s1=+5; s2=+4. Nhãn: Trực sử Hưu Môn Lạc Cung 9.
```
Tốn 4  | Thái Âm   | Khai   | Tân  | Trụ  | Đinh | Phụ  | Đỗ
Ly 9   | Đằng Xá   | Hưu    | Nhâm | Tâm  | Kỷ   | Anh  | Cảnh
Khôn 2 | Trực Phù  | Sinh   | Mậu  | Bồng | Ất   | Nhuế | Tử
Chấn 3 | Lục Hợp   | Kinh   | Ất   | Nhuế | Bính | Xung | Thương (+ Cầm Quý)
Đoài 7 | Cửu Thiên | Thương | Canh | Nhậm | Tân  | Trụ  | Kinh
Cấn 8  | Bạch Hổ   | Tử     | Kỷ   | Anh  | Canh | Nhậm | Sinh
Khảm 1 | Huyền Vũ  | Cảnh   | Đinh | Phụ  | Mậu  | Bồng | Hưu
Cần 6  | Cửu Địa   | Đỗ     | Bính | Xung | Nhâm | Tâm  | Khai
```
**B4 — 26/11/2026 10:00:00** (dùng để kiểm mô hình trên bàn chưa xem — khớp hết).
Bính Ngọ / Kỷ Hợi / Giáp Thìn / Kỷ Tỵ. Không vong Dần Mão / Thìn Tỵ / Dần Mão /
Tuất Hợi. Tiểu Tuyết, Hạ, Âm 2. Giữa: Đinh. Trục Mậu → P=2; F=1; g=5; Z=6; s1=+3;
s2=+2. Nhãn: Trực phù Thiên Nhuế Lạc Cung 1; Trực sử Tử Môn Lạc Cung 6.
```
Tốn 4  | Huyền Vũ  | Sinh   | Kỷ   | Bồng | Bính | Phụ  | Đỗ
Ly 9   | Bạch Hổ   | Thương | Tân  | Nhậm | Canh | Anh  | Cảnh
Khôn 2 | Lục Hợp   | Đỗ     | Ất   | Xung | Mậu  | Nhuế | Tử
Chấn 3 | Cửu Địa   | Hưu    | Quý  | Tâm  | Ất   | Xung | Thương
Đoài 7 | Thái Âm   | Cảnh   | Bính | Phụ  | Nhâm | Trụ  | Kinh
Cấn 8  | Cửu Thiên | Khai   | Nhâm | Trụ  | Tân  | Nhậm | Sinh
Khảm 1 | Trực Phù  | Kinh   | Mậu  | Nhuế | Kỷ   | Bồng | Hưu    (+ Cầm Đinh)
Cần 6  | Đằng Xá   | Tử     | (Canh — ảnh không in) | Anh | Quý | Tâm | Khai
```
**B5 — 23/11/2026 09:00:00**. Bính Ngọ / Kỷ Hợi / Tân Sửu / Quý Tỵ. Không vong
Dần Mão / Thìn Tỵ / Thìn Tỵ / Ngọ Mùi. Tiểu Tuyết, Trung, Âm 8. Giữa: Tân. Trục
Canh → P=6; F=3; g=5; Z=6; s1=+3; s2=0. Nhãn: Trực phù Thiên Tâm Lạc Cung 3;
Trực sử Khai Môn Lạc Cung 6.
```
Tốn 4  | Cửu Thiên | Đỗ     | Bính | Bồng | Nhâm | Phụ  | Đỗ
Ly 9   | Cửu Địa   | Cảnh   | Mậu  | Nhậm | Ất   | Anh  | Cảnh
Khôn 2 | Huyền Vũ  | Tử     | Quý  | Xung | Đinh | Nhuế | Tử
Chấn 3 | Trực Phù  | Thương | Canh | Tâm  | Quý  | Xung | Thương
Đoài 7 | Bạch Hổ   | Kinh   | Nhâm | Phụ  | Kỷ   | Trụ  | Kinh
Cấn 8  | Đằng Xá   | Sinh   | Kỷ   | Trụ  | Mậu  | Nhậm | Sinh
Khảm 1 | Thái Âm   | Hưu    | Đinh | Nhuế | Bính | Bồng | Hưu    (+ Cầm Tân)
Cần 6  | Lục Hợp   | Khai   | Ất   | Anh  | Canh | Tâm  | Khai
```
**B6 — 25/12/2026 05:00:00** (bàn DƯƠNG cục — kiểm chiều dương, khớp 5 lớp).
Bính Ngọ / Canh Tý / Quý Dậu / Ất Mão. Không vong Dần Mão / Thìn Tỵ / Tuất Hợi /
Tý Sửu. Đông chí (giao 03:49:54 22/12/2026), Trung, **Dương 7**. Giữa: Bính. Trục
Quý → P=3; F=6; g=3; Z=4; s1=+5; s2=+1. Nhãn: Trực phù Thiên Xung Lạc Cung 6;
Trực sử Thương Môn Lạc Cung 4.
```
Tốn 4  | Bạch Hổ   | Thương | Mậu  | Trụ  | Đinh | Phụ  | Đỗ
Ly 9   | Huyền Vũ  | Đỗ     | Ất   | Tâm  | Canh | Anh  | Cảnh
Khôn 2 | Cửu Địa   | Cảnh   | Tân  | Bồng | Nhâm | Nhuế | Tử
Chấn 3 | Lục Hợp   | Sinh   | Nhâm | Nhuế | Quý  | Xung | Thương (+ Cầm Bính)
Đoài 7 | Cửu Thiên | Tử     | Kỷ   | Nhậm | Mậu  | Trụ  | Kinh
Cấn 8  | Thái Âm   | Hưu    | Canh | Anh  | Kỷ   | Nhậm | Sinh
Khảm 1 | Đằng Xá   | Khai   | Đinh | Phụ  | Tân  | Bồng | Hưu
Cần 6  | Trực Phù  | Kinh   | Quý  | Xung | Ất   | Tâm  | Khai
```


**6 BÀN SAU (lấy 2026-12-05, DỰ ĐOÁN IN TRƯỚC khi mở trang rồi mới đối chiếu —
không "khớp hờ"). Cả 6 khớp mô hình ở 9 cung × 8 lớp + nhãn; 2 chỗ "lệch" duy
nhất là lỗi CHÍNH TẢ trang: trang in "Nhưế", chuẩn là "Nhuế" (V2, K3).**

**V1 — 01/12/2026 12:00:00** (trục rơi cung 5). Bính Ngọ / Kỷ Hợi / Kỷ Dậu / Canh
Ngọ. Không vong Dần Mão / Thìn Tỵ / Thìn Tỵ / Tuất Hợi. Tiểu Tuyết, Thượng, Âm 5.
Giữa: Mậu. Trục Mậu → P=5; F=3; g=5; Z=8; s1=+5; s2=+4. Nhãn: Trực phù Thiên Cầm
Lạc Cung 3; Trực sử Trung Môn Lạc Cung 8.
```
Tốn 4  | Cửu Thiên | Khai   | Bính | Trụ  | Kỷ   | Phụ   | Đỗ
Ly 9   | Cửu Địa   | Hưu    | Ất   | Tâm  | Quý  | Anh   | Cảnh
Khôn 2 | Huyền Vũ  | Sinh   | Nhâm | Bồng | Tân  | Nhuế  | Tử
Chấn 3 | Trực Phù  | Kinh   | Tân  | Nhuế | Canh | Xung  | Thương   (+ Cầm Mậu)
Đoài 7 | Bạch Hổ   | Thương | Đinh | Nhậm | Bính | Trụ   | Kinh
Cấn 8  | Đằng Xá   | Tử     | Quý  | Anh  | Đinh | Nhậm  | Sinh
Khảm 1 | Thái Âm   | Cảnh   | Kỷ   | Phụ  | Nhâm | Bồng  | Hưu
Cần 6  | Lục Hợp   | Đỗ     | Canh | Xung  | Ất   | Tâm   | Khai
```
**V2 — 26/11/2026 12:00:00** (trực sử rơi cung 5). Bính Ngọ / Kỷ Hợi / Giáp Thìn / Kỷ
Tỵ. Không vong Dần Mão / Thìn Tỵ / Thìn Tỵ / Tuất Hợi. Tiểu Tuyết, Hạ, Âm 2. Giữa:
Đinh. Trục Mậu → P=2; F=9; g=5; Z=5; s1=+7; s2=0. Nhãn: Trực phù Thiên Nhưế Lạc
Cung 9; Trực sử Tử Môn Lạc Cung 2.
```
Tốn 4  | Đằng Xá   | Đỗ     | Canh | Anh  | Bính | Phụ  | Đỗ
Ly 9   | Trực Phù  | Cảnh   | Mậu  | Nhuế | Canh | Anh  | Cảnh   (+ Cầm Đinh)
Khôn 2 | Cửu Thiên | Tử     | Nhâm | Trụ  | Mậu  | Nhuế | Tử
Chấn 3 | Thái Âm   | Thương | Bính | Phụ  | Ất   | Xung | Thương
Đoài 7 | Cửu Địa   | Kinh   | Quý  | Tâm  | Nhâm | Trụ  | Kinh
Cấn 8  | Lục Hợp   | Sinh   | Ất   | Xung  | Tân  | Nhậm | Sinh
Khảm 1 | Bạch Hổ   | Hưu    | Tân  | Nhậm | Kỷ   | Bồng | Hưu
Cần 6  | Huyền Vũ  | Khai   | Kỷ   | Bồng | Quý  | Tâm  | Khai
```
**V3 — 23/11/2026 06:00:00** (can giờ rơi cung 5). Bính Ngọ / Kỷ Hợi / Giáp Thìn / Kỷ
Tỵ. Không vong Dần Mão / Thìn Tỵ / Thìn Tỵ / Tuất Hợi. Tiểu Tuyết, Hạ, Âm 2. Giữa:
Đinh. Trục Mậu → P=6; F=5; g=5; Z=8; s1=+6; s2=+2. Nhãn: Trực phù Thiên Tâm Lạc
Cung 5; Trực sử Khai Môn Lạc Cung 8.
```
Tốn 4  | Thái Âm   | Sinh   | Đinh | Nhuế | Nhâm | Phụ  | Đỗ     (+ Cầm Tân)
Ly 9   | Đằng Xá   | Thương | Kỷ   | Trụ  | Ất   | Anh  | Cảnh
Khôn 2 | Trực Phù  | Đỗ     | Canh | Tâm  | Đinh | Nhuế | Tử
Chấn 3 | Lục Hợp   | Hưu    | Ất   | Anh  | Quý  | Xung | Thương
Đoài 7 | Cửu Thiên | Cảnh   | Bính | Nhậm | Kỷ   | Trụ  | Kinh
Cấn 8  | Bạch Hổ   | Khai   | Nhâm | Phụ  | Mậu  | Nhậm | Sinh
Khảm 1 | Huyền Vũ  | Kinh   | Quý  | Xung | Bính | Bồng | Hưu
Cần 6  | Cửu Địa   | Tử     | Mậu  | Nhậm | Canh | Tâm  | Khai
```
**K1 — 05/12/2026 23:30:00** (giờ ≥ 23h → đổi trụ ngày sang hôm sau). Bính Ngọ /
Kỷ Hợi / Giáp Dần / Giáp Tý. Không vong Dần Mão / Thìn Tỵ / Thìn Tỵ / Tý Sửu. Tiểu
Tuyết, Thượng, Âm 5. Giữa: Mậu. Trục Nhâm → P=8; F=8; g=0; Z=8; s1=0; s2=0. Nhãn:
Trực phù Thiên Nhậm Lạc Cung 8; Trực sử Sinh Môn Lạc Cung 8.
```
Tốn 4  | Cửu Địa   | Đỗ     | Nhâm | Phụ  | Nhâm | Phụ  | Đỗ
Ly 9   | Huyền Vũ  | Cảnh   | Ất   | Anh  | Ất   | Anh  | Cảnh
Khôn 2 | Bạch Hổ   | Tử     | Đinh | Nhuế | Đinh | Nhuế | Tử     (+ Cầm Tân)
Chấn 3 | Cửu Thiên | Thương | Quý  | Xung  | Quý  | Xung  | Thương
Đoài 7 | Lục Hợp   | Kinh   | Kỷ   | Trụ  | Kỷ   | Trụ  | Kinh
Cấn 8  | Trực Phù  | Sinh   | Mậu  | Nhậm | Mậu  | Nhậm | Sinh
Khảm 1 | Đằng Xá   | Hưu    | Bính | Bồng | Bính | Bồng | Hưu
Cần 6  | Thái Âm   | Khai   | Canh | Tâm  | Canh | Tâm  | Khai
```
**K3 — 15/01/2027 09:00:00** (DƯƠNG cục, cục 2). Bính Ngọ / Tân Sửu / Giáp Dần / Giáp
Tỵ. Không vong Dần Mão / Thìn Tỵ / Thìn Tỵ / Tuất Hợi. Tiểu hàn, Thượng, Dương 2.
Giữa: Tân. Trục Nhâm → P=2; F=3; g=0; Z=7; s1=+5; s2=+1. Nhãn: Trực phù Thiên
Nhưế Lạc Cung 3; Trực sử Tử Môn Lạc Cung 7.
```
Tốn 4  | Đằng Xá   | Thương | Quý  | Trụ  | Canh | Phụ  | Đỗ
Ly 9   | Thái Âm   | Đỗ     | Nhâm | Tâm  | Bính | Anh  | Cảnh
Khôn 2 | Lục Hợp   | Cảnh   | Ất   | Bồng | Mậu  | Nhuế | Tử
Chấn 3 | Trực Phù  | Sinh   | Mậu  | Nhuế | Kỷ   | Xung  | Thương   (+ Cầm Tân)
Đoài 7 | Bạch Hổ   | Tử     | Đinh | Nhậm | Quý  | Trụ  | Kinh
Cấn 8  | Cửu Thiên | Hưu    | Bính | Anh  | Đinh | Nhậm | Sinh
Khảm 1 | Cửu Địa   | Khai   | Canh | Phụ  | Ất   | Bồng | Hưu
Cần 6  | Huyền Vũ  | Kinh   | Kỷ   | Xung  | Nhâm | Tâm  | Khai
```
**V5 — 15/12/2026 21:00:00** (âm cục 1; TRỤC + CUNG GIỜ + TRỰC SỬ cùng rơi cung 5).
Bính Ngọ / Canh Tý / Quý Hợi / Quý Hợi. Không vong Dần Mão / Thìn Tỵ / Tý Sửu / Tý
Sửu. Đại tuyết, Hạ, Âm 1. Giữa: Quý. Trục Quý → P=5; F=5; g=9; Z=5; s1=0; s2=0.
Nhãn: Trực phù Thiên Cầm Lạc Cung 5; Trực sử Trung Môn Lạc Cung 2.
```
Tốn 4  | Thái Âm   | Đỗ     | Đinh  | Phụ   | Đinh  | Phụ   | Đỗ
Ly 9   | Đằng Xá   | Cảnh   | Kỷ    | Anh   | Kỷ    | Anh   | Cảnh
Khôn 2 | Trực Phù  | Tử     | Ất    | Nhuế  | Ất    | Nhuế  | Tử       (+ Cầm Quý)
Chấn 3 | Lục Hợp   | Thương | Bính  | Xung  | Bính  | Xung  | Thương
Đoài 7 | Cửu Thiên | Kinh   | Tân   | Trụ   | Tân   | Trụ   | Kinh
Cấn 8  | Bạch Hổ   | Sinh   | Canh  | Nhậm  | Canh  | Nhậm  | Sinh
Khảm 1 | Huyền Vũ  | Hưu    | Mậu   | Bồng  | Mậu   | Bồng  | Hưu
Cần 6  | Cửu Địa   | Khai   | Nhâm  | Tâm   | Nhâm  | Tâm   | Khai
```
Vector mới lấy từ trang bằng cách đã chạy được (submit form `kyMon`, phương pháp
= 1) — chỉ khi được chủ nhân đồng ý truy cập; đọc ảnh xong phải cắt phóng to vùng
bát tự và ghi ra file ngay. Ảnh gốc các bàn và file mô hình đã sao lưu tại
`C:\Users\Admin\Documents\ZCode\tinhque-khao-sat-tuvi-kymon\`
(`out/v5-2026-12-15-2100.png`, `out/kymon-mo-hinh-trang.md`).

**Còn thiếu (chưa có vector — phải kiểm trước khi coi là chốt):**
- Bảng "thập can khắc ứng" dưới ảnh — CHƯA tái dựng (cần bảng 10×10 + tên riêng
  của trang; hiện mới đọc được tên cặp từ 4 ảnh).
- Can giờ rơi cung 5 ở bàn ÂM cục (mới chỉ có V4a ở dương cục).
- Ranh giới tiết khí (mốc giờ chính xác khi tiết giao) — chỉ có Tiểu Hàn giao
  21:59:56 ngày 05/01/2027.

## 9. Thay đổi code (dự kiến)

| File | Thay đổi |
|---|---|
| `pubspec.yaml` | `ephemeris_lite` (nếu chưa có), assets `assets/data/kymon/` |
| `lib/kymon/**` (mới) | model, logic, data, pages như mục 7.1 |
| `lib/core/lunar/` (dời + nâng cấp) | đưa `LunarService` từ `lib/kinhdich/logic/` sang dùng chung; thêm trụ can chi đủ 4 trụ |
| `lib/app.dart` | route Kỳ Môn thật |
| `lib/core/history/*` | loại `kymon` + widget hiển thị |
| `lib/core/data_credits/data_credits_page.dart` | +1 mục credit |
| `test/kymon/**`, `test/fixtures/kymon/*.json` | vector 12 bàn (mục 8) |

## 10. Kiểm thử

- `kymon_bang_cuc_test`: bảng cục khớp bài ca + 5 giá trị đã xác minh bằng vector
  (Tiểu tuyết thượng 5 / trung 8 / hạ 2, Đại tuyết hạ 1, Đông chí trung 7).
- `kymon_engine_test`: **12 vector** trùng 100% ở 9 cung × 8 lớp + 2 nhãn (kể cả cửa thiên bàn); phần
  đầu (bát tự,
  không vong, tiết, nguyên, cục, nhãn trực phù) trùng 5/5 bàn đọc được.
- `kymon_truc_su_test`: quy tắc trực sử trùng 6/6 điểm gốc + vector bổ sung.
- `kymon_gio_ty_test`: vector 23:30 (trang đổi ngày lúc 23h hay không).
- Test dữ liệu: JSON diễn giải đủ 8 thần + 8 cửa + 9 tinh + 10 can + thuật ngữ.
- Widget test: nhập → ra bàn 9 ô + phần đầu; bấm cung → chi tiết.
- `flutter analyze` 0 issue; toàn bộ test hiện có vẫn pass.

## 11. Phần để builder quyết định

- Quy tắc trực sử ĐÃ kiểm trên 6 bàn mới (mục 7.2 bước 9) → **coi là chốt**. Việc
  còn lại (nên làm khi tiện, không chặn): bàn giờ can Giáp, bàn âm cục có can giờ
  rơi cung 5, bàn quanh ranh giới tiết khí; nếu lệch → DỪNG và báo chủ nhân.
- Cách tính giờ giao tiết bằng `ephemeris_lite` (đơn vị, múi giờ) — đối chiếu
  với 2 mốc đã biết (Tiểu tuyết 14:22:41 22/11/2026, Đông chí 03:49:54 22/12/2026,
  GMT+7) và với `lap_xuan_map.json`.
- Tên trường, cấu trúc JSON diễn giải, thang điểm gợi ý, chi tiết bố cục.
- Có tách `LunarService` ra `lib/core/` ngay hay để sau.

## 12. Rủi ro

| Rủi ro | Xử lý |
|---|---|
| ~~Quy tắc trực sử chưa kiểm trên bàn mới~~ **ĐÃ CHỐT** — 12/12 bàn khớp | giữ nguyên; vài ca biên chưa có vector thì ghi rõ trong app |
| Chưa có vector giờ Tý muộn, can giờ Giáp | lấy thêm từ trang khi tiện; trước đó những ca này đánh dấu "chưa kiểm chứng" |
| Chưa tái dựng được bảng "thập can khắc ứng" dưới ảnh | đợt 1 không hiển thị bảng này; ghi TODO trong spec |
| Nhãn "Thiên Ấn" ở B1 khác tên sao mô hình cho ("Thiên Anh") | app hiển thị theo mô hình; ghi chú; hỏi lại nếu chủ nhân thấy sai |
| Trang đổi thuật toán | app không gọi trang; vector đã lưu là chuẩn |
| Diễn giải tự viết chưa kiểm chứng | nhãn "tham khảo"; chủ nhân duyệt; tách JSON khỏi code để sửa dễ |
| `ephemeris_lite` tính tiết khí lệch phút | so với 2 mốc đã biết; cho sai số ±2 phút; nếu lệch hơn thì báo |
| Đọc nhầm ảnh | cắt phóng to vùng thông tin; kiểm chéo bằng dữ kiện độc lập (bát tự, không vong) |

## 13. Quyết định tôi tự chốt (chủ nhân sửa được)

1. Nhập theo dương lịch + GMT+7 (trang cũng vậy); chưa hỗ trợ chọn múi giờ.
2. Giờ Tý muộn (23:00–24:00) xử lý theo trang — **ĐÃ CHỐT: đổi trụ ngày sang hôm
   sau** (vector K1: 05/12/2026 23:30 → ngày Giáp Dần, giờ Giáp Tý, khớp 8/8 cung).
3. Đợt 1 không có bảng thập can khắc ứng (để sau).
4. "Gợi ý phương hướng/khung giờ" là thuật toán chấm điểm đơn giản do tôi đề xuất,
   không phải phép cổ truyền có nguồn — hiển thị kèm câu giải thích.
5. Thứ tự làm: Tử Vi trước, Kỳ Môn sau (trùng mục 13 spec Tử Vi).
6. Trụ năm tính theo Lập xuân (cách quen của Kỳ Môn) — chưa có vector quanh Lập
   xuân/Tết để biết trang làm gì; 12 bàn hiện có đều không phân biệt được.
8. **Quy tắc cung 5** (P/F/Z rơi cung 5) — xem mục 7.2 bước 10. Đã kiểm ở 6 bàn mới.
   > **ĐÍNH CHÍNH 2026-12-06:** nhánh **"Z = 5 → gửi cung 2"** mới chỉ được chứng minh ở
   > **ÂM CỤC** (V2, V5); V4 (dương cục) có Z = 3, không kiểm chứng nhánh này.
   > Cần thêm một bàn dương cục có Z = 5.
   Riêng "nhãn trực phù lấy cung NGUYÊN, nhãn trực sử lấy cung ĐÃ GỬI" là điểm dễ
   sai nhất — builder phải viết test riêng cho 2 nhãn này.
7. Diễn giải tự viết đi vào app kèm nhãn "tham khảo", mỗi mục có trường `nguon`;
   chủ nhân duyệt gom cuối (không chặn giữa đường) — giống quy ước 7.12 doc tổng.

## Phụ lục A — Bảng cục 24 tiết (thượng / trung / hạ)

Nguồn: bài ca cổ *Âm dương độn nhị chí hoàn hương đồ*. **Đã đối chiếu nguyên văn
README `arc119226/qimen_dunjia` ngày 2026-12-05: khớp 24/24 ô**; 5 giá trị khớp
vector trang.

Dương độn (từ Đông chí): Đông chí 1-7-4 · Tiểu hàn 2-8-5 · Đại hàn 3-9-6 · Lập
xuân 8-5-2 · Vũ thủy 9-6-3 · Kinh trập 1-7-4 · Xuân phân 3-9-6 · Thanh minh
4-1-7 · Cốc vũ 5-2-8 · Lập hạ 4-1-7 · Tiểu mãn 5-2-8 · Mang chủng 6-3-9.
Âm độn (từ Hạ chí): Hạ chí 9-3-6 · Tiểu thử 8-2-5 · Đại thử 7-1-4 · Lập thu
2-5-8 · Xử thử 1-4-7 · Bạch lộ 9-3-6 · Thu phân 7-1-4 · Hàn lộ 6-9-3 · Sương
giáng 5-8-2 · Lập đông 6-9-3 · Tiểu tuyết 5-8-2 · Đại tuyết 4-7-1.
