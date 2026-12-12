# Nghiên cứu Kỳ Môn Độn Giáp cho app Tinh Quẻ

> **Ngày nghiên cứu:** 11/12/2026. **Phạm vi:** chỉ nghiên cứu, KHÔNG sửa `lib/`, không build, không push.
> **Nhãn độ tin cậy** (theo quy ước tài liệu Tinh Quẻ cũ): **[ĐÃ XÁC MINH]** — đối chiếu trực tiếp code/dữ liệu/ảnh mẫu hoặc nhiều nguồn độc lập khớp nhau; **[TỔNG HỢP]** — kiến thức truyền thống phổ biến, tổng hợp từ nguồn thứ cấp; **[TRANH CÃI]** — các trường phái/sách nói khác nhau, app phải ghi rõ quy ước đã chọn.
> **Lưu ý:** phần luận cát hung là quy ước môn phái, không phải sự kiện kiểm chứng được. Phần bản quyền là tóm tắt thông tin, không phải tư vấn pháp lý. Không chép nội dung sách còn bản quyền; chỉ tóm tắt ý và ghi nguồn.
> **Trạng thái tiền lệ:** module Kỳ Môn đã có spec duyệt 05/12/2026 (`docs/superpowers/specs/2026-12-05-ky-mon-don-giap-design.md`) và plan triển khai 14 task (`docs/superpowers/plans/2026-12-05-tinhque-ky-mon-don-giap.md`). Tài liệu này kế thừa spec/plan đó, bổ sung nghiên cứu dữ liệu, nguồn chuẩn B7 mới và thiết kế module cập nhật theo trạng thái repo ngày 11/12/2026. Không thiết kế lại engine.

---

## 1. Nguồn chuẩn bắt buộc — Tinh Bàn Kỳ Môn, tuvivietnam.vn / Câu lạc bộ Phong thuỷ Thăng Long

**Chuẩn đối chiếu chính cho fixture/test engine** (đã duyệt trong spec 05/12/2026). Trang: `https://tuvivietnam.vn/kymon/tinhbankymon`. Trang chỉ cho xem/tải ảnh bàn, **không phải API**; app không gọi mạng tới trang lúc chạy — chỉ dùng làm chuẩn đối chiếu ngoại tuyến (oracle) khi kiểm thử engine. [ĐÃ XÁC MINH]

### 1.1. Vector B7 — bàn mẫu đã đối chiếu khớp 100% [ĐÃ XÁC MINH]

Ảnh mẫu chủ nhân gửi 11/12/2026 16:51, file `~/workspace/user/files/1000101695_0_6kf3.jpg` (SHA-256 `dce182f2d6ef367eac2c6a5814ecb4ed1d1968f6a865d426c3902e403342c1e8`). Đã đọc ảnh trực tiếp và đối chiếu bằng thuật toán spec 7.2: **khớp 100% ở mọi lớp**. Đặt tên **B7**, sau B1–B6/V1–V3/K1/K3/V5.

**Phiếu đầu bàn (đọc từ ảnh):**

| Trường | Giá trị |
|---|---|
| Giờ lập quẻ | 16h51'11" ngày 11/12/2026 dương lịch, ngày 3/11/2026 âm lịch |
| Phương pháp | Chuyển Bàn – Sách Bổ Tức ngày |
| Bát tự | Năm **Bính Ngọ**, tháng **Canh Tý**, ngày **Kỷ Mùi**, giờ **Nhâm Thân** |
| Không vong | Năm Dần Mão, tháng Thìn Tỵ, ngày Tý Sửu, giờ Tuất Hợi |
| Tiết | **Đại Tuyết** 9:52:3 ngày 7/12/2026; ngày đầu tiết khí 2026/12/7 giờ 9 |
| Nguyên / Cục | **Hạ Nguyên, Âm Độn Nhất Cục** |
| Trực Phù | Thiên Bồng Lạc Cung 6 |
| Trực Sử | Hưu Môn Lạc Cung 2 |

**Kiểm chứng tay (tính độc lập lại, khớp toàn bộ):**

- Đại Tuyết Hạ nguyên theo bảng cục âm 4-7-1 → **Âm 1 cục** ✓ (xem bảng mục 10).
- Ngày 11/12/2026 = **Kỷ Mùi** ✓ — công thức `(JDN + 49) mod 60` (JDN 2461368 → dư 55 → Kỷ Mùi); tháng Canh Tý đúng quy tắc Ngũ Hổ Độn (năm Bính → tháng Tý can Canh); giờ Nhâm Thân đúng quy tắc Ngũ Thử Độn (ngày Kỷ → giờ Thân can Nhâm).
- Không vong: năm Bính Ngọ (tuần Giáp Thìn) → Dần Mão ✓; tháng Canh Tý (tuần Giáp Ngọ) → Thìn Tỵ ✓; ngày Kỷ Mùi (tuần Giáp Dần) → Tý Sửu ✓; giờ Nhâm Thân (tuần Giáp Tý) → Tuất Hợi ✓.
- Trục: giờ Nhâm Thân thuộc tuần Giáp Tý, Giáp ẩn dưới Mậu → P = 1 (Thiên Bồng bản vị cung 1) ✓. Can giờ Nhâm ở địa bàn cung 6 → F = 6 ✓ (địa bàn Âm 1: Mậu 1, Kỷ 9, Canh 8, Tân 7, Nhâm 6, Quý 5, Đinh 4, Bính 3, Ất 2).
- g' = vị trí Nhâm Thân trong tuần Giáp Tý = 8 (0-index) → Z = P = 1 đi 8 bước nghịch qua cung số → **cung 2** ✓; trực sử môn = cửa bản vị P = 1 = **Hưu Môn** ✓.
- s1 = (idx F − idx P) mod 8 = 7; s2 = (idx Z − idx P) mod 8 = 5 (vòng Lộ thư `[1,8,3,4,9,2,7,6]`).

**Bàn 3×3 đầy đủ (đọc từ ảnh; Nam lên trên, theo đúng bố cục trang):**

| Cung | Thần | Cửa thiên + can thiên | Sao thiên + can địa | Sao địa bàn + cung/số/cửa địa bàn |
|---|---|---|---|---|
| Tốn 4 (ĐN, Mộc) | Bạch Hổ | Kinh + Kỷ | Anh + Đinh | Thiên Phụ — Tốn 4 — Đỗ |
| Ly 9 (Nam, Hỏa) | Lục Hợp | Khai + Ất | Nhuế + Kỷ | Thiên Anh — Ly 9 — Cảnh — kèm dòng **"Cầm Quý"** |
| Khôn 2 (TN, Thổ) | Thái Âm | Hưu + Tân | Trụ + Ất | Thiên Nhuế — Khôn 2 — Tử |
| Chấn 3 (Đông, Mộc) | Huyền Vũ | Tử + Đinh | Phụ + Bính | Thiên Xung — Chấn 3 — Thương |
| Trung 5 | — | — | — | **Quý** (can giữa, chữ lớn) |
| Đoài 7 (Tây, Kim) | Đằng Xà | Sinh + Nhâm | Tâm + Tân | Thiên Trụ — Đoài 7 — Kinh |
| Cấn 8 (ĐB, Thổ) | Cửu Địa | Cảnh + Bính | Xung + Canh | Thiên Nhậm — Cấn 8 — Sinh |
| Khảm 1 (Bắc, Thủy) | Cửu Thiên | Đỗ + Canh | Nhậm + Mậu | Thiên Bồng — Khảm 1 — Hưu |
| Càn 6 (TB, Kim) | Trực Phù | Thương + Mậu | Bồng + Nhâm | Thiên Tâm — Càn 6 — Khai |

**Kiểm chứng bàn tay (tính lại độc lập từ F/Z/s1/s2, khớp ảnh):**

- Thiên bàn can/sao: sao xoay cứng theo vòng Lộ thư đúng s1 = 7 bước (Bồng 1→6, Tâm 6→7, Trụ 7→2, Anh 9→4, Nhuế 2→9, Phụ 4→3, Xung 3→8, Nhâm 8→1); can thiên đi theo sao (sao mang can địa của cung gốc: Bồng mang Mậu, Tâm mang Nhâm, Trụ mang Tân, Anh mang Kỷ, Nhuế mang Ất, Phụ mang Đinh, Xung mang Bính, Nhâm mang Canh) — khớp ảnh ở cả 8 cung.
- Cửa: xoay đúng s2 = 5 bước (Hưu 1→2, Sinh 8→7, Thương 3→6, Đỗ 4→1, Cảnh 9→8, Tử 2→3, Kinh 7→4, Khai 6→9) — khớp ảnh ở cả 8 cung.
- Bát thần: Trực Phù cung 6, rồi **âm nghịch** theo cùng một dãy: Đằng Xà 7, Thái Âm 2, Lục Hợp 9, Bạch Hổ 4, Huyền Vũ 3, Cửu Địa 8, Cửu Thiên 1 — khớp ảnh. **[ĐÃ XÁC MINH — xem tranh cãi ở mục 8.3]**
- Dòng **"Cầm Quý" ở cung Ly 9** — giải thích: Thiên Cầm theo can giữa Quý, sau dịch s1 = 7 từ vị trí gửi cung 2 rơi vào Ly 9 (khớp quy luật đã rút từ B1/B3/V5: vị trí Cầm = cung 2 dịch s1 bước theo vòng Lộ thư; cũng tương đương "Thiên Cầm theo Thiên Nhuế", vì Nhuế cũng từ cung 2 dịch s1 bước → Ly 9). [ĐÃ XÁC MINH]
- Trung cung hiển thị can giữa **Quý** chữ lớn; can này không gộp vào cung gửi trên bản hiển thị của trang (chỉ sao Cầm là di chuyển). [ĐÃ XÁC MINH — cách hiển thị của trang chuẩn]

**Bảng cách cục / thập can khắc ứng dưới bàn (10 cặp có mặt trong bàn này):**

| Cặp can | Tên cách (đọc từ ảnh) | Nguồn trong bàn |
|---|---|---|
| Kỷ Đinh | Chu Tước Nhập Mộ | Cung Tốn 4 (thiên Kỷ / địa Đinh) |
| Đinh Bính | Tinh Tùy Nguyệt Chuyển | Cung Chấn 3 (thiên Đinh / địa Bính) |
| Bính Canh | Huỳnh Nhập Thái Bạch | Cung Cấn 8 (thiên Bính / địa Canh) |
| Tân Quý | Thiên Lao Hoa Cái | Can thiên Tân (Khôn 2) + can giữa Quý |
| Ất Kỷ | Nhật Kỳ Nhập Mộ | Cung Ly 9 (thiên Ất / địa Kỷ) |
| Quý Kỷ | Hoa Cái Địa Hội | Can giữa Quý + can địa Kỷ (Ly 9, nơi Cầm đóng) |
| Canh Mậu | Thiên Ất Phục Cung | Cung Khảm 1 (thiên Canh / địa Mậu) |
| Tân Ất | Bạch Hổ Xướng Cuồng | Cung Khôn 2 (thiên Tân / địa Ất) |
| Nhâm Tân | Đằng Xà Tương Triền | Cung Đoài 7 (thiên Nhâm / địa Tân) |
| Mậu Nhâm | Thanh Long Phá Ngọc | Cung Càn 6 (thiên Mậu / địa Nhâm) |

8 cặp = thiên/địa can từng cung (trừ trung cung) + 2 cặp liên quan can giữa Quý. Đây là **dữ liệu đợt 2, chưa đủ bảng ~90 mục** thập can khắc ứng — cần thu thập tiếp (mục 20).

**Bố cục trang cần ghi (đọc từ ảnh):** đầu trang có liên kết "Lá Số Tứ Trụ" và "La Kinh Phong Thủy"; tiêu đề "CÂU LẠC BỘ PHONG THUỶ THĂNG LONG" + `https://www.phongthuythanglong.vn` + "KỲ MÔN ĐỘN GIÁP BÀN"; phiếu đầu gồm bát tự, không vong, tiết, ngày đầu tiết khí, nguyên, cục, trực phù, trực sử; dưới bàn có bảng cách cục/khắc ứng và nút "Tải Tinh bàn". [ĐÃ XÁC MINH]

**Lưu ý quan trọng:** B7 cùng ngày với B3 (11/12/2026, Đại Tuyết Hạ nguyên Âm 1) nhưng khác giờ (B3 01:30 giờ Ất Sửu, B7 16:51 giờ Nhâm Thân) — cặp này chứng minh cùng một ngày/tiết/nguyên/cục nhưng bàn đổi theo giờ. **B7 KHÔNG lấp được các ca biên còn thiếu** (dương cục Z = 5, âm cục F = 5 — mới có 1 vector V3, chưa đủ độc lập, giờ can Giáp, ranh giới tiết khí) — ghi rõ vẫn thiếu (mục 20).

### 1.2. Hệ quả của B7 đối với quy ước engine

B7 là **chuẩn quyết định** khi có mâu thuẫn giữa các nguồn thứ cấp:

1. **Bát thần Âm độn:** thứ tự thần giữ nguyên một dãy (Trực Phù, Đằng Xà, Thái Âm, Lục Hợp, Bạch Hổ, Huyền Vũ, Cửu Địa, Cửu Thiên), chỉ đổi **chiều** đặt (dương thuận, âm nghịch theo vòng Lộ thư). Nguồn mykfortune/Tongzong ghi dãy âm đảo ngược (Trực Phù, Cửu Thiên, Cửu Địa, …) là **[TRANH CÃI]** — app theo B7/tuvivietnam.
2. **Thiên Cầm:** vị trí = cung 2 dịch s1 bước (tương đương "theo Thiên Nhuế"); **không** cố định gửi Khôn 2. Quy ước "gửi Khôn cố định" chỉ đúng khi s1 = 0.
3. **Trung cung:** can giữa hiển thị tại trung cung (không gộp vào cung gửi trên bản hiển thị); sao Cầm di chuyển theo quy tắc trên.
4. **Giờ Tý / đổi ngày:** B7 không kiểm được (16:51 ban ngày); giữ theo quy ước chung của app (mục 21, quyết định cần chốt).

---

## 2. Kỳ Môn Độn Giáp là gì

**Kỳ Môn Độn Giáp** (奇門遁甲, Qimen Dunjia / Qi Men Dun Jia) là một trong **Tam Thức** (三式) — ba phép thức lớn của thuật số cổ — cùng với Thái Ất (太乙) và Lục Nhâm (大六壬). [TỔNG HỢP] Tách từng chữ theo cách giảng phổ biến trong tài liệu Việt (Vũ Giới, Nhật Nguyệt):

- **Kỳ** = Tam Kỳ: ba thiên can Ất, Bính, Đinh (tượng Nhật–Nguyệt–Tinh: Ất Nhật kỳ, Bính Nguyệt kỳ, Đinh Tinh kỳ).
- **Môn** = Bát Môn: tám cửa Hưu, Sinh, Thương, Đỗ, Cảnh, Tử, Kinh, Khai.
- **Độn Giáp** = giấu Giáp: can Giáp đứng đầu mười can, không xuất hiện trực tiếp trên bàn mà ẩn dưới sáu can Mậu, Kỷ, Canh, Tân, Nhâm, Quý (Lục Nghi). Sáu Giáp (Giáp Tý, Giáp Tuất, Giáp Thân, Giáp Ngọ, Giáp Thìn, Giáp Dần) là sáu tuần thủ của vòng 60 can chi.

**Bản chất:** hệ thống lịch pháp – thuật số: dựng một bàn 3×3 (cửu cung Lạc Thư) theo **thời điểm** (tiết khí + can chi giờ), xếp lên đó Tam Kỳ Lục Nghi, Cửu Tinh, Bát Môn, Bát Thần, rồi xét thế thuận nghịch từng phương vị để chọn thời điểm/phương hướng hành động (xu cát tị hung), khác Bát Tự (lập theo giờ sinh một người) và khác Tử Vi (lập theo giờ sinh + âm lịch). [TỔNG HỢP]

**Nguồn gốc — sử và truyền thuyết** [TỔNG HỢP, có tranh cãi về tác giả]: truyền thuyết gán cho Hoàng Đế (đánh Xi Vưu, được thần nữ trao binh thư; Phong Hậu soạn phép; 4.320 cục → 1.080 → 72 → 18). Hệ thống hoàn chỉnh với đủ bốn bàn như hiện nay chỉ được ghi nhận rõ trong sách vở **từ đời Tống** trở đi, phát triển mạnh Minh–Thanh; Gia Cát Lượng dùng Kỳ Môn trong *Tam quốc diễn nghĩa* là hư cấu văn học. Sách cổ cốt lõi: *Yên Ba Điếu Tẩu Ca* (煙波釣叟歌, tương truyền Triệu Phổ đời Tống làm ca, Trì Kỷ đời Minh cú giải), *Độn Giáp Diễn Nghĩa* (遁甲演義, Trình Đạo Sinh đời Minh, có trong Tứ Khố Toàn Thư), *Kỳ Môn Độn Giáp Thống Tông* (奇門遁甲統宗, đời Minh), *Độn Giáp Phù Ứng Kinh* (遁甲符應經, đời Tống, niên hiệu Cảnh Hựu 1034–1038 — văn bản sớm nhất ghi cả ba phương pháp định cục), *Thái Bạch Âm Kinh* (Lý Thuyên đời Đường). Văn bản cổ (trước 1911) thuộc phạm vi công cộng; **bản dịch/chú giải/cú giải hiện đại và bản in có chấm câu của nhà xuất bản hiện đại thì không** — chỉ tóm tắt ý, không chép nguyên văn bản hiện đại (mục 17).

**Số cục:** 4.320 (360 ngày × 12 giờ) → 1.080 (9 dương × 60 + 9 âm × 60) → 72 (24 tiết × 3 nguyên) → 18 (9 dương + 9 âm) — đây là các cách đếm nén của cùng một hệ, không phải hệ khác nhau. [TỔNG HỢP]

---

## 3. Lịch pháp & can chi — đầu vào của mọi bàn

### 3.1. Tứ trụ [ĐÃ XÁC MINH — khớp công thức chuẩn + kiểm bằng JDN]

- **Năm:** (năm − 4) mod 60, 0 = Giáp Tý. Năm trụ đổi tại **Lập Xuân** (tiết khí), không phải Tết âm lịch. [TỔNG HỢP — đây là quy ước mệnh lý; app Tử Vi hiện dùng mốc Tết cho năm chi, Kỳ Môn phải dùng Lập Xuân, khác nhau, cần ghi rõ]
- **Tháng:** chi theo tiết khí (12 "tiết" — không phải tháng âm lịch, không phải tháng dương lịch); can theo **Ngũ Hổ Độn**: năm Giáp/Kỷ → tháng Dần can Bính; Ất/Canh → Mậu; Bính/Tân → Canh; Đinh/Nhâm → Nhâm; Mậu/Quý → Giáp; rồi tiến dần (vd năm Bính → tháng Tý can Canh — khớp B7: tháng Canh Tý).
- **Ngày:** đếm liên tục từ cổ, công thức **(JDN + 49) mod 60** (0 = Giáp Tý). Đã kiểm: JDN 2000-01-01 = 2451545 (đúng giá trị chuẩn); 2024-02-10 (Tết Giáp Thìn) = Giáp Thìn; 2026-06-07 = Nhâm Tý; 2026-12-11 = Kỷ Mùi (khớp B7). [ĐÃ XÁC MINH]
  - Cảnh báo kiểm chứng: một nguồn tra cứu (masterseanchan.com) ghi ngày 2026-06-07 là Ất Mão — **sai**, đối chiếu 3 nguồn độc lập + công thức JDN đều ra Nhâm Tý. Bài học: luôn đối chiếu can chi ngày bằng công thức, không tin một bảng tra.
- **Giờ:** chi theo 12 giờ đôi (Tý 23–1h … Hợi 21–23h); can theo **Ngũ Thử Độn**: ngày Giáp/Kỷ → giờ Tý can Giáp; Ất/Canh → Bính; Bính/Tân → Mậu; Đinh/Nhâm → Canh; Mậu/Quý → Nhâm; rồi tiến dần (vd ngày Kỷ → giờ Thân can Nhâm — khớp B7: giờ Nhâm Thân).
- **Đổi ngày:** [TRANH CÃI] — 23:00 đổi ngày (Tý mở ngày mới, can chi ngày đổi) vs 00:00 đổi ngày. App Tử Vi/Mai Hoa hiện mặc định ngày hiện tại cho Tý khuya (setting `tyMoNgayMoi = false`); Kỳ Môn chuẩn mực đa số đổi ngày lúc 23:00 (vd qimen-rs mặc định `zi_start` 23:00; astralogy.org đổi trụ ngày lúc 23:00). Cần chủ nhân chốt (mục 21).

### 3.2. Tiết khí — xương sống của Kỳ Môn [ĐÃ XÁC MINH về nguyên tắc; số liệu theo nguồn thiên văn]

- 24 tiết khí = Mặt Trời đi mỗi 15° hoàng kinh (định khí pháp, chuẩn hiện đại từ lịch Thời Hiến 1645; cổ dùng bình khí pháp chia đều năm — hai cách lệch nhau vài chục phút đến vài giờ, [TRANH CÃI] nhưng thực hành hiện đại dùng định khí). [TỔNG HỢP]
- Kỳ Môn **dùng tiết khí, không dùng tháng âm lịch** — khác Tử Vi/Mai Hoa. Tháng nhuận âm lịch không ảnh hưởng bàn Kỳ Môn. [ĐÃ XÁC MINH]
- Giờ tiết khí phải chính xác tới phút (phương pháp Chiết Bổ chuyển cục đúng khoảnh khắc giao tiết; sai vài phút gần ranh giới là sai cả bàn). Nguồn số liệu: `ephemeris_lite` đã có trong app (tính được thời điểm tiết khí — mục 18) hoặc bảng mốc tiết khí Nhat Nguyệt (app đã có `lap_xuan_map.json` 1900–2100 nhưng **chỉ có Lập Xuân**, cần thêm 23 tiết còn lại).
- Ví dụ mốc đã kiểm: **Mang Chủng 2026 = 05/06/2026 15:48 UTC = 23:48 CST (UTC+8) = 22:48 GMT+7** (nhiều nguồn khớp: Wikipedia bảng tiết khí, lunarnewyear.net, Đài thiên văn Đài Bắc; lưu ý một nguồn ghi 22:14 là sai lệch). Hạ Chí 2026 = 21/06 16:24 CST. Đại Tuyết 2026 = 07/12 09:52:03 (giờ hiển thị trên trang chuẩn B7; múi giờ hiển thị của trang là giờ địa phương VN).

---

## 4. Cửu cung (九宮) — khung bàn

Chín cung theo **Lạc Thư / Hậu Thiên Bát Quái**, Nam lên trên (khác bản đồ hiện đại): [ĐÃ XÁC MINH — khớp mọi nguồn + ảnh B7]

| Cung | Quái | Phương | Ngũ hành | Số |
|---|---|---|---|---|
| 1 Khảm | ☵ | Bắc | Thủy | 1 |
| 2 Khôn | ☷ | Tây Nam | Thổ | 2 |
| 3 Chấn | ☳ | Đông | Mộc | 3 |
| 4 Tốn | ☴ | Đông Nam | Mộc | 4 |
| 5 Trung | — | Giữa | Thổ | 5 |
| 6 Càn | ☰ | Tây Bắc | Kim | 6 |
| 7 Đoài | ☱ | Tây | Kim | 7 |
| 8 Cấn | ☶ | Đông Bắc | Thổ | 8 |
| 9 Ly | ☲ | Nam | Hỏa | 9 |

- **Vòng Lộ thư** (thứ tự xoay bàn): `[1, 8, 3, 4, 9, 2, 7, 6]` — thứ tự các cung khi sao/cửa/thần di chuyển; trung cung 5 không tham gia vòng. [ĐÃ XÁC MINH — khớp mykfortune, qimen-rs, qimen-dunjia-engine, và kiểm bằng B7]
- Trung cung 5 không có cửa, không có phương; sao Cầm + can giữa phải gửi sang cung khác (mục 1.1, 11.3). [ĐÃ XÁC MINH]
- Bố cục hiển thị chuẩn (theo trang tuvivietnam/B7): 3×3, Nam (Ly 9) ở trên, Bắc (Khảm 1) ở dưới; mỗi ô ghi thần, cửa thiên + can thiên, sao thiên + can địa, sao địa bàn + cung/số/cửa địa bàn; trung cung ghi can giữa chữ lớn. [ĐÃ XÁC MINH]

---

## 5. Tam Kỳ Lục Nghi (三奇六儀)

Mười can chia làm hai nhóm; can Giáp không bao giờ xuất hiện trực tiếp: [ĐÃ XÁC MINH]

| Nhóm | Can | Ghi nhớ |
|---|---|---|
| Lục Nghi (六儀) | Mậu, Kỷ, Canh, Tân, Nhâm, Quý | Giấu Giáp: Giáp Tý→Mậu, Giáp Tuất→Kỷ, Giáp Thân→Canh, Giáp Ngọ→Tân, Giáp Thìn→Nhâm, Giáp Dần→Quý |
| Tam Kỳ (三奇) | Ất, Bính, Đinh | Ất Nhật kỳ, Bính Nguyệt kỳ, Đinh Tinh kỳ |

- **Địa bàn** (lớp tĩnh): 9 can xếp theo thứ tự **Mậu, Kỷ, Canh, Tân, Nhâm, Quý, Đinh, Bính, Ất**, bắt đầu từ cung = số cục, đi **thuận** (dương độn, tăng số cung) hoặc **nghịch** (âm độn, giảm số cung). [ĐÃ XÁC MINH — khớp Tongzong qua mykfortune + *Độn Giáp Diễn Nghĩa* (Dương 1: Đinh 7, Bính 8, Ất 9; Âm 9: Đinh 3, Bính 2, Ất 1)]
  - Điểm dễ nhầm: sách nói "dương Lục Nghi thuận, Tam Kỳ nghịch" — "nghịch" ở đây chỉ **thứ tự can** Đinh→Bính→Ất là ngược, không phải chiều đặt cung. [TỔNG HỢP]
- **Thiên bàn** (lớp động): cùng 9 can, xoay cứng theo sao Trực Phù (mục 9/12).
- Ngũ hành can: Giáp Ất Mộc, Bính Đinh Hỏa, Mậu Kỷ Thổ, Canh Tân Kim, Nhâm Quý Thủy. [TỔNG HỢP]

---

## 6. Cửu tinh (九星)

Chín sao, tên Kỳ Môn + tên Bắc Đẩu tương ứng + cung gốc + ngũ hành (lấy theo **cung**, không theo sao): [ĐÃ XÁC MINH]

| Sao | Bắc Đẩu | Cung gốc | Hành | Tính thường ghi* |
|---|---|---|---|---|
| Thiên Bồng 天蓬 | Tham Lang | Khảm 1 | Thủy | Hung |
| Thiên Nhuế 天芮 | Cự Môn | Khôn 2 | Thổ | Hung |
| Thiên Xung 天沖 | Lộc Tồn | Chấn 3 | Mộc | Cát |
| Thiên Phụ 天輔 | Văn Khúc | Tốn 4 | Mộc | Cát |
| Thiên Cầm 天禽 | Liêm Trinh | Trung 5 | Thổ | Trung |
| Thiên Tâm 天心 | Vũ Khúc | Càn 6 | Kim | Cát |
| Thiên Trụ 天柱 | Phá Quân | Đoài 7 | Kim | Hung |
| Thiên Nhậm 天任 | Tả Phụ | Cấn 8 | Thổ | Cát |
| Thiên Anh 天英 | Hữu Bật | Ly 9 | Hỏa | Trung |

\* Tính cát/hung của sao là quy ước môn phái, khác nguồn ghi khác nhau ở sao trung tính — [TỔNG HỢP]. Sao Cầm không có cửa riêng (gửi Khôn), xem mục 1.1/11.3.

---

## 7. Bát môn (八門)

Tám cửa (nhân bàn), cửa nào theo sao nào (cửa bản vị = cung gốc của sao): [ĐÃ XÁC MINH]

| Cửa | Hán | Cung gốc (theo sao) | Hành | Nhóm |
|---|---|---|---|---|
| Hưu Môn | 休門 | Khảm 1 (theo Bồng) | Thủy | **Tam Cát Môn** |
| Sinh Môn | 生門 | Cấn 8 (theo Nhậm) | Thổ | **Tam Cát Môn** |
| Thương Môn | 傷門 | Chấn 3 (theo Xung) | Mộc | Hung |
| Đỗ Môn | 杜門 | Tốn 4 (theo Phụ) | Mộc | Trung/hung |
| Cảnh Môn | 景門 | Ly 9 (theo Anh) | Hỏa | Trung |
| Tử Môn | 死門 | Khôn 2 (theo Nhuế) | Thổ | Hung |
| Kinh Môn | 驚門 | Đoài 7 (theo Trụ) | Kim | Hung |
| Khai Môn | 開門 | Càn 6 (theo Tâm) | Kim | **Tam Cát Môn** |

- **Tam Cát Môn: Hưu, Sinh, Khai** — ba cửa tốt định hướng hành sự (nhưng phải xét thêm Tam Kỳ, cách cục, vượng suy — không đọc riêng cửa). [TỔNG HỢP]
- Khi tuần thủ rơi vào trung cung (vd Dương 1 tuần Giáp Thìn): Trực Phù = Thiên Cầm, Trực Sử = **Tử Môn** (cửa của cung gửi Khôn 2). [ĐÃ XÁC MINH — theo *Độn Giáp Diễn Nghĩa*]

---

## 8. Bát thần (八神)

### 8.1. Danh sách [ĐÃ XÁC MINH về danh sách; tên gọi có biến thể, xem 8.3]

| Thần | Hán | Tính thường ghi* |
|---|---|---|
| Trực Phù (Trực Phù) | 值符 | Cát — thần đứng đầu |
| Đằng Xà | 螣蛇 | Hung — hư trá, quái dị |
| Thái Âm | 太陰 | Cát — âm trợ, mưu kín |
| Lục Hợp | 六合 | Cát — hòa hợp, nhân duyên |
| Bạch Hổ | 白虎 | Hung — uy sát, tranh đấu |
| Huyền Vũ | 玄武 | Hung — trộm cắp, ám muội |
| Cửu Địa | 九地 | Cát — ẩn nhẫn, bền bỉ |
| Cửu Thiên | 九天 | Cát — dương động, vang xa |

\* Tính cát/hung là quy ước. [TỔNG HỢP]

### 8.2. Thứ tự đặt thần [ĐÃ XÁC MINH theo chuẩn B7]

Bắt đầu từ cung Trực Phù, đi theo vòng Lộ thư, **cùng một dãy** cả hai độn, chỉ đổi chiều: dương đi thuận, âm đi nghịch:

> Trực Phù → Đằng Xà → Thái Âm → Lục Hợp → Bạch Hổ → Huyền Vũ → Cửu Địa → Cửu Thiên

Kiểm bằng B7 (âm độn, Trực Phù cung 6, đi nghịch): 6 Trực Phù, 7 Đằng Xà, 2 Thái Âm, 9 Lục Hợp, 4 Bạch Hổ, 3 Huyền Vũ, 8 Cửu Địa, 1 Cửu Thiên — khớp ảnh. [ĐÃ XÁC MINH]

### 8.3. Biến thể tên thần [TRANH CÃI]

Một số văn bản cổ (Thống Tông qua mykfortune) dùng **Câu Trần (勾陳)** thay Bạch Hổ và **Chu Tước (朱雀)** thay Huyền Vũ, và ghi dãy âm đảo ngược. Trang chuẩn B7 dùng Bạch Hổ/Huyền Vũ + dãy không đổi. **App theo B7.** Khi đối chiếu engine ngoài (vd qimen-rs, Maximilian-Winter đều dùng 白虎/玄武), chỉ cần map tên, không đổi vị trí. [TRANH CÃI]

---

## 9. Trực Phù / Trực Sử (值符 / 值使)

- **Tuần (旬):** giờ đang xét thuộc tuần 10 giờ nào (6 tuần Giáp trong vòng 60). Tuần thủ (旬首) = ngày Giáp đứng đầu tuần đó.
- **Trực Phù** = sao ở cung có can địa bàn = can ẩn tuần thủ (tức cung mà Giáp ẩn vào). Vd B7: tuần Giáp Tý → Giáp ẩn Mậu → Mậu ở địa bàn cung 1 → Trực Phù = Thiên Bồng (sao cung 1). [ĐÃ XÁC MINH]
- **Trực Sử** = cửa ở cung đó (cửa bản vị của cung). Vd B7: cửa cung 1 = Hưu Môn. [ĐÃ XÁC MINH]
- Khi an bàn: Trực Phù (sao) đem đặt lên **cung có can giờ trên địa bàn** (cung F); Trực Sử (cửa) đếm theo **số thứ tự của giờ trong tuần** (g'), dương thuận âm nghịch theo vòng Lộ thư (xem công thức mục 12). [ĐÃ XÁC MINH — khớp *Yên Ba Điếu Tẩu Ca* qua Vũ Giới + B7 + engine README]
- Lưu ý: Trực Sử **xoay độc lập** với Trực Phù (không rơi cùng cung) — các engine rút gọn hay bỏ qua bước này là sai; qimen-dunjia-engine ghi rõ đây là lỗi phổ biến của lib ngoài. [TỔNG HỢP]

---

## 10. Âm/dương độn, tam nguyên, cục số

### 10.1. Âm/dương độn [ĐÃ XÁC MINH]

- **Dương độn (陽遁):** từ Đông Chí đến trước Hạ Chí. **Âm độn (陰遁):** từ Hạ Chí đến trước Đông Chí. Mốc là **thời điểm giao tiết thật**, không phải ngày. [ĐÃ XÁC MINH]

### 10.2. Tam nguyên — phù đầu (符頭) [ĐÃ XÁC MINH]

Mỗi tiết khí ~15 ngày chia 3 nguyên, mỗi nguyên 5 ngày. Nguyên do **phù đầu** quyết định: phù đầu là ngày Giáp hoặc Kỷ đứng đầu mỗi chu kỳ 5 ngày; nhóm địa chi của phù đầu:

- **Thượng nguyên:** phù đầu chi Tý, Ngọ, Mão, Dậu (vd Giáp Tý, Kỷ Mão, Giáp Ngọ, Kỷ Dậu).
- **Trung nguyên:** phù đầu chi Dần, Thân, Tỵ, Hợi.
- **Hạ nguyên:** phù đầu chi Thìn, Tuất, Sửu, Mùi.

### 10.3. Bảng cục số 24 tiết khí × 3 nguyên [ĐÃ XÁC MINH — khớp ca quyết âm/dương + bảng stem-branch + Nhat Nguyệt]

Ca quyết dương: *"Đông chí Kinh trập nhất thất tứ, Tiểu hàn nhị bát ngũ đồng suy. Xuân phân Đại hàn tam cửu lục, Lập xuân bát ngũ nhị tương tùy. Cốc vũ Tiểu mãn ngũ nhị bát, Vũ thủy cửu lục tam vi kỳ. Thanh minh Lập hạ tứ nhất thất, Mang chủng lục tam cửu vi nghi."*
Ca quyết âm: *"Hạ chí Bạch lộ cửu tam lục, Tiểu thử bát nhị ngũ chi gian, Đại thử Thu phân thất nhất tứ, Lập thu nhị ngũ bát độn hoàn, Sương giáng Tiểu tuyết ngũ bát nhị, Đại tuyết tứ thất nhất tương quan, Xử thử bài lai nhất tứ thất, Lập đông Hàn lộ cửu lục tam."*

| Tiết khí | Độn | Thượng | Trung | Hạ |
|---|---|---|---|---|
| Đông Chí 冬至 | Dương | 1 | 7 | 4 |
| Tiểu Hàn 小寒 | Dương | 2 | 8 | 5 |
| Đại Hàn 大寒 | Dương | 3 | 9 | 6 |
| Lập Xuân 立春 | Dương | 8 | 5 | 2 |
| Vũ Thủy 雨水 | Dương | 9 | 6 | 3 |
| Kinh Trập 驚蟄 | Dương | 1 | 7 | 4 |
| Xuân Phân 春分 | Dương | 3 | 9 | 6 |
| Thanh Minh 清明 | Dương | 4 | 1 | 7 |
| Cốc Vũ 穀雨 | Dương | 5 | 2 | 8 |
| Lập Hạ 立夏 | Dương | 4 | 1 | 7 |
| Tiểu Mãn 小滿 | Dương | 5 | 2 | 8 |
| Mang Chủng 芒種 | Dương | 6 | 3 | 9 |
| Hạ Chí 夏至 | Âm | 9 | 3 | 6 |
| Tiểu Thử 小暑 | Âm | 8 | 2 | 5 |
| Đại Thử 大暑 | Âm | 7 | 1 | 4 |
| Lập Thu 立秋 | Âm | 2 | 5 | 8 |
| Xử Thử 處暑 | Âm | 1 | 4 | 7 |
| Bạch Lộ 白露 | Âm | 9 | 3 | 6 |
| Thu Phân 秋分 | Âm | 7 | 1 | 4 |
| Hàn Lộ 寒露 | Âm | 6 | 9 | 3 |
| Sương Giáng 霜降 | Âm | 5 | 8 | 2 |
| Lập Đông 立冬 | Âm | 6 | 9 | 3 |
| Tiểu Tuyết 小雪 | Âm | 5 | 8 | 2 |
| Đại Tuyết 大雪 | Âm | 4 | 7 | **1** |

Kiểm: B7 Đại Tuyết Hạ nguyên → Âm 1 ✓; ví dụ tháng 6 (Mang Chủng Thượng nguyên → Dương 6) ✓.

### 10.4. Siêu thần / tiếp khí / chính thụ [TỔNG HỢP]

Vì 24 tiết × 3 nguyên × 5 ngày = 360 ngày nhưng năm thực ~365,25 ngày, phù đầu và tiết khí lệch dần nhau:

- **Chính thụ (正授):** phù đầu trùng đúng ngày giao tiết (hiếm).
- **Siêu thần (超神):** phù đầu tới **trước** tiết khí (chu kỳ chạy nhanh).
- **Tiếp khí (接氣):** tiết khí tới **trước** phù đầu (chu kỳ chạy chậm).
- Quy tắc cổ: "Siêu thần không quá 9 ngày, tiếp khí không quá 5 ngày" (超不過九，接不過五) — quá thì phải đặt nhuận.

---

## 11. Các trường phái & điểm tranh cãi lớn

### 11.1. Ba phương pháp định cục — tranh cãi trung tâm [TRANH CÃI]

| Phương pháp | Nguyên tắc | Ủng hộ / nguồn | Hệ quả thực hành |
|---|---|---|---|
| **Chiết Bổ (拆補法)** | Tiết khí làm chủ: giao tiết là đổi ngay sang cục tiết mới; phần dư của nguyên cũ "chẻ" ra, "bù" vào cuối tiết mới (tàn thượng–trung–hạ–bổ thượng…) | Đa số thực hành hiện đại; Trương Chí Xuân; ghi sớm nhất trong *Độn Giáp Phù Ứng Kinh* (Tống) | Đơn giản, khớp thiên văn; cần giờ giao tiết chính xác tới phút; vùng nguy hiểm ±2h quanh giao tiết |
| **Trí Nhuận (置閏法)** | Can chi làm chủ: chu kỳ 60 phải đi trọn; khi siêu thần > 9 ngày thì lặp lại cả 3 nguyên của một tiết (nhuận cục, tiết dài gấp đôi 15→30 ngày), chỉ đặt sau Mang Chủng và Đại Tuyết, trước chí | Cổ pháp; *Thống Tông*, *Yên Ba Điếu Tẩu Ca*, *Độn Giáp Diễn Nghĩa*; quân sự/truyền thống | Giữ toàn vẹn vòng 60; phức tạp; có yếu tố quyết đoán thời điểm nhuận |
| **Mao Sơn (茅山法 / Vô Nhuận)** | Từ đúng khoảnh khắc giao tiết dùng Thượng nguyên, sau 60 giờ đổi Trung, sau 60 giờ nữa đổi Hạ; tiết mới tới thì cắt ngang nguyên cũ | Đạo sĩ Mao Sơn (Nguyên–Minh) | Không nhuận, không theo hệ phù đầu chi; đơn giản nhưng bỏ hệ phù đầu |

- Tranh cãi kéo dài từ đời Tống (thế kỷ 11), **không có đáp án chung**. Chỉ khác nhau gần ranh giới tiết khí (~13% thời điểm ngẫu nhiên rơi vào vùng nguy hiểm); phần lớn thời gian trong năm ba pháp cho cùng một cục. [TỔNG HỢP — theo stem-branch + engine đo: Chiết Bổ vs Trí Nhuận khác nhau 41,6% bàn trong một phép đo quét của qimen-dunjia-engine, vì phép đo đó lấy mẫu dày quanh ranh giới; không hiểu con số đó là "tỉ lệ ngày trong năm"]
- **Đa số calculator/app hiện đại dùng Chiết Bổ** (qimen-rs mặc định, astralogy.org mặc định; qimen-dunjia-engine mặc định Chiết Bổ, hỗ trợ cả ba). Trang chuẩn B7 ghi "Sách Bổ Tức ngày" — tức theo sách Bổ (Chiết Bổ). **Đề xuất cho app: mặc định Chiết Bổ, hiển thị rõ phương pháp trên bàn, cho chọn Trí Nhuận/Mao Sơn trong cài đặt (như cách app đã làm với Tết/Lập Xuân).** [TỔNG HỢP + đề xuất] *[Thống nhất 11/12/2026: "Chiết Bổ" và "Sách Bổ" là cùng một pháp 拆補法; tên hiển thị duy nhất trong app là "Chuyển Bàn – Sách Bổ" (khớp B7 + spec 05/12), "Chiết Bổ" chỉ giữ làm alias trong bảng thuật ngữ; bỏ "Tách bổ". Đợt 1 chỉ một pháp, không thêm setting chọn pháp.]*
- **Siêu Thần Tiếp Khí (超神接氣)** là pháp thứ tư trong một số sách (dùng trực tiếp trạng thái siêu/tiếp để chọn cục) — engine qimen-dunjia-engine có mode `shenjieqi`, đối chiếu sách án lệ đạt 91,1% (tự khớp với chính sách đó, không phải "cổ hơn"). Ghi nhận, chưa cần triển khai đợt 1.

### 11.2. Chuyển Bàn vs Phi Bàn [TRANH CÃI]

- **Chuyển Bàn (轉盤, rotating plate):** sao/cửa/thần xoay nguyên khối theo vòng Lộ thư — pháp chính thống, đa số sách + mọi engine đã rà (B7 ghi rõ "Phương Pháp: Chuyển Bàn").
- **Phi Bàn (飛盤, flying plate):** sao nhảy theo quỹ đạo Lạc Thư từng bước (phi cung) — một số phái dùng, cho bàn khác. Nhật Nguyệt ghi rõ hai phái không thống nhất ở điểm này.
- **App đợt 1 chỉ làm Chuyển Bàn** (theo chuẩn B7). Phi Bàn ghi vào backlog, không làm chung.

### 11.3. Gửi cung trung ương [TRANH CÃI — đã có đáp án theo B7]

- Cầm + can giữa: theo B7 = cung 2 dịch s1 bước (≡ "Cầm theo Nhuế"); không cố định Khôn 2 (quy ước "gửi Khôn" chỉ đúng khi s1 = 0). Một biến thể văn bản ghi âm độn gửi Cấn 8 — trang chuẩn B7 không dùng; ghi nhận, không theo.
- Khi tuần thủ rơi trung cung: Trực Phù = Thiên Cầm, Trực Sử = Tử Môn (mục 7). Đây là ca biên **chưa có vector kiểm chứng** (cần giờ can Giáp — mục 20).

### 11.4. Các điểm tranh cãi nhỏ khác [TRANH CÃI]

- **Đếm bước Trực Sử:** *Thống Tông* (bản văn) và các bàn hoàn mẫu trong *Cổ Kim Đồ Thư Tập Thành* đếm khác nhau (mykfortune theo bàn hoàn mẫu). App theo B7 + engine đối chiếu (Z đi g' bước nghịch/thuận qua **cung số** — đã khớp B7 và khớp `zhiShiGong` của engine mẫu tháng 6).
- **Giờ chân thái dương (true solar time):** có hiệu chỉnh theo kinh độ hay dùng giờ dân sự? Các calculator chia hai phe; qimen-rs và mykfortune **không** hiệu chỉnh; astralogy.org có tùy chọn. App hiện dùng giờ dân sự GMT+7 cho mọi module — **giữ nguyên cho đợt 1**, ghi rõ trên bàn (không hiệu chỉnh kinh độ). Cần chủ nhân chốt nếu muốn thêm tùy chọn (mục 21).
- **Bình khí vs định khí** tính giờ tiết (mục 3.2); **23:00 vs 00:00** đổi ngày (mục 3.1).
- **Nhập mộ của Ất:** văn bản cổ không thống nhất mộ của Ất là Mùi hay Tuất (mykfortune không luận Ất nhập mộ; qimen-rs có 2 rule tùy chọn: `growth_stage_fire_earth` lấy Tuất, `traditional_three_wonders` lấy Mùi). Ghi nhận làm tùy chọn mở rộng.

---

## 12. Công thức an bàn Thời gia (時家) — pháp chính

Ký hiệu theo spec 7.2 của dự án (đã dùng để đối chiếu B7): P = cung bản vị của Trực Phù (= cung địa bàn chứa can ẩn tuần thủ); F = cung địa bàn chứa can giờ; Z = cung Trực Sử; g' = vị trí giờ trong tuần (0-index, 0–9); s1 = (idx F − idx P) mod 8; s2 = (idx Z − idx P) mod 8; idx = chỉ số trong vòng Lộ thư `[1,8,3,4,9,2,7,6]`.

**Bước 1 — Định cục:** tiết khí tại thời điểm + phù đầu → nguyên → tra bảng mục 10.3 → (âm/dương độn, cục số 1–9). [ĐÃ XÁC MINH]

**Bước 2 — Địa bàn:** xếp Mậu Kỷ Canh Tân Nhâm Quý Đinh Bính Ất từ cung = cục số, dương đi thuận (tăng số cung 1→2→…→9→1), âm đi nghịch. [ĐÃ XÁC MINH]

**Bước 3 — Tuần + Trực Phù/Trực Sử gốc:** tìm tuần của giờ → tuần thủ → can ẩn (Giáp Tý→Mậu … Giáp Dần→Quý) → P = cung địa bàn chứa can ẩn đó; Trực Phù = sao bản vị cung P; Trực Sử = cửa bản vị cung P. [ĐÃ XÁC MINH]

**Bước 4 — F và Z:** F = cung địa bàn chứa **can giờ**; g' = vị trí giờ trong tuần (0-index); Z = đi từ P theo chiều độn **g' bước qua cung số** (dương: P+1, P+2…; âm: P−1, P−2…, vòng qua 9→1/1→9; lưu ý: đếm qua **số cung**, không phải vòng Lộ thư). Vd B7: P = 1, g' = 8, âm → Z = 2. [ĐÃ XÁC MINH]

**Bước 5 — Thiên bàn (sao + can thiên):** xoay cứng toàn bộ sao theo vòng Lộ thư đúng s1 bước theo chiều độn (dương +s1, âm −s1 theo vòng); can thiên đi theo sao (sao mang can địa của cung gốc). Trung cung: sao Cầm = cung 2 dịch s1 bước (mục 1.1). [ĐÃ XÁC MINH — kiểm bằng B7 + ví dụ tháng 6]

**Bước 6 — Nhân bàn (cửa):** xoay cứng toàn bộ cửa theo vòng Lộ thư đúng s2 bước theo chiều độn; Trực Sử rơi vào Z. [ĐÃ XÁC MINH]

**Bước 7 — Thần bàn:** từ cung Trực Phù (F), đặt dãy thần mục 8.2 theo vòng Lộ thư, dương thuận âm nghịch. [ĐÃ XÁC MINH]

**Bước 8 — Phụ trợ:** Không vong của tuần giờ (2 chi thiếu trong tuần → cung chứa chi đó là cung Không vong); Mã tinh theo chi ngày (Thân Tý Thìn→Dần, Dần Ngọ Tuất→Thân, Tỵ Dậu Sửu→Hợi, Hợi Mão Mùi→Tỵ) → cung chứa chi Mã (Tý 1, Sửu Dần 8, Mão 3, Thìn Tỵ 4, Ngọ 9, Mùi Thân 2, Dậu 7, Tuất Hợi 6); ám can (tùy chọn, xem mục 14). [TỔNG HỢP]

**Bất biến kiểm thử (invariant) cho engine:** 9 can địa bàn là một hoán vị của Mậu Kỷ Canh Tân Nhâm Quý Đinh Bính Ất; 9 can thiên bàn cũng là hoán vị đó; 8 sao ngoài + Cầm mỗi sao đúng một cung; 8 cửa mỗi cửa đúng một cung; 8 thần mỗi thần đúng một cung; can thiên tại cung F = can ẩn tuần thủ; cửa tại cung Z = Trực Sử; Trực Phù tại F. [TỔNG HỢP — dùng làm test tự kiểm, theo mô hình verify/ của qimen-dunjia-engine]

**Quy tắc cung 5 — điểm dễ sai nhất (theo spec 7.2 bước 10, đã kiểm 6 bàn mới trừ 1 nhánh):**

| Trường hợp | Cách xử lý | Trạng thái kiểm chứng |
|---|---|---|
| P = 5 (trục rơi cung 5) | Thiên bàn tính như "ký cung 2" (Pky = 2); nhãn "Trực phù: Thiên Cầm…" / "Trực sử: Trung Môn…" | Đã kiểm (V1, V5) |
| F = 5 (can giờ rơi cung 5) | Thần Trực Phù đặt ở **cung 2** (Fky = 2), nhưng **nhãn trực phù vẫn ghi cung NGUYÊN (5)** — vd V3: "Thiên Tâm Lạc Cung 5" trong khi thần ở cung 2 | Đã kiểm ở **âm cục (V3 — âm 8, P = 6, F = 5, khớp 100%)**; **chưa có vector độc lập thứ hai**; dương cục chưa có vector |
| Z = 5 (trực sử rơi cung 5) | Cửa trực sử **gửi cung 2** (Zky = 2); nhãn trực sử ghi cung **ĐÃ GỬI** (2) | **Chỉ chứng minh ở ÂM CỤC (V2, V5). Dương cục CHƯA có vector** |
| Can rơi cung 5 (can giữa) | Gửi cung 2, cả dương lẫn âm cục | Đã kiểm cả hai chiều (B6 dương, V5 âm) |

**Đính chính 06/12 (quan trọng):** bàn V4 (18/01/2027 02:00, dương cục 2) có Z = **3**, không phải 5 — ảnh thật ghi "TRỰC SỬ: Trung Môn Lạc Cung 3". V4 **không** kiểm chứng nhánh "Z = 5 → gửi 2" ở dương cục. Builder không được dùng V4 làm vector cho nhánh này; cần lấy thêm 1 bàn dương cục có Z = 5 (mục 20).

**Đính chính 11/12/2026 (đồng bộ sau thảo luận chéo):** V3 là **âm cục** (âm 8, P = 6, F = 5), không phải dương cục như bảng quy tắc cung 5 ghi trước đây — ca âm cục F = 5 đã có 1 vector V3 khớp 100%, chỉ còn thiếu vector độc lập thứ hai. Tiểu Hàn giao **21:09:57** ngày 05/01/2027 (bản cũ ghi 21:59:56 sai ~50 phút — đã kiểm độc lập bằng kinh độ mặt trời, xem thiết kế §8).

**Quy tắc nhãn (viết test riêng):** "Trực phù: \<tinh\> Lạc Cung \<F NGUYÊN\>" — dùng cung nguyên; "Trực sử: \<môn\> Lạc Cung \<Z ĐÃ GỬI\>" — dùng cung đã gửi. Ngược nhau, rất dễ viết nhầm.

**Điểm lệch đã biết với trang mẫu (ghi chú, không chặn):** B1: trang ghi nhãn trực phù "Thiên Ấn", mô hình cho "Thiên Anh" — app hiển thị theo mô hình, ghi chú lại; hỏi chủ nhân nếu thấy sai. Trang in lỗi chính tả ("Kinhh", "Kỳ" cho Kỷ, "Nhưế"): app ghi đúng ("Kinh", "Kỷ", "Nhuế"). B3: bát tự + nhãn trực phù bị quảng cáo che — fixture ghi `null` cho các trường không đọc được, test bỏ qua trường `null`.

---

## 13. Nhật gia / Nguyệt gia / Niên gia (日家 / 月家 / 年家)

Bốn pháp trong *Độn Giáp Diễn Nghĩa* quyển 1 — **không phải** một bàn Thời gia kéo dài thời gian, mà bốn hệ tính khác nhau. Chỉ tóm tắt để biết, **đợt 1 chỉ làm Thời gia**: [TỔNG HỢP]

| Pháp | Đơn vị | Quy tắc riêng (theo Diễn Nghĩa) | Dùng khi |
|---|---|---|---|
| Thời gia 時家 | 1 giờ | Mục 12; một cục 5 ngày = 60 giờ | Hỏi việc cụ thể, chọn giờ |
| Nhật gia 日家 | 1 ngày | Từ Khảm 1 khởi Giáp Tý, **3 ngày đổi một cung**, thuận bay 8 cung ngoài (không vào trung 5); 60 ngày = 20 nhóm, hết vòng lại từ đầu | Xem ngày, phương hướng trong ngày |
| Nguyệt gia 月家 | 1 tiết lệnh | Năm chia 3 nguyên, mỗi nguyên 5 năm; Giáp/Kỷ năm gặp tháng Mạnh (Dần Thân Tỵ Hợi) thượng nguyên khởi 1, tháng Trọng (Tý Ngọ Mão Dậu) trung nguyên khởi 7, tháng Quý (Thìn Tuất Sửu Mùi) hạ nguyên khởi 4; Lục Nghi nghịch bố, Tam Kỳ thuận bố; lấy tháng theo Ngũ Hổ Độn | Kế hoạch tháng |
| Niên gia 年家 | 1 năm | Thượng nguyên khởi 1, trung nguyên khởi 4, hạ nguyên khởi 7 (mỗi nguyên 60 năm, 180 năm một vòng); Lục Nghi nghịch phi, Tam Kỳ thuận bố; Trực Phù theo Giáp đầu tuần của năm, Trực Sử theo chi năm nghịch phi | Vận hạn dài, chu kỳ lớn |

Câu cổ: "Niên cát bất như nguyệt cát, nguyệt cát bất như nhật cát, nhật cát bất như thời cát" — cát theo giờ là trực tiếp nhất. [TỔNG HỢP]

---

## 14. Các yếu tố phụ khi đọc bàn

- **Không vong (旬空):** 2 chi thiếu trong tuần của giờ (vd B7 giờ Nhâm Thân tuần Giáp Tý → Tuất Hợi vong → cung Càn 6 (Tuất Hợi) là cung Không vong). Cung vong thì sao/cửa/can ở đó "rỗng" — luận truyền thống coi là lực yếu/khó thành. Tứ trụ năm/tháng/ngày/giờ mỗi trụ có không vong riêng (B7 liệt kê cả 4). [ĐÃ XÁC MINH về cách tính; ý nghĩa luận là TỔNG HỢP]
- **Mã tinh (驛馬):** theo chi ngày (mục 12 bước 8) — chủ động, di chuyển, biến đổi nhanh. [TỔNG HỢP]
- **Ám can (暗干):** can ẩn thêm mỗi cung (quy tắc: từ cung Trực Sử khởi can giờ…) — **nhiều quy tắc khác nhau giữa các phái**, qimen-rs để làm extension tùy chọn. Đợt 1 **không** làm ám can. [TRANH CÃI]
- **Vượng suy (旺衰):** sao/cửa/can vượng hay suy theo tiết lệnh (tháng) và cung — quy tắc "Yên Ba pháp" cho sao, ngũ hành thường cho cửa/can; qimen-rs làm extension. Đợt 1 chỉ hiển thị ngũ hành, chưa chấm vượng suy. [TỔNG HỢP]
- **Lục Nghi kích hình (六儀擊刑), nhập mộ (入墓), môn bách (門迫):** kích hình = can Lục Nghi gặp chi hình của nó; nhập mộ = can rơi vào cung mộ theo 12 trường sinh; môn bách = ngũ hành cửa khắc ngũ hành cung rơi vào. Các engine đều làm phần này ở tầng mở rộng. [TỔNG HỢP]
- **Thập can khắc ứng (十干克應):** tổ hợp can thiên + can địa từng cung, mỗi tổ hợp có tên cách + ý (vd B7: Mậu+Nhâm = Thanh Long Phá Ngọc, Tân+Ất = Bạch Hổ Xướng Cuồng…). Bảng đầy đủ ~90 mục (10×9 cặp có thứ tự, trừ 10 cặp trùng can?), hiện mới có 10 mục từ B7 — **dữ liệu đợt 2** (mục 20). Lưu ý: tên cách của cùng một cặp can có thể khác nhau giữa các sách (vd Bạch Hổ Xướng Cuồng ở nguồn khác là Canh+Giáp) — phải ghi rõ nguồn bảng dùng. [TRANH CÃI về tên gọi; B7 là chuẩn đợt 2]

---

## 15. Cách đọc bàn (tóm tắt — lớp luận, không phải công thức an bàn)

Đọc bàn là quy ước môn phái; dưới đây chỉ là khung phổ biến để thiết kế dữ liệu, **không** khẳng định đúng/sai tuyệt đối: [TỔNG HỢP]

1. **Chọn dụng thần theo việc hỏi:** can ngày (日干) = người hỏi; can giờ (時干) = việc hỏi; can năm = bề trên/việc lâu dài; can tháng = đồng bối/cơ quan; cung có can đó trên thiên bàn là cung dụng thần. Đối cung (xung đối) là phía đối tác/đối phương.
2. **Xét cung dụng thần:** sao + cửa + thần + can thiên/địa + ngũ hành cung; sinh khắc với cung người hỏi; vượng suy theo tháng; có Không vong/Mã tinh/kích hình/nhập mộ/môn bách hay không.
3. **Xét Trực Phù / Trực Sử:** cung Trực Phù là "tướng", cung Trực Sử là "lệnh đi"; Trực Sử lạc Không vong là điểm cần lưu ý (vd B7: Trực Sử Hưu Môn ở Khôn 2 — không vong của bàn này là Tuất Hợi, không phải Khôn 2, nên không phạm).
4. **Xét cách cục:** Phục Ngâm (thiên can = địa can cùng cung — trì trệ), Phản Ngâm (sao/môn đến cung đối diện cung gốc — biến động; đổi theo định nghĩa chuẩn 12/12/2026, xem `phan-ngam-tra-cuu.md`), Tam Kỳ Đắc Sử, Thanh Long Phản Thủ (Mậu + Giáp ẩn), Phi Điểu Điệt Huyệt, Ngọc Nữ Thủ Môn, Tam Kỳ Nhập Mộ… + thập can khắc ứng từng cung (mục 14).
5. **Chọn giờ/phương (xu cát tị hung):** tìm giờ có Tam Cát Môn (Hưu/Sinh/Khai) + Tam Kỳ cùng cung, tránh Tử/Kinh/Thương + hung thần; đây là ứng dụng "chọn giờ tốt" phổ biến nhất của Kỳ Môn (khác với Tử Vi xem mệnh).
6. **Ứng kỳ (thời gian ứng nghiệm):** theo Mã tinh/Không vong/số cung — nhiều cách tính, không thống nhất; đợt 1 không làm.

---

## 16. Bảng thuật ngữ tiếng Việt chuẩn (đề xuất cho app)

Dựa trên cách gọi đã thống nhất trong tài liệu Việt (Vũ Giới, Nhật Nguyệt, trang chuẩn B7) + thuật ngữ app hiện có (Tử Vi dùng "Trực Phù" cho sao Tử Vi? — **cảnh báo trùng tên**: Tử Vi cũng có sao "Trực Phù" khác hẳn; trong module Kỳ Môn luôn ghi đủ "Trực Phù (Kỳ Môn)" khi cần phân biệt): [TỔNG HỢP — đề xuất, cần chủ nhân duyệt tên hiển thị]

| Hán | Pinyin | Tiếng Việt (app) | Ghi chú |
|---|---|---|---|
| 奇門遁甲 | Qímén Dùnjiǎ | Kỳ Môn Độn Giáp | Tên môn |
| 九宮 | Jiǔ Gōng | Cửu Cung | Khung 3×3 |
| 三奇 | Sān Qí | Tam Kỳ | Ất Bính Đinh |
| 六儀 | Liù Yí | Lục Nghi | Mậu Kỷ Canh Tân Nhâm Quý |
| 九星 | Jiǔ Xīng | Cửu Tinh | 9 sao (mục 6) |
| 八門 | Bā Mén | Bát Môn | 8 cửa (mục 7) |
| 八神 | Bā Shén | Bát Thần | 8 thần (mục 8) |
| 地盤 | Dì Pán | Địa Bàn | Lớp can tĩnh |
| 天盤 | Tiān Pán | Thiên Bàn | Lớp can + sao động |
| 人盤 | Rén Pán | Nhân Bàn | Lớp cửa (= Bát Môn) |
| 神盤 | Shén Pán | Thần Bàn | Lớp thần (= Bát Thần) |
| 陽遁 / 陰遁 | Yáng Dùn / Yīn Dùn | Dương Độn / Âm Độn | Chiều bàn |
| 局 | Jú | Cục (số) | 1–9 |
| 上元 / 中元 / 下元 | Shàng/Zhōng/Xià Yuán | Thượng / Trung / Hạ Nguyên | |
| 符頭 | Fú Tóu | Phù Đầu | Ngày Giáp/Kỷ đầu 5 ngày |
| 旬首 | Xún Shǒu | Tuần Thủ | Ngày Giáp đầu tuần |
| 值符 / 值使 | Zhí Fú / Zhí Shǐ | Trực Phù / Trực Sử | Sao/cửa trực |
| 旬空 | Xún Kōng | Không Vong (tuần không) | 2 chi thiếu trong tuần |
| 驛馬 | Yì Mǎ | Mã Tinh / Dịch Mã | Theo chi ngày |
| 伏吟 / 反吟 | Fú Yín / Fǎn Yín | Phục Ngâm / Phản Ngâm | Cách cục |
| 格局 | Gé Jú | Cách Cục | Mẫu hình bàn |
| 十干克應 | Shí Gān Kè Yīng | Thập Can Khắc Ứng | Tổ hợp can thiên/địa |
| 拆補法 | Chāi Bǔ Fǎ | Chiết Bổ pháp | Định cục (mặc định) |
| 置閏法 | Zhì Rùn Fǎ | Trí Nhuận pháp | Định cục (tùy chọn) |
| 茅山法 | Máo Shān Fǎ | Mao Sơn pháp | Định cục (tùy chọn) |
| 轉盤 / 飛盤 | Zhuǎn Pán / Fēi Pán | Chuyển Bàn / Phi Bàn | Xoay nguyên khối / bay từng cung |
| 超神 / 接氣 | Chāo Shén / Jiē Qì | Siêu Thần / Tiếp Khí | Lệch phù đầu–tiết khí |
| 時家 / 日家 / 月家 / 年家 | Shí/Rì/Yuè/Nián Jiā | Thời / Nhật / Nguyệt / Niên Gia | 4 pháp an bàn |

---

## 17. Rà soát repo / dataset mã nguồn mở

### 17.1. Bảng tổng hợp — giấy phép — bảo trì — rủi ro — khuyến nghị

(Số sao/fork/commit tại thời điểm tra 11/12/2026; chỉ đọc, không cài/clone/chạy code lạ; chưa kiểm OSV/Advisory, chưa đọc toàn bộ mã nguồn — đây là sàng lọc ban đầu, không phải chứng nhận an toàn.)

| Repo | Giấy phép | Bảo trì / quy mô (11/12/2026) | Rủi ro chính | Khuyến nghị |
|---|---|---|---|---|
| **SpenserCai/qimen-rs** (Rust; binding Python/Node/WASM; CLI+MCP+web) | **MIT** | 11 sao, 2 fork, 26 commit, 3 release; tạo 2026-09-18; v0.2.1; CI + docs.rs; lịch dùng `tyme4rs` | Rất mới (~3 tháng), cộng đồng nhỏ; không có bản Dart; mặc định Chiết Bổ + Chuyển Bàn + gửi Khôn + "Cầm theo Nhuế" (khớp B7 ở điểm Cầm); chưa có Trí Nhuận/Mao Sơn/Phi Bàn | **Tham khảo mạnh / fixture** — nguồn đối chiếu thuật toán tốt nhất hiện nay: quy ước ghi rõ từng mục, có extension cho các điểm tranh cãi, JSON Schema + ví dụ đầy đủ. Không nhúng Rust/WASM vào Flutter mobile đợt 1; dùng để sinh **vector kiểm thử ngoại tuyến** (chạy CLI, đối chiếu bàn) |
| **wyl743405571-cpu/qimen-dunjia-engine** (Node.js) | **MIT** | 0 sao, 0 fork, 32 commit; tạo 2026-10-04; 0 release; có `verify/` (quét 44.064 bàn, 0 crash; 2 thư viện án lệ 142 + 79 ca) | Mới, 1 tác giả, 0 sao — độ chín chưa chứng minh; phụ thuộc `lunar-javascript` (MIT) cho tứ trụ; số liệu tự báo (41,6% khác biệt Chiết Bổ/Trí Nhuận; tái hiện cục sách 64,9% Chiết Bổ / 42,6% Trí Nhuận) — tự tác giả cảnh báo chỉ dùng tham khảo hồi quy, không phải tuyên bố chính xác | **Tham khảo / fixture có điều kiện** — ví dụ README `paipan(2026,6,7,11,0,'zhirun')` đã dùng làm mốc đối chiếu ví dụ tháng 6 (mục 19); bộ `verify/book_*_case_library.json` là nguồn ca kiểm chứng tiềm năng (cần rà lại từng ca trước khi dùng). Không nhúng code JS vào app |
| **arc119226/qimen_dunjia** (Node.js ES6 + `lunar-javascript`) | Chưa xác minh LICENSE trong lượt này (chỉ đọc CLAUDE.md) | Có test, build standalone (~396 KB, nhúng lunar-javascript, tự ghi chú phải giữ notice MIT); kiến trúc 5 lớp rõ ràng | Chưa rà LICENSE → **coi như không dùng**; JS, không phải Dart | **Tham khảo** kiến trúc (tách `patterns.js` khỏi tính toán — detector thuần túy theo output bàn; nên mượn cho thiết kế engine app) |
| **Maximilian-Winter/Qimen-Dunjia** (Python, stdlib only, trong repo `dao_translate/prognostication`) | **Không thấy LICENSE** trong lượt tra | README đầy đủ (40+ cách cục kèm luận giải, HTML export, hướng dẫn chọn giờ); có tùy chọn gửi cung Khôn 2 / Cấn 8; dùng lịch âm tự viết | Không LICENSE = giữ mọi quyền → **không dùng** code/dữ liệu; luận giải kèm theo (40+ cách cục) là nội dung phái sinh hiện đại, không rõ nguồn cổ; thuật toán lịch âm tự viết chưa đối chiếu | **Tham khảo** cấu trúc dữ liệu cách cục (tên + cặp can) để đối chiếu khi soạn bảng cách cục tiếng Việt tự viết; không sao chép luận giải |
| **h4x0r/stem-branch** (docs `qimen-dunjia-research.md`) | Chưa rà LICENSE repo (tài liệu nghiên cứu, không phải engine) | Tài liệu học thuật đầy đủ về tranh cãi Chiết Bổ/Trí Nhuận, bảng cục số, yêu cầu độ chính xác tính toán (VSOP87, ΔT, bình/định khí) | Là tài liệu thứ cấp, không phải code; một số khẳng định chưa dẫn nguồn gốc | **Tham khảo** — nguồn chính cho mục 10–11 của báo cáo này; không phải dữ liệu đưa vào app |
| **mykfortune.com** (trang giải thích calculator + calculator) | Nội dung web, **không phải mã nguồn mở** | Giải thích quy ước rất rõ từng bước, ghi rõ điểm khác với *Thống Tông* (đếm bước Trực Sử, gửi cung âm độn, tên thần Câu Trần/Chu Tước) | Không phải nguồn mở — chỉ đọc, không lấy code/dữ liệu; quy ước thần âm độn **khác B7** (mục 8.3) | **Tham khảo** — đối chiếu quy ước; mọi điểm khác B7 thì B7 thắng |
| **qimen.astralogy.org** (calculator online) | Nội dung web, không phải mã nguồn mở | Ghi rõ 3 cài đặt gây khác biệt: Chiết Bổ, Chuyển Bàn, giờ chân thái dương, đổi ngày 23:00 | Không phải nguồn mở; cần mạng | **Tham khảo / kiểm chéo** bàn mẫu bằng tay (nhập cùng ngày giờ, so sánh) |
| **lunar-javascript** (npm, dùng bởi 2 engine trên) | **MIT** (ghi trong CLAUDE.md của arc119226: phải giữ notice khi nhúng) | Thư viện lịch âm + tứ trụ + tiết khí phổ biến cho JS | Không phải Dart; lịch theo lối Trung (không phải âm lịch VN) | **Không dùng** trong app (đã có vnlunar + ephemeris_lite); chỉ để hiểu engine đối chiếu tính tứ trụ ra sao |
| **Nhat Nguyệt — nhatnguyet.org (bài Kỳ Môn tiếng Việt)** | Nội dung web, giấy phép chưa xác minh (dữ liệu repo Nhat Nguyệt: mã MIT, dữ liệu CC BY 4.0, luận giải CC BY-NC 4.0 — **chưa xác minh bài Kỳ Môn thuộc nhóm nào**) | Cùng hệ dự án đã dùng cho Tử Vi/Kinh Dịch; bài viết tiếng Việt rõ ràng, đúng khung (4 lớp bàn, 18 cục, Chuyển/Phi bàn) | Chưa rõ giấy phép bài viết → **chỉ tham khảo, không sao chép** | **Tham khảo** — nguồn tiếng Việt tốt nhất để đối chiếu thuật ngữ; hỏi/xác minh giấy phép trước khi trích dài |
| **ctext.org / Wikisource (văn bản cổ: *Độn Giáp Diễn Nghĩa*, *Thống Tông*, *Yên Ba Điếu Tẩu Ca*)** | Văn bản cổ **phạm vi công cộng** (tác giả mất > 100 năm); bản chấm câu/biên tập hiện đại của ctext có thể có quyền riêng | Kho văn bản Hán cổ lớn nhất, có bản Tứ Khố | Chữ Hán cổ, cần dịch; bản dịch hiện đại không tự do | **Tham khảo / đối chiếu** nguyên văn Hán khi cần xác minh một quy tắc (vd ca quyết cục số); bản dịch tiếng Việt phải tự viết |
| **Không tìm thấy package Dart/Flutter Kỳ Môn nào trên pub.dev** (tìm "qimen dunjia dart flutter pub.dev" chỉ ra package không liên quan) | — | — | — | **Tự viết engine Dart thuần** trong `lib/` (theo mô hình Mai Hoa tự viết của app), dùng repo ngoài làm fixture đối chiếu |

### 17.2. Kết luận repo

- **Không repo nào đáng thay lõi / nhúng trực tiếp vào Flutter.** Hướng đúng như Mai Hoa: **tự viết engine Dart thuần**, lấy dữ liệu tĩnh (bảng cục số, bảng sao/cửa/thần, bảng khắc ứng tự soạn) + **fixture đối chiếu** từ qimen-rs (CLI) và qimen-dunjia-engine (Node) + **chuẩn vàng B7** (tuvivietnam).
- Nguồn đối chiếu chính theo thứ tự ưu tiên: **(1) tuvivietnam.vn/B7** (chuẩn đã duyệt); **(2) qimen-rs** (quy ước rõ ràng nhất, MIT); **(3) qimen-dunjia-engine** (bộ verify + án lệ); **(4) Nhat Nguyệt + Vũ Giới** (tiếng Việt, tham khảo thuật ngữ).
- **Rủi ro giấy phép lớn nhất không nằm ở engine** (toàn MIT/tham khảo) mà ở **nội dung luận giải**: bảng thập can khắc ứng ~90 mục + luận cách cục nếu chép từ sách hiện đại/website (kể cả trang chuẩn — trang chỉ cho xem, không cấp quyền sao chép nội dung luận giải) thì phải tự viết lại bằng lời của dự án, chỉ giữ tên cách + cặp can (sự kiện khách quan, không thuộc bản quyền). **Không scrape/copy text luận giải từ tuvivietnam.vn hay bất kỳ trang nào.**

**Thương mại / phi thương mại:** diễn giải Kỳ Môn tự biên + bảng MIT thì không vướng giấy phép NC như Tử Vi (nhatnguyet CC BY-NC 4.0). Nhưng app hiện đã chứa dữ liệu CC BY-NC ở Tử Vi nên toàn app vẫn phi thương mại cho tới khi chủ nhân quyết khác — Kỳ Môn không làm thay đổi kết luận đó, cũng không gỡ được nó. Ghi credit đầy đủ cho `arc119226/qimen_dunjia` (MIT) nếu dùng bảng của họ, và cho tuvivietnam.vn về vector đối chiếu.

---

## 18. Đối chiếu app Tinh Quẻ hiện có

### 18.1. Dữ liệu dùng chung được [ĐÃ XÁC MINH trên code, 11/12/2026]

| Hạng mục | Hiện có trong app | Dùng cho Kỳ Môn thế nào |
|---|---|---|
| Âm lịch VN | `vnlunar` 1.2.0 (BSD-3-Clause), thuật toán Hồ Ngọc Đức, múi +7; `lunar_service.dart` (setting Tết/Lập Xuân, Tý khuya) | Dùng chung: đổi dương→âm để hiển thị ngày âm (B7 hiển thị ngày âm 3/11); **nhưng** tứ trụ + tiết khí của Kỳ Môn không đi qua âm lịch |
| Tứ trụ / can chi | `ephemeris_lite` 1.1.0 (MPL-2.0, đã có qua `ziwei_core`) có `src/ganzhi.dart` (tính can chi, nạp âm) + `src/chinese_calendar.dart` (tính **thời điểm tiết khí** `findSolarTerm`, `CalendarSolarTerm`) | **Dùng chung, giá trị lớn nhất:** tiết khí chính xác + can chi ngày (công thức JDN) đã có sẵn trong dependency hiện tại, không cần thêm package; cần kiểm chứng `findSolarTerm` cho đủ 24 tiết + múi +7 trước khi dùng |
| Mốc Lập Xuân | `assets/data/kinh_dich/lap_xuan_map.json` 1900–2100 (từ `data_sources/nhatnguyet_moc_tiet_khi.csv`, CC BY 4.0 theo khai báo) | Mẫu cho cách sinh asset mốc tiết khí; cần mở rộng thành **đủ 24 tiết × 201 năm** (hoặc tính trực tiếp bằng ephemeris_lite, khỏi asset) |
| Ngũ hành sinh khắc | Logic Mai Hoa (Thể–Dụng) + Tử Vi (`ngu_hanh_sao.dart`) | Dùng chung bảng sinh khắc; Kỳ Môn chỉ cần thêm ngũ hành sao/cửa/cung (mục 4, 6, 7) |
| Bát quái Hậu Thiên | `MaiHoa.quaiBits` + bảng Tiên Thiên/Hậu Thiên (kinh-dich-mai-hoa.md mục 2) | Dùng chung: phương vị + số Lạc Thư của 8 cung ngoài (cung 1–9, trừ trung cung) |
| Khung UI | Màn kết quả quẻ (quẻ gốc + quẻ biến), màn Credits (hiện 8 mục), setting trang | Tái dùng mẫu màn kết quả + setting (phương pháp định cục, giờ Tý, giờ chân thái dương) + bổ sung Credits cho nguồn Kỳ Môn (thành mục thứ 9) |
| Lịch sử tra cứu | `lib/core/history/` | Tái dùng cho lịch sử bàn Kỳ Môn đã lập |

### 18.2. Dữ liệu cần mới (chưa có trong app)

| Hạng mục | Nội dung | Nguồn soạn |
|---|---|---|
| Bảng cục số 24 tiết × 3 nguyên | Mục 10.3 (72 ô) | Tự viết từ ca quyết (sự kiện khách quan); test bằng B7 + ví dụ tháng 6 |
| Bảng sao/cửa/thần + cung gốc + ngũ hành | Mục 6, 7, 8 (9 + 8 + 8 mục) | Tự viết; tên tiếng Việt theo mục 16 |
| Bảng tuần thủ / can ẩn / không vong | 6 tuần Giáp, can ẩn, 2 chi vong mỗi tuần | Tự viết từ vòng 60 |
| Bảng Mã tinh | 4 nhóm chi ngày → chi Mã → cung | Tự viết |
| Bảng thập can khắc ứng | ~90 cặp (thiên can + địa can) + tên cách | **Đợt 2:** tự soạn từ nhiều nguồn cổ + đối chiếu B7 (mới có 10 mục); không chép nguyên văn luận giải hiện đại |
| Bảng cách cục (Phục/Phản Ngâm, Tam Kỳ Đắc Sử…) | ~15–41 mẫu (tên + điều kiện hình thành, không kèm luận dài) | **Đợt 2:** tự soạn điều kiện hình thành (logic), luận giải viết mới |
| Dữ liệu tiết khí đủ 24 tiết | Giờ giao tiết từng tiết 1900–2100 (hoặc tính runtime) | `ephemeris_lite.findSolarTerm` (kiểm chứng trước) hoặc mở rộng CSV Nhat Nguyệt |
| Diễn giải sao/cửa/thần/cung | Nghĩa ngắn từng sao/cửa/thần (tiếng Việt, tự viết) | **Đợt 2:** tự viết, đối chiếu Nhat Nguyệt/Vũ Giới (không chép) |

---

## 19. Ví dụ bàn mẫu 1 — 07/06/2026 11:00 GMT+7, Dương Độn 6 cục

**Mục đích:** ví dụ tính tay độc lập, đối chiếu được với engine ngoài. Giờ chọn xa ranh giới tiết khí (Mang Chủng 05/06 22:48 GMT+7) và xa mốc đổi ngày, nên mọi phương pháp định cục (Chiết Bổ/Trí Nhuận/Mao Sơn) và mọi múi giờ đọc (+7/+8) đều cho cùng kết quả — ví dụ "an toàn", không rơi vào vùng tranh cãi.

**Đầu vào [ĐÃ XÁC MINH]:** 07/06/2026 11:00 GMT+7 (giờ Ngọ), dương lịch; âm lịch 22/4 (theo cybertaoist; vnlunar cần kiểm lại khi làm engine — Kỳ Môn không dùng ngày âm để tính). Tứ trụ: năm **Bính Ngọ**, tháng **Giáp Ngọ** (tháng Ngọ, năm Bính → can Giáp), ngày **Nhâm Tý** (JDN + 3 nguồn độc lập), giờ **Bính Ngọ** (ngày Nhâm → giờ Ngọ can Bính). Tiết **Mang Chủng** (05/06 22:48 GMT+7 → 21/06 Hạ Chí). Phù đầu: ngày Nhâm Tý thuộc tuần Giáp Thìn, khối 5 ngày Kỷ Dậu (46–50) → phù đầu **Kỷ Dậu**, chi Dậu → **Thượng nguyên** → Mang Chủng Thượng nguyên → **Dương Độn 6 cục** (bảng mục 10.3). Tuần giờ: Bính Ngọ thuộc tuần Giáp Thìn → Giáp ẩn **Nhâm** → P = 1 (Thiên Bồng bản vị cung 1). Can giờ Bính ở địa bàn cung 4 → F = 4. g' = vị trí Bính Ngọ trong tuần = 2 (0-index) → Z = P = 1 đi 2 bước thuận qua cung số → **cung 3**. s1 = (idx 4 − idx 1) mod 8 = 3; s2 = (idx 3 − idx 1) mod 8 = 2.

**Đối chiếu engine [ĐÃ XÁC MINH — 6/6 trường khớp README của qimen-dunjia-engine]:** `paipan(2026,6,7,11,0,'zhirun')` → `juNum 6`, `isYang true`, `zhiFuXing 天蓬`, `zhiFuGong 4`, `zhiShiMen 休门`, `zhiShiGong 3`, `kong ['寅','卯']`. Tính tay của tôi ra đúng cả 6 trường (Trực Phù Bồng cung 4, Trực Sử Hưu cung 3, không vong giờ Dần Mão). Lưu ý: README engine không in giá trị đầy đủ các lớp, nên phần bàn đầy đủ dưới đây là **[TỔNG HỢP — tính tay theo công thức mục 12, đã khớp 6/6 trường đối chiếu được]**; cách kiểm đầy đủ: chạy `node examples/basic.js` của engine đó (hoặc `qimen paipan --year 2026 --month 6 --day 7 --hour 11 --json` của qimen-rs với `utc_offset_minutes: 420`) rồi so từng ô.

**Bàn đầy đủ (Nam lên trên):**

| Cung | Thần | Cửa thiên + can thiên | Sao thiên + can địa | Sao địa bàn + cửa địa bàn |
|---|---|---|---|---|
| Tốn 4 (ĐN, Mộc) | Trực Phù | Sinh + Nhâm | Bồng + Bính | Thiên Phụ — Đỗ |
| Ly 9 (Nam, Hỏa) | Đằng Xà | Thương + Canh | Nhâm + Tân | Thiên Anh — Cảnh |
| Khôn 2 (TN, Thổ) | Thái Âm | Đỗ + Đinh | Xung + Quý | Thiên Nhuế — Tử |
| Chấn 3 (Đông, Mộc) | Cửu Thiên | Hưu + Mậu | Tâm + Đinh | Thiên Xung — Thương |
| Trung 5 | — | — | — | **Ất** (can giữa; Thiên Cầm theo Nhuế → cung 1) |
| Đoài 7 (Tây, Kim) | Lục Hợp | Cảnh + Bính | Phụ + Kỷ | Thiên Trụ — Kinh |
| Cấn 8 (ĐB, Thổ) | Cửu Địa | Khai + Kỷ | Trụ + Canh | Thiên Nhậm — Sinh |
| Khảm 1 (Bắc, Thủy) | Huyền Vũ | Kinh + Quý | Nhuế + Nhâm (+ Cầm) | Thiên Bồng — Hưu |
| Càn 6 (TB, Kim) | Bạch Hổ | Tử + Tân | Anh + Mậu | Thiên Tâm — Khai |

- Không vong: giờ + ngày đều tuần Giáp Thìn → **Dần Mão** (cung Cấn 8 + Chấn 3). Mã tinh: ngày chi Tý → Mã **Dần** → cung Cấn 8 (cung Không vong + Mã tinh trùng nhau, lại có Khai Môn — điểm đáng chú ý về cấu trúc, không luận thêm ở đây).
- Đọc cấu trúc nhanh (không phải luận giải): người hỏi (can ngày Nhâm) ở Khảm 1 thiên can Quý; việc hỏi (can giờ Bính) ở Tốn 4 thiên can Nhâm; Trực Phù ở Tốn 4 cùng cung với can giờ; Trực Sử Hưu Môn ở Chấn 3.

---

## 20. Dữ liệu cần thu thập tiếp

1. **Vector kiểm chứng (ưu tiên cao nhất):** B7 đã có (mục 1.1); B1–B6/V1–V3/K1/K3/V5 đã có theo spec 05/12/2026 mục 8 (nội dung chi tiết xem spec gốc — không chép lại toàn bộ vào đây). **Còn thiếu:** (a) ca dương cục Z = 5 (Trực Sử rơi trung cung — kiểm tra xử lý Z = 5); (b) ca âm cục F = 5 — đã có 1 vector V3 (âm 8, P = 6, F = 5, khớp 100%), còn thiếu vector độc lập thứ hai (Trực Phù rơi trung cung — kiểm tra Cầm làm Trực Phù); (c) giờ can Giáp **ban ngày** (logic g' = 0, Z = P đã kiểm qua K1 giờ Giáp Tý 23:30; còn thiếu 1 ca Giáp ban ngày để khẳng định không vướng đổi ngày 23:00); (d) ca **ranh giới tiết khí** (±2h quanh giao tiết, vd Mang Chủng 05/06/2026 22:48 GMT+7 — kiểm tra Chiết Bổ đổi cục đúng khoảnh khắc); (e) ca Trí Nhuận vs Chiết Bổ khác nhau (sau Mang Chủng/Đại Tuyết). Mỗi ca cần ảnh chụp từ trang chuẩn + tính tay độc lập như B7. *[Đính chính 11/12/2026 sau thảo luận chéo: ca giờ Tý 23:00–23:59 đã kiểm chứng qua K1, không còn trong danh sách thiếu; lấy thêm ca Tý khác khi tiện.]*
2. **Bảng thập can khắc ứng đủ ~90 mục:** tên cách + cặp can (thiên trước, địa sau) + nguồn; hiện mới có 10 mục từ B7. Thu thập từ nhiều sách cổ đối chiếu, **tự viết** phần diễn giải.
3. **Bảng cách cục đủ:** điều kiện hình thành (logic, kiểm được bằng code) cho Phục/Phản Ngâm, Tam Kỳ Đắc Sử, Thanh Long Phản Thủ, Phi Điểu Điệt Huyệt, Ngọc Nữ Thủ Môn, Thiên/Địa/Nhân Độn, Tam Kỳ Nhập Mộ, Môn Bách, Kích Hình… *[Đính chính 11/12/2026 sau thảo luận chéo: đợt 1 chỉ Phục/Phản Ngâm (theo spec 05/12); mục tiêu ~15 mẫu là của đợt 2, mở rộng sau.]*
4. **Giờ giao tiết đủ 24 tiết:** kiểm chứng `ephemeris_lite.findSolarTerm` cho 24 tiết năm 2026 đối chiếu bảng thiên văn công khai (vd lunarnewyear.net), ghi sai số; nếu lệch > 1 phút thì dùng bảng mốc tĩnh thay vì tính runtime.
5. **Giấy phép bài Kỳ Môn Nhat Nguyệt:** xác minh bài viết thuộc nhóm CC nào (nếu muốn trích thuật ngữ dài); nếu không xác minh được thì chỉ tham khảo.
6. **Đối chiếu qimen-rs bằng CLI:** chạy `qimen paipan` cho B7 (2026-12-11 16:51, UTC+7) và ví dụ tháng 6, so từng ô với ảnh/README — đây là bước kiểm engine đối chiếu rẻ nhất (không cần viết code). Ghi lại kết quả đối chiếu (khớp/lệch ô nào) vào file tổng hợp.

---

## 21. Thiết kế module Kỳ Môn cho app Tinh Quẻ

### 21.1. Phạm vi tính năng

**Đợt 1 — "An bàn giờ, đọc bàn cơ bản, lưu lịch sử" (đã duyệt 05/12, đề nghị giữ nguyên):**

| # | Tính năng | Ghi chú |
|---|---|---|
| 1 | Nhập thời điểm (mặc định "ngay bây giờ") + việc cần hỏi (nhóm + mô tả tự do, tối đa 500 ký tự, được để trống) | Dương lịch, GMT+7 cố định; chưa hỗ trợ âm lịch/múi giờ |
| 2 | An bàn Kỳ Môn **thời gia** (theo giờ) — phương pháp duy nhất **Chuyển Bàn – Sách Bổ (tháo bù)** | Chạy offline, thuần Dart, tính ngay không cần mạng |
| 3 | Hiển thị bàn 3×3 + phiếu đầu (bát tự, không vong, tiết khí + giờ giao tiết, nguyên, cục, trực phù, trực sử) | Bố cục đúng vị trí trang mẫu, Nam ở trên |
| 4 | Bấm từng cung → trang chi tiết: nghĩa từng lớp (thần / cửa / sao / can) | Diễn giải tự biên, gắn nhãn "tham khảo" |
| 5 | Đọc nhanh một cung + gợi ý phương hướng (2–3 hướng tốt nhất) và khung giờ trong ngày (3 khung tốt nhất) | Thang điểm tự đề xuất, phải ghi rõ không phải phép cổ truyền |
| 6 | AI luận sâu theo việc cần hỏi (tùy chọn, chỉ khi bấm nút, cần key người dùng đã nhập) | Prompt riêng, output JSON `{tongQuan, cauHoi, loiKhuyen}` |
| 7 | Lưu/xem lại trong Lịch sử (`phanLoai: 'kymon'`) + tab Kỳ Môn, route, credits | Tận dụng hạ tầng lịch sử đa module đã có |

**Không làm ở đợt 1 (để sau, đã chốt trong spec):** "Phi Bàn", "Phi Toàn Bàn", phi bát thần / phi bát môn; bàn năm / tháng / ngày; lựa chọn phù đầu cho người dùng; tùy chọn số cục; la kinh, trạch, phong thủy; chọn ngày giờ hoàng đạo phức tạp; bảng **thập can khắc ứng** (~90 mục; mới đọc được 10 mục từ B7 + 37 mục từ ảnh trang cũ) và **81 cách cục** đầy đủ; diễn giải 81 cách cục đầy đủ.

**Các đợt sau (thứ tự đề xuất):**

| Đợt | Nội dung | Điều kiện tiên quyết |
|---|---|---|
| 2 | Thập can khắc ứng (bảng dưới ảnh trang) + 81 cách cục (cơ bản) | Có đủ dữ liệu: dịch từ `perfhelf/bigfishmarquis-qimen` (MIT, tiếng Trung) hoặc đọc đủ từ ảnh trang; chủ nhân duyệt nguồn |
| 3 | Phi Bàn + Phi Toàn Bàn (chọn phương pháp ở form nhập) | Kiến trúc đã tách `CachLapBan` nên chỉ thêm class mới, không sửa engine Chuyển Bàn |
| 4 | Bàn ngày / tháng / năm; chọn phù đầu; tùy chọn số cục | Cần vector kiểm chứng riêng cho từng loại bàn (hiện chưa có) |
| 5 | Luận theo dụng thần theo nhóm việc (công việc/tình cảm/tài chính…) thay vì gợi ý chung | Cần người am hiểu Kỳ Môn duyệt logic dụng thần; không tự bịa |
| 6 | Chọn ngày giờ (trạch cát đơn giản) | Chỉ sau khi đợt 2–3 ổn định; phạm vi cần chủ nhân duyệt riêng |

### 21.2. Trường phái / phương pháp mặc định

- **Mặc định duy nhất đợt 1: Chuyển Bàn – Sách Bổ (tháo bù, định nguyên theo phù đầu)** — đúng mặc định của trang mẫu tuvivietnam.vn/kymon, là chuẩn đối chiếu đã duyệt.
- **Cấm trộn phương pháp:** mọi lớp của một bàn (địa bàn, trực phù, trực sử, thiên bàn) phải thuộc đúng một phương pháp. Đây là anti-goal trong spec: trộn trực sử kiểu phi bàn với cửa kiểu chuyển bàn là thất bại dù app chạy được.
- **Các phương pháp khác để sau:** Phi Bàn, Phi Toàn Bàn — khi làm, thêm class `CachLapBan` mới, không sửa `ChuyenBanSachBo`.
- **Tên gọi cần thống nhất trong app:** "Chuyển Bàn – Sách Bổ" hiển thị ở phiếu đầu + credits; tránh gọi tắt "Kỳ Môn" không kèm phương pháp khi nói về thuật toán, vì các phương pháp cho kết quả khác nhau.

### 21.3. Kiến trúc module — cấu trúc thư mục/file

Theo đúng mẫu sẵn có của app (`model` + `logic` + `data` + `pages`, test song song trong `test/`), và plan 05/12:

```
lib/kymon/
  model/
    kymon_model.dart      # KyMonInput, KyMonBan, CungKyMon, enums (thần/cửa/sao/can)
    kymon_ten.dart        # Tên tiếng Việt + tên cung/hướng + credit thuật toán
  logic/
    kymon_engine.dart     # KyMonEngine + abstract CachLapBan + ChuyenBanSachBo
    kymon_truc_su.dart    # Quy tắc trực sử — FILE RIÊNG, ghim bằng test riêng
    kymon_bang_cuc.dart   # Bảng cục 24 tiết × 3 nguyên + âm/dương độn + định nguyên
    kymon_tiet_khi.dart   # Tiết khí qua ephemeris_lite
    kymon_goi_y.dart      # Đọc nhanh cung + chấm điểm hướng/khung giờ
    kymon_controller.dart # AsyncNotifier<KyMonBan?> (theo mẫu KinhdichController)
    kymon_prompts.dart    # Prompt AI riêng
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
  dien_giai.json          # Từ điển thành phần tự biên (8 thần, 8 cửa, 9 tinh, 10 can, 5 thuật ngữ)

test/kymon/
  kymon_bang_cuc_test.dart  kymon_tiet_khi_test.dart  kymon_truc_su_test.dart
  kymon_engine_test.dart    kymon_model_json_test.dart kymon_dien_giai_data_test.dart
  kymon_goi_y_test.dart     kymon_controller_test.dart kymon_home_page_test.dart
  ban_page_test.dart        cung_chi_tiet_page_test.dart kymon_prompts_test.dart
test/fixtures/kymon/
  ban_trang_12.json       # 12 vector bàn thật (spec mục 8) + B7 (mục 1.1 tài liệu này)

Thay đổi ngoài module:
  lib/core/lunar/         # Dời LunarService từ lib/kinhdich/logic/ sang dùng chung
                          # + thêm CanChiService (bát tự, không vong, trụ giờ/ngày/tháng/năm)
  lib/app.dart            # Thêm branch Kỳ Môn vào StatefulShellRoute (tab thứ 4, trước Lịch sử)
  lib/core/nav/main_shell.dart   # Thêm tab 'Kỳ Môn'
  lib/core/history/history_page.dart  # Thêm loại 'kymon' vào bộ lọc + card
  lib/core/data_credits/data_credits_page.dart  # +1 mục (tổng 9)
  pubspec.yaml            # assets assets/data/kymon/ (+ ephemeris_lite trực tiếp nếu chủ nhân duyệt)
```

**Nguyên tắc tách lớp quan trọng nhất:** phần "phương pháp lập bàn" (`CachLapBan`) tách khỏi engine; quy tắc trực sử tách file riêng (`kymon_truc_su.dart`) — vì đây là phần từng sai và khó nhất (đã sửa 1 lần sau khi đối chiếu 6 bàn mới). Sau này thêm Phi Bàn không được sửa `ChuyenBanSachBo`.

**Quy ước chỉ số (ghim trong code, theo plan):** can 0 = Giáp … 9 = Quý; chi 0 = Tý … 11 = Hợi; cung 1…9; toán tử `%` của Dart luôn trả kết quả không âm (dựa vào đó khi tính vòng).

**Trạng thái repo kiểm chứng ngày 11/12/2026 (chỉ đọc):** chưa có `lib/kymon/` và `test/kymon/` — module chưa bắt đầu. `lib/app.dart` vẫn 4 tab (Kinh Dịch · Tarot · Tử Vi · Lịch sử); `main_shell.dart` ghi rõ "khung điều hướng 4 tab". Tab Kỳ Môn là việc của Task 13. `ziwei_core: ^1.1.0` đã có trong `pubspec.yaml` → `ephemeris_lite` đã có sẵn dạng phụ thuộc bắc cầu (transitive). **Không cần cài package mới cho tiết khí** — chỉ cần khai báo trực tiếp hay không là quyết định (mục 21.8). `LunarService` vẫn ở `lib/kinhdich/logic/lunar_service.dart` (chưa dời sang `lib/core/`); lịch âm qua `vnlunar`, GMT+7. Lịch sử đã đa module: bảng `lich_su` có cột `phan_loai`, `HistoryRepository.getAll({phanLoai})`, filter theo loại đã có — chỉ cần thêm loại `'kymon'` và card hiển thị. Trang Credits hiện có **8 mục** → Kỳ Môn sẽ là mục thứ 9 (plan cũ ghi "10 mục" là số đếm cũ, đã lệch — builder cập nhật test theo số thực tế). AI đã có sẵn: `AiService` (OpenAI-compatible, key người dùng tự nhập trong Cài đặt) + pattern luận giải JSON dùng ở Kinh Dịch/Tarot/Tử Vi — Kỳ Môn chỉ cần prompt riêng, không làm hạ tầng AI mới.

### 21.4. Model dữ liệu

**Dart model (tóm tắt — chi tiết đầy đủ trong plan Task 4):**

```dart
enum BatThan { trucPhu, dangXa, thaiAm, lucHop, bachHo, huyenVu, cuuDia, cuuThien }
enum BatMon  { huu, sinh, thuong, do, canh, tu, kinh, khai }   // Hưu Sinh Thương Đỗ Cảnh Tử Kinh Khai
enum CuuTinh { thienBong, thienNham, thienXung, thienPhu, thienAnh,
               thienNhue, thienTru, thienTam, thienCam }        // Bồng Nhậm Xung Phụ Anh Nhuế Trụ Tâm Cầm
enum ThienCan { giap, at, binh, dinh, mau, ky, canh, tan, nham, quy }
// Hiển thị can/chi dùng CanChiService.tenCan/tenChi dùng chung, không map riêng.

class KyMonInput { DateTime thoiDiem; String nhomViec; String moTaViec; /* toJson/fromJson */ }

class CungKyMon {
  int soCung;            // 1..9
  BatThan? than;         // null ở trung cung
  BatMon? monThienBan; ThienCan? canThienBan; CuuTinh? tinhThienBan;
  bool coThienCam;       // true khi Thiên Cầm gửi ở cung này
  ThienCan? canDiaBan; CuuTinh? tinhDiaBan; BatMon? monDiaBan;
  ThienCan? canGiuaGui; // can rơi cung 5 gửi sang cung 2 ("Cầm <can>")
}

class KyMonBan {
  KyMonInput input;
  Tru truNam, truThang, truNgay, truGio;   // Tru = ({int can, int chi})
  List<List<int>> khongVong;                // 4 cặp chi thiếu, theo thứ tự năm/tháng/ngày/giờ
  TietKhi tiet; DateTime gioGiaoTiet;
  bool amDan; Nguyen nguyen; int cuc;       // Nguyen = thuong/trung/ha
  ThienCan truc;                            // can ẩn của lục giáp của trụ giờ
  int cungTrucPhu, cungGio, cungTrucSu;     // cung NGUYÊN (xem mục 12 về nhãn)
  CuuTinh trucPhuTinh; BatMon trucSuMon;
  bool trucSuGui;                           // true khi Z=5 gửi sang 2
  ThienCan canGiua;
  List<CungKyMon> cung;                     // 9 phần tử, index = soCung - 1
  /* toJson / fromJson — ngày âm KHÔNG nằm trong model; UI tính bằng LunarService.toLunar() lúc hiển thị */
}
```

**Lưu lịch sử (tận dụng schema sẵn có, không đổi DB):** bảng `lich_su` hiện tại đã đủ: `phan_loai = 'kymon'`, `input_json` = thời điểm + nhóm việc + mô tả, `ket_qua_json` = toàn bộ `KyMonBan.toJson()` + `luanGiaiAI` + `cauHoi` (khi có AI). Không cần nâng `dbVersion`. Card lịch sử: tiêu đề `Bàn Kỳ Môn — <nhóm việc>`, dòng phụ `dd/mm/yyyy hh:mm • <tiết> • <Âm/Dương> độn <n> cục`; bấm → mở `BanPage` với bàn đã lưu (không tính lại). Controller theo mẫu `KinhdichController` (`AsyncNotifier`): `lapBan()` → state + tự lưu DB + `ref.invalidate(historyListProvider)`; `xemLai(ban, {historyId})`; `ghiLuanGiaiAI(noiDung, cauHoi)`; `don()`; lỗi DB không chặn việc hiển thị bàn.

**JSON diễn giải (`assets/data/kymon/dien_giai.json`):**

```json
{
  "_credit": "Tự viết (Tinh Quẻ) — tham khảo, chưa đối chiếu sách",
  "nhan": "tham khảo",
  "than":  { "trucPhu": {"nguon": "tu-viet", "tomTat": "…", "doan": ["…"]}, "...": {} },
  "mon":   { "...": {} },
  "tinh":  { "...": {} },
  "can":   { "...": {} },
  "thuatToan": { "trucPhu": {}, "trucSu": {}, "cuc": {}, "nguyen": {}, "khongVong": {} }
}
```

Mỗi mục bắt buộc có `nguon == 'tu-viet'`, `tomTat` và `doan` không rỗng — test dữ liệu kiểm tra đủ 8+8+9+10+5 mục. **Thập can khắc ứng không có trong file này ở đợt 1.**

### 21.5. UI — bàn 3×3 và các màn hình

**Form nhập (`kymon_home_page.dart`, route `/kymon`):** 5 ô số: ngày/tháng/năm/giờ/phút (key `kymon-ngay`, `kymon-thang`, `kymon-nam`, `kymon-gio`, `kymon-phut`); mặc định = thời điểm hiện tại; nút "Ngày bây giờ" (`kymon-ngay-bay-gio`) điền lại giờ hiện tại. Nhóm việc: dropdown (`kymon-nhom-viec`): Công việc / Tình cảm / Tài chính / Đi lại / Sức khỏe / Khác. Mô tả tự do: TextField nhiều dòng, `maxLength: 500` (key `kymon-mo-ta`); được để trống. Validate: giờ 25 → hiện lỗi tiếng Việt ở `kymon-loi`; ngoài dải năm 1900–2199 → lỗi tiếng Việt, không crash. Nút "Lập bàn" (`kymon-lap`) → tính ngay offline → `context.push('/kymon/ban')`.

**Bàn 3×3 (`ban_page.dart`, route `/kymon/ban`):** bố cục đúng vị trí trang mẫu, **Nam ở trên** (hàng 1 → 3):

```
[Tốn 4] [Ly  9] [Khôn 2]
[Chấn 3][ giữa ][Đoài 7]
[Cấn 8] [Khảm 1][Cần 6]
```

- **Phiếu đầu** (`kymon-phieu-dau`): thời điểm lập (dương + âm qua `LunarService.toLunar`), bát tự 4 trụ, không vong 4 cặp, tiết khí + giờ giao tiết, nguyên, cục ("Âm độn 5 cục" / "Dương độn 7 cục"), trực phù, trực sử.
- **Mỗi ô cung** (key `kymon-cung-1` … `kymon-cung-9`), theo đúng thứ tự lớp của trang: tên thần (**đậm**); cửa thiên bàn + can thiên bàn; sao thiên bàn + can địa bàn; sao địa bàn; dòng cuối "cung + số + cửa địa bàn"; dòng "Cầm \<can\>" nếu cung nhận gửi. Trung cung chỉ in can giữa (dòng "Cầm \<can\>" chỉ hiện ở cung nhận gửi, không hiện ở trung cung).
- Tương tác: bọc `InteractiveViewer` (cuộn + thu phóng hai ngón); hỗ trợ xoay ngang; màu qua `Theme.of(context)`, cấm hex cứng; icon Material, cấm emoji; touch target ≥ 44px.
- **Dưới bàn** (`kymon-goi-y`): 3 hướng tốt nhất + 3 khung giờ tốt nhất, kèm câu bắt buộc: *"Gợi ý theo thang điểm tự đề xuất — chỉ mang tính tham khảo."* Nút "Luận giải sâu (cần key)" mở luồng AI (mục 21.6).
- `BanPage` nhận `ban` trực tiếp (khi mở từ Lịch sử) hoặc đọc `kyMonControllerProvider` (khi vừa lập).

**Chi tiết cung (`cung_chi_tiet_page.dart`):** mỗi lớp (thần / cửa thiên bàn / sao thiên bàn / can địa bàn / sao địa bàn / cửa địa bàn) có 1 mục nghĩa + nhãn nguồn "Tự viết — tham khảo". Hiển thị cả đọc nhanh 1–2 câu của cung đó (ghép từ `tomTat` + quan hệ can sinh/khắc).

**Gợi ý — thang điểm tự đề xuất (phải ghi rõ trong code + UI):** cửa Hưu/Sinh/Khai +2, Cảnh +1, Đỗ 0, Thương/Kinh/Tử −2; thần Trực Phù/Thái Âm/Lục Hợp/Cửu Thiên +2, Đằng Xá/Cửu Địa 0, Bạch Hổ/Huyền Vũ −2; tinh Thiên Tâm/Thiên Nhậm/Thiên Phụ/Thiên Bồng +1, Thiên Nhuế/Thiên Trụ −1, còn lại 0; can thiên bàn sinh can địa bàn +1, khắc −1 (ngũ hành của can). Điểm cung ∈ [−5, 5]. Gợi ý hướng: xếp 8 cung theo điểm giảm. Gợi ý khung giờ: lập lại bàn cho 12 giờ của ngày (engine thuần Dart, nhanh), chấm cùng thang điểm → 3 khung tốt nhất, 12 khung nối nhau đủ 24 giờ. **Đây là thuật toán do đội thiết kế đề xuất, không phải phép cổ truyền — không được trình bày như quy tắc cổ.**

### 21.6. AI luận sâu (`kymon_prompts.dart`)

- Prompt riêng: system yêu cầu trả JSON, "không bịa"; user = JSON rút gọn (thời điểm, bát tự, tiết/nguyên/cục, trực phù + cung, trực sử + cung, 9 cung × {thần, cửa, can thiên, tinh thiên, can địa, tinh địa, cửa địa}, 3 gợi ý hướng) + việc cần hỏi. **Không gửi tên enum pinyin** (`trucPhu`, `thienAnh`) sang AI — gửi tên tiếng Việt.
- Chỉ gọi khi bấm nút; chưa có key → dialog "Chưa cấu hình AI" (luồng như Tử Vi); parse bằng `LuanGiaiJson.tryParse` đã có; kết quả lưu vào lịch sử qua `controller.ghiLuanGiaiAI`; mở lại bàn đã có `luanGiaiAI` thì hiện ngay.

### 21.7. Test kiểm chứng

**Fixture bắt buộc — 12 bàn thật + B7 (`test/fixtures/kymon/`):** toàn văn 12 bàn (B1–B6, V1–V3, K1, K3, V5) đã có trong spec mục 8: mỗi bàn gồm thời điểm, bát tự, không vong, tiết/nguyên/âm-dương/cục, can giữa, cung trực phù / cung giờ / cung trực sử, và 8 cung × 8 lớp + nhãn. Gõ fixture từ spec, giữ nguyên các ngoại lệ `null` (B1 `trucPhuTinh: null`, B3 bát tự thiếu, B4 cung 6 `canThienBan: null`). Thêm **B7** (mục 1.1 tài liệu này) làm vector thứ 13.

**Bộ test (theo plan Task 1–5, 7–12):**

| Test | Nội dung kiểm |
|---|---|
| `kymon_bang_cuc_test` | Bảng 24 tiết khớp nguyên văn README `arc119226/qimen_dunjia`; âm/dương theo `index >= 12`; định nguyên theo phù đầu đúng 6 bàn; 5 giá trị cục đã xác minh |
| `kymon_tiet_khi_test` | 2 mốc đã biết sai số ≤ 2 phút (Tiểu Tuyết 14:22:41 22/11/2026; Đông chí 03:49:54 22/12/2026, GMT+7); ranh giới ±1 phút đổi tiết; trụ tháng/năm theo tiết |
| `kymon_truc_su_test` | 6 điểm gốc từ trang + `viTri(9,4,âm)=5`, `gui(5)=2`; `truc` của giờ Tân Dậu = Quý; `gioTrongCuc` = 7 |
| `kymon_engine_test` | **12 vector + B7 trùng 100% ở 9 cung × 8 lớp + 2 nhãn**; bất biến (8 thần / 8 cửa đôi một khác nhau) trên 12 bàn + 200 thời điểm ngẫu nhiên cố định; nhãn trực phù lấy cung NGUYÊN vs nhãn trực sử lấy cung ĐÃ GỬI (test riêng, V2/V3); ngoài dải 1900–2199 → `ArgumentError`; giờ ≥ 23:00 đổi ngày (K1); ranh giới tiết đổi cục |
| `can_chi_service_test` | `so60`/`tuSo60` nghịch đảo nhau 0..59; trụ ngày 3 mốc; trụ giờ ngũ thử (B1/B4/B6); không vong 4 trụ B1 |
| `kymon_model_json_test` | `KyMonBan.fromJson(b.toJson())` tròn vẹn (dựng tay từ B1) |
| `kymon_dien_giai_data_test` | Đủ 8 thần + 8 cửa + 9 tinh + 10 can + 5 thuật ngữ; `nguon == 'tu-viet'`, `tomTat`/`doan` không rỗng, `nhan == 'tham khảo'` |
| `kymon_goi_y_test` | Điểm ∈ [−5,5] trên 12 bàn; đủ 8 cung xếp giảm; 12 khung giờ nối nhau đủ 24h; `docNhanh` cung 2 B1 chứa 'Cảnh' + 'Trực Phù', ≤ 320 ký tự |
| `kymon_controller_test` | DB in-memory: `lapBan` → 1 bản ghi `phanLoai == 'kymon'`, `ketQuaJson['cuc'] == 5` (B1); `xemLai`, `ghiLuanGiaiAI`, `don()` |
| Widget test | Form mặc định + để trống việc vẫn lập được + `maxLength 500` + giờ sai báo lỗi; bàn đủ 9 key + phiếu đầu chứa chuỗi đã chốt; bấm cung → chi tiết |
| `kymon_prompts_test` | System chứa 'JSON', 'không bịa'; user chứa tên tiếng Việt, không chứa pinyin enum |

**Cổng kiểm mô hình trên bàn mới (Task 6 — đã xong 05/12, còn thiếu):** 6 bàn mới đã lấy, **dự đoán trước khi mở trang rồi mới đối chiếu** — khớp 12/12. Còn thiếu, làm khi tiện, **không chặn đợt 1** nhưng phải ghi rõ trong app/code ở các ca chưa có vector: 1 bàn **dương cục có Z = 5** (chứng minh "trực sử gửi cung 2" ở dương cục); 1 bàn **âm cục có can giờ rơi cung 5** (F = 5 ở âm cục — đã có V3, cần thêm 1 bàn độc lập thứ hai); 1 bàn **giờ can Giáp**; bàn quanh **ranh giới tiết khí** (mốc giờ chính xác khi tiết giao — hiện chỉ có Tiểu Hàn 21:09:57 05/01/2027); bảng thập can khắc ứng dưới ảnh (mới đọc được 37/~90 mục, tên cặp mới đọc từ 4 ảnh — nay thêm 10 mục từ B7, tổng chưa đủ); lấy vector mới từ trang **phải được chủ nhân đồng ý trước**; đọc ảnh phải cắt + phóng to vùng bát tự và ghi ra file ngay.

**Kiểm cuối (Task 14):** `flutter analyze` 0 issue; toàn bộ test cũ + mới pass; đo trên emulator 360dp (bàn đọc được, cuộn/thu phóng 2 ngón, xoay ngang), chụp 2 ảnh lưu theo quy ước của đội.

### 21.8. Ước lượng (theo quy trình nhanh: đóng băng yêu cầu → chia làn → tích hợp + test toàn bộ cuối)

Đơn vị: **buổi làm việc** (1 buổi ≈ nửa ngày làm tập trung của 1 builder; đã tính cả viết test trước — TDD theo plan). Tổng **12–14 buổi cho tổng đợt 1** (effort code theo bảng task dưới đây cộng lại là 11–13 buổi; cộng P0 chốt khẩu kính 0,5 + quét đối chiếu engine MIT 0,5). *[Chốt 11/12/2026 sau thảo luận chéo hai đội — xem `thiet-ke-module-ky-mon-don-giap.md` §9.]* Có thể chia 2–3 làn song song theo vùng file (engine / dữ liệu+UI / controller+lịch sử), 1 người tích hợp chạy kiểm tra toàn bộ + build cuối. Không cắt test hồi quy/toàn bộ cuối.

| Task (theo plan 05/12) | Việc | Ước lượng |
|---|---|---|
| 1 | Dời `LunarService` → `lib/core/lunar/` + `CanChiService` | 0,5 buổi |
| 2 | Tiết khí + trụ năm/tháng theo tiết | 1 buổi |
| 3 | Bảng cục 24 tiết + định nguyên | 0,5 buổi |
| 4 | Model + fixture 12 bàn (+ B7) | 1 buổi |
| 5 | Engine Chuyển Bàn (trực phù, trực sử, thiên bàn) | 1,5–2 buổi |
| 6 | Kiểm mô hình trên bàn mới | **Đã xong 05/12 — 0 buổi** (chỉ còn vector bổ sung, mục 20) |
| 7 | Diễn giải JSON + repository | 1,5–2 buổi (phần lớn là **viết nội dung** 8+8+9+10+5 mục, không phải code) |
| 8 | Gợi ý hướng + khung giờ | 0,5–1 buổi |
| 9 | Controller + lưu lịch sử | 0,5 buổi |
| 10 | Form nhập | 0,5–1 buổi |
| 11 | Bàn 3×3 + chi tiết cung | 1,5 buổi (UI nặng nhất: ô cung nhiều lớp, InteractiveViewer, xoay ngang) |
| 12 | AI luận giải | 0,5 buổi |
| 13 | Route, tab, lịch sử, credits | 0,5 buổi |
| 14 | Kiểm cuối (analyze + full test + đo emulator 360dp + chụp ảnh) | 1 buổi |
| — | **Tổng đợt 1 (effort code; tổng đợt 1 gồm P0 + quét đối chiếu là 12–14 buổi)** | **11–13 buổi** |
| — | Đợt 2 (khắc ứng + 81 cách cục, gồm dịch từ tiếng Trung) | 3–5 buổi (chưa kể thời gian duyệt nội dung) |
| — | Đợt 3 (Phi Bàn + Phi Toàn Bàn) | 2–3 buổi (nhờ đã tách `CachLapBan`) |

Lưu ý: Task 7 (viết diễn giải) là khối lượng nội dung lớn nhất và dễ bị đánh giá thấp — nên giao riêng cho người viết nội dung, song song với làn engine, và chủ nhân duyệt gom cuối thay vì duyệt từng mục giữa đường.

### 21.9. Rủi ro kỹ thuật

| Rủi ro | Mức | Xử lý |
|---|---|---|
| Quy tắc "Z = 5 → gửi 2" ở **dương cục** chưa có vector; F = 5 ở âm cục mới có 1 vector V3, chưa có vector độc lập thứ hai; giờ can Giáp chưa có vector | Trung bình | Ghi rõ "chưa kiểm chứng" cho các ca đó trong code/app; lấy thêm vector khi tiện; nếu lệch → DỪNG và báo chủ nhân, không tự nới quy tắc |
| Trộn phương pháp (Chuyển Bàn vs Phi Bàn) khi thêm tính năng sau | Cao | Tách `CachLapBan`; review bắt buộc: mọi lớp của 1 bàn phải cùng phương pháp; test 12 vector + B7 chạy lại sau mỗi thay đổi engine |
| Nhãn trực phù (cung NGUYÊN) vs trực sử (cung ĐÃ GỬI) viết nhầm | Cao | Test riêng cho 2 nhãn (V2/V3); đặt tên biến phân biệt `cungGio` / `cungGioKy`, `cungTrucSu` / `cungTrucSuKy` |
| `ephemeris_lite` tính giờ giao tiết lệch | Trung bình | Đối chiếu 2 mốc đã biết, sai số cho phép ±2 phút; lệch hơn → dừng, báo chủ nhân, không nới sai số |
| Trụ năm Lập xuân vs Tết chưa có vector | Thấp | Mặc định Lập xuân (cách quen của Kỳ Môn), ghi chú trong app; lấy vector quanh Lập xuân/Tết khi tiện |
| Diễn giải tự biên chưa đối chiếu sách | Trung bình | Nhãn "tham khảo" mọi nơi; tách JSON khỏi code để sửa dễ; chủ nhân duyệt gom cuối |
| Nhãn "Thiên Ấn" (B1) khác mô hình ("Thiên Anh") | Thấp | Hiển thị theo mô hình + ghi chú; hỏi chủ nhân nếu thấy sai |
| Trang mẫu đổi thuật toán | Thấp | App không gọi trang lúc chạy; 12 vector + B7 đã lưu là chuẩn; engine ghim bằng test |
| Đọc nhầm ảnh khi lấy vector mới | Trung bình | Cắt phóng to vùng bát tự; kiểm chéo bằng dữ kiện độc lập (bát tự, không vong) |
| Thang điểm gợi ý bị hiểu là phép cổ truyền | Trung bình | Câu giải thích bắt buộc dưới mục gợi ý + comment đầu file `kymon_goi_y.dart` |
| `ephemeris_lite` chỉ là phụ thuộc bắc cầu qua `ziwei_core` | Thấp | Nếu `ziwei_core` đổi/bỏ phụ thuộc này thì Kỳ Môn vỡ — khai báo trực tiếp (quyết định mục 22.5) |

**Lưu ý cho đội tổng hợp/triển khai:** hai điểm plan/spec cũ từng ghi **sai** và đã đính chính 06/12 — dùng bản đính chính: (a) V4 **không** phải ca Z = 5 (Z = 3, dương cục 2); ca Z = 5 → gửi 2 ở âm cục là **V2 và V5**; (b) số mục credits sau khi thêm Kỳ Môn là **9**, không phải 10. Không cần nghiên cứu lại thuật toán — phần việc còn lại là **thiết kế UI chi tiết + viết nội dung diễn giải + lấy vector bổ sung**, không phải nghiên cứu engine. Rủi ro lớn nhất không phải code mà là **nội dung diễn giải tự biên chưa đối chiếu sách** và **thang điểm gợi ý bị hiểu nhầm là phép cổ** — cả hai đều xử lý bằng nhãn "tham khảo" + câu giải thích bắt buộc trong UI, không xử lý bằng code.

---

## 22. Quyết định cần chủ nhân chốt

1. **Phương pháp định cục mặc định:** Chiết Bổ (đề xuất — theo B7 "Sách Bổ", đa số hiện đại) + cho chọn Trí Nhuận/Mao Sơn trong cài đặt, hay chỉ làm một pháp? (Đề xuất: mặc định Chiết Bổ, hiển thị tên pháp trên bàn.)
2. **Đổi ngày giờ Tý:** 23:00 đổi ngày (chuẩn Kỳ Môn, qimen-rs mặc định) hay 00:00 (giờ dân sự, khớp setting hiện tại của Tử Vi/Mai Hoa)? Lưu ý: chọn 23:00 thì ngày 23:00–24:00 thuộc ngày hôm sau (can chi ngày + tuần khác).
3. **Giờ chân thái dương:** dùng giờ dân sự GMT+7 (đề xuất đợt 1, khớp toàn app) hay thêm tùy chọn hiệu chỉnh theo kinh độ nơi người dùng đứng?
4. **Phạm vi đợt 1:** chỉ Thời gia Chuyển Bàn + hiển thị bàn + tra cứu sao/cửa/thần (đề xuất), hay kèm thêm Nhật gia / chọn giờ tốt / luận giải tự động? (Đề xuất: đợt 1 chỉ an bàn + hiển thị + tra cứu; chọn giờ tốt và luận giải là đợt 2.) Riêng mục gợi ý hướng/khung giờ (thang điểm tự đề xuất, không phải phép cổ): **giữ hay bỏ khỏi đợt 1** để tránh cảm giác "bịa phép"?
5. **Phụ thuộc `ephemeris_lite`:** khai báo trực tiếp trong `pubspec.yaml` (rõ ràng, chống vỡ nếu `ziwei_core` đổi phụ thuộc) hay dùng bắc cầu qua `ziwei_core` (không thêm package mới)? Đề xuất của đội: **khai báo trực tiếp** — cần chủ nhân duyệt vì quy tắc "cài package mới phải duyệt ở phiên chính" (dù package đã có sẵn trong cây phụ thuộc).
6. **Trụ năm theo Lập xuân** (mặc định trong spec, chưa có vector quanh Lập xuân/Tết): chốt Lập xuân hay Tết? Đề xuất: Lập xuân + ghi chú trong app.
7. **Giờ Tý 23:00–24:00 đổi trụ ngày sang hôm sau** (đã kiểm bằng K1): xác nhận chốt theo trang.
8. **Bảng thập can khắc ứng:** đợt 1 không hiển thị (đã chốt) — xác nhận lại, hay chủ nhân muốn đưa bản rút gọn 10 mục đã đọc được từ B7 vào đợt 1 với nhãn "chưa đủ"?
9. **Vector bổ sung từ tuvivietnam.vn:** chủ nhân có đồng ý cho truy cập trang lấy thêm các bàn còn thiếu (dương cục Z = 5, âm cục F = 5, giờ Giáp, ranh giới tiết) không — và khi nào (trước hay sau đợt 1)?
10. **Tên hiển thị tiếng Việt:** duyệt bảng mục 16 (đặc biệt "Trực Phù/Trực Sử" trùng tên sao Tử Vi — có cần ghi "(Kỳ Môn)" khi hiển thị chung?).
11. **Nguồn luận giải:** tự viết toàn bộ diễn giải sao/cửa/thần/cách cục bằng lời của dự án (đề xuất — đường sạch về bản quyền), hay xin phép/dùng nguồn có sẵn? (Không chép text từ tuvivietnam.vn hay sách hiện đại.)
12. **Mốc năm:** Kỳ Môn dùng Lập Xuân đổi năm trụ (khác mốc Tết của Tử Vi trong app) — chấp nhận hiển thị hai mốc khác nhau theo module, hay thống nhất một mốc? (Đề xuất: mỗi module theo đúng môn của nó, ghi chú rõ trên màn hình.)
13. **Thương mại/phi thương mại:** app hiện phi thương mại do dữ liệu Tử Vi CC BY-NC; Kỳ Môn tự biên + MIT không đổi kết luận đó. Chủ nhân có giữ nguyên hướng phi thương mại không (ảnh hưởng credit + lựa chọn nguồn sau này)?
14. **Thứ tự làm:** spec chốt "Tử Vi trước, Kỳ Môn sau" — Tử Vi đã xong (bản 1.0.0 mã 2001 đã đạt trên điện thoại thật 11/12). Xác nhận **bắt đầu Kỳ Môn ngay** hay còn việc Tử Vi/iOS nào chặn trước?

---

## 23. Rủi ro (tổng hợp)

1. **Tranh cãi trường phái là rủi ro sản phẩm lớn nhất:** cùng một thời điểm, hai app Kỳ Môn có thể ra hai bàn khác nhau (định cục, gửi cung, tên thần, đổi ngày). Giảm thiểu: ghi rõ mọi quy ước đã chọn trên bàn (pháp định cục, Chuyển Bàn, đổi ngày, không hiệu chỉnh kinh độ) + cho người dùng chọn pháp trong cài đặt (theo mẫu setting Tết/Lập Xuân đã có).
2. **Rủi ro tính toán gần ranh giới tiết khí:** sai vài phút giờ giao tiết là sai cả bàn. Giảm thiểu: giờ tiết khí phải từ nguồn thiên văn chính xác (kiểm chứng ephemeris_lite, mục 20.4); hiển thị cảnh báo khi thời điểm nằm trong ±2h quanh giao tiết.
3. **Rủi ro bản quyền nội dung luận giải:** tên cách + cặp can là sự kiện khách quan; **lời luận giải** của sách/trang hiện đại thì không được chép. Mọi diễn giải trong app phải tự viết.
4. **Rủi ro repo đối chiếu còn non:** qimen-rs (11 sao, ~3 tháng) và qimen-dunjia-engine (0 sao, ~2 tháng) đều rất mới, một tác giả — chỉ dùng làm fixture đối chiếu, không nhúng code; chuẩn vàng vẫn là **B7/tuvivietnam.vn**.
5. **Rủi ro nhầm lẫn với Tử Vi:** trùng tên (Trực Phù, Thiên Cầm? không — Thiên Cầm chỉ có ở Kỳ Môn; Trực Phù trùng sao Tử Vi; Thiên Bồng/Thiên Nhuế… trùng tên sao Tử Vi khác hẳn). Cần phân tách model/dữ liệu theo module, không dùng chung bảng sao.
6. **Rủi ro hiệu năng không đáng kể:** an bàn là tính toán thuần túy O(1), offline hoàn toàn; không cần mạng, không cần thêm package nặng. Rủi ro duy nhất là sai số lịch (mục 2).

---

## 24. Nguồn tham khảo chính (đã đọc 11/12/2026, chỉ đọc)

- **Chuẩn bắt buộc:** Tinh Bàn Kỳ Môn, tuvivietnam.vn / CLB Phong thuỷ Thăng Long — `https://tuvivietnam.vn/kymon/tinhbankymon` (xem ảnh B7, mục 1).
- Spec + plan gốc (đầy đủ thuật toán, 12 vector, bảng cục): `docs/superpowers/specs/2026-12-05-ky-mon-don-giap-design.md`, `docs/superpowers/plans/2026-12-05-tinhque-ky-mon-don-giap.md`; quyết định 7.27–7.31 trong `docs/superpowers/specs/2026-11-29-app-tinh-que-design.md`.
- Vũ Giới (Phong Thuỷ Liên Hoa): "Kỳ Môn Độn Giáp là gì: bàn cục, Tam Kỳ, Bát Môn" — `https://vugioi.com/bai-viet/ky-mon-don-giap-la-gi-ban-cuc-tam-ky-bat-mon`; "Kỳ Môn Độn Giáp và trận pháp" — `https://vugioi.com/bai-viet/ky-mon-don-giap-va-tran-phap`; "Yên Ba Điếu Tẩu Ca 5" — `https://vugioi.com/bai-viet/yen-ba-dieu-tau-ca-5-cuu-tinh-bat-mon-truc-phu-truc-su`.
- Nhật Nguyệt: "Kỳ Môn Độn Giáp là gì? Cấu trúc bàn Kỳ Môn" — `https://nhatnguyet.org/kien-thuc/bai-viet/ky-mon-don-giap-la-gi-cau-truc-ban-ky-mon-f2b951`; "Dương độn hay Âm độn, cục số, Trực Phù Trực Sử" — `https://nhatnguyet.org/kien-thuc/bai-viet/duong-don-am-don-cuc-so-truc-phu-truc-su-4e65c8`.
- K Fortune: "How the Qimen Dunjia Chart Calculator Works" — `https://www.mykfortune.com/learn/qimen-how-the-chart-calculator-works/`.
- stem-branch research: "Qi Men Dun Jia: The 拆補法 vs 置閏法 Controversy" — `https://github.com/h4x0r/stem-branch/blob/HEAD/docs/qimen-dunjia-research.md`.
- SpenserCai/qimen-rs — `https://github.com/spensercai/qimen-rs` (MIT, v0.2.1).
- wyl743405571-cpu/qimen-dunjia-engine — `https://github.com/wyl743405571-cpu/qimen-dunjia-engine` (MIT).
- arc119226/qimen_dunjia — `https://github.com/arc119226/qimen_dunjia/blob/HEAD/CLAUDE.md` (LICENSE chưa xác minh).
- Maximilian-Winter/Qimen-Dunjia — `https://github.com/maximilian-winter/qimen-dunjia/blob/HEAD/README.md` (không thấy LICENSE).
- Qimen calculator (đối chiếu): `https://qimen.astralogy.org/en`.
- *Độn Giáp Diễn Nghĩa* quyển 1 (bản dịch hiện đại, qimenxue.com) — `https://www.qimenxue.com/zh-hant/wiki/dunjia-02/`; "Thời gia/Nhật gia/Nguyệt gia/Niên gia khác nhau" (divinationhub.tw) — `https://divinationhub.tw/blog/qimen/fundamentals/qimen-time-scales.html`.
- Tiết khí 2026: Wikipedia "芒种"; lunarnewyear.net "Solar Terms 2026" — `https://www.lunarnewyear.net/articles/24-solar-terms/2026`; TVBS (Đài thiên văn Đài Bắc) 2026 Mang Chủng 05/06 23:48.
- Can chi ngày: ezfate.com (công thức JDN + Python); cybertaoist.com/almanac/2026-06-07 (Nhâm Tý); masterseanchan.com (ghi Ất Mão — **sai**, xem mục 3.1).
- Trong repo app: `docs/nghien-cuu/tong-hop.md`, `repo-github.md`, `kinh-dich-mai-hoa.md`; `lib/kinhdich/logic/lunar_service.dart`, `lib/kinhdich/data/lap_xuan_loader.dart`, `assets/data/kinh_dich/lap_xuan_map.json` (1900–2100, chỉ Lập Xuân); `pubspec.yaml` (`vnlunar` 1.2.0, `ziwei_core` 1.1.0); pub cache `ephemeris_lite-1.1.0` (`src/ganzhi.dart`, `src/chinese_calendar.dart` — có `findSolarTerm`).
- Ảnh gốc 6 bàn đầu + file mô hình: `C:\Users\Admin\Documents\ZCode\tinhque-khao-sat-tuvi-kymon\` (không commit; chỉ trên PC).

**Kết luận một câu:** Kỳ Môn làm được trên khung app hiện có mà **không cần thêm package** (tứ trụ + tiết khí đã nằm trong `ephemeris_lite`, âm lịch đã có `vnlunar`); việc chính là tự viết engine Dart thuần theo công thức mục 12 với quy ước theo **chuẩn B7/tuvivietnam.vn**, fixture đối chiếu bằng qimen-rs + qimen-dunjia-engine, và dữ liệu luận giải (khắc ứng ~90 mục, cách cục) tự viết ở đợt 2 — quyết định cần chủ nhân chốt nằm ở mục 22.
