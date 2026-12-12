# Phân tích kết quả đối chiếu độ sáng tứ hóa — 12/12/2026

Căn cứ: `doi-chieu-do-sang-tu-hoa-ke-hoach.md` (12 lá phủ 40 ô thiếu),
`doi-chieu-do-sang-tu-hoa-ket-qua-web.md` (kết quả web thật: lá 1–6 khớp
dự kiến 100%; lá 7–12 lệch toàn bộ vị trí). Phân tích bằng engine app
(`TuViEngine.lap`) chạy trực tiếp trên đầu vào kế hoạch + biến thể.

## 1. Lá 1–6: khớp tuyệt đối, 24 ô mới chắc chắn

Chạy lại engine với đúng đầu vào kế hoạch: cả 6 lá cho vị trí tứ hóa
trùng từng chi với web đã ghi. Cộng 8 ô biết trước = **32/48 ô chắc
chắn**, không mâu thuẫn nội bộ:

| Hóa | Tý | Sửu | Dần | Mão | Thìn | Tỵ | Ngọ | Mùi | Thân | Dậu | Tuất | Hợi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Lộc | ? | Đ (L1) | V (L6) | ? | ? | Đ (L4) | H (L3) | B (L5) | Đ (1991) | H (L2) | ? | H (2026) |
| Quyền | H (L3) | Đ (L4) | V (L2) | V (2026) | ? | ? | B (L1) | ? | Đ (1991) | ? | V (L6) | B (L5) |
| Khoa | B (L2) | ? | V (L6) | ? | V (L1) | Đ (1991) | Đ (2026) | ? | ? | H (L4) | V (L3) | B (L5) |
| Kỵ | H (L5) | Đ (L2) | ? | ? | Đ (L6) | H (L1) | ? | ? | H (2026) | H (1991) | Đ (L4) | H (L3) |

16 ô còn thiếu đúng là mục tiêu của lá 7–12: Lộc Tý/Mão/Thìn/Tuất,
Quyền Thìn/Tỵ/Mùi/Dậu, Khoa Sửu/Mão/Mùi/Thân, Kỵ Dần/Mão/Ngọ/Mùi.

## 2. Lá 7–12: lệch là quay đều cả bàn, không phải lệch an sao

Đối chiếu từng lá: sao tứ hóa đúng (đúng can năm), **cung chức năng
đúng từng cung** (vd L7 Lộc Điền Trạch, Quyền Phúc Đức, Khoa Phụ Mẫu,
Kỵ Mệnh — trùng engine), chỉ **chi ghi lệch đều một hằng số** cho cả
4 hóa trong cùng lá:

| Lá | Chi engine dự kiến (Lộc/Quyền/Khoa/Kỵ) | Chi web đã ghi | Lệch đều |
|---|---|---|---|
| L7 | Tuất/Dậu/Thân/Mùi | Thân/Mùi/Ngọ/Tỵ | −2 |
| L8 | Tý/Thìn/Sửu/Dậu | Tuất/Dần/Hợi/Mùi | −2 |
| L9 | Mão/Dần/Mão/Dần | Dậu/Thân/Dậu/Thân | +6 |
| L10 | Thìn/Tỵ/Mùi/Sửu | Dần/Mão/Tỵ/Hợi | −2 |
| L11 | Sửu/Mùi/Dần/Mão | Mùi/Sửu/Thân/Dậu | +6 |
| L12 | Sửu/Tỵ/Tỵ/Ngọ | Mão/Mùi/Mùi/Thân | +2 |

Kiểm biến thể đầu vào bằng engine, không biến thể nào cho ra đúng
bộ chi web đã ghi ở đầu vào gần kế hoạch:

- Đảo ngày/tháng: không thể (ngày 14/24 > 12 ở cả 6 lá).
- Giờ sinh 0–23, ngày ±5, tháng ±2, năm ±2, giới tính nữ, nhập âm
  lịch cùng số, năm xem khác: **0 khớp** cho cả 6 lá.
- Quét rộng ngày ±45 × giờ chẵn: L7/L9/L10 **0 khớp**; L8/L11 chỉ
  khớp ở ngày/giờ không liên quan kế hoạch (vd L8 phải là 22h các
  ngày khác hẳn) — không phải lỗi nhập một trường.

Quay đều cả bàn gồm cả phụ tinh phụ thuộc tháng/giờ (Hữu Bật L7/L9,
Văn Xương L8, Tả Phù L10 đều lệch cùng hằng số) trong khi cung chức
năng giữ nguyên là điều **không xảy ra được** với bất kỳ đầu vào thật
nào: chính tinh neo theo cục + ngày âm, phụ tinh neo theo tháng/giờ,
không cùng quay với cung chức năng. Kết luận: **engine không lệch an
sao; chi ở lá 7–12 bị đọc/ghi lệch khi lập web** (đọc nhầm nhãn chi
ở góc ô theo hằng số từng lá), còn sao + cung chức năng + chữ độ
sáng đọc đúng.

## 3. Kiểm chéo chữ độ sáng lá 7–12 theo 2 cách hiểu

**Cách A — tin chi đã ghi:** mâu thuẫn ít nhất 4 chỗ với ô đã chắc:
L7 Lộc@Thân V ≠ Đ đã biết; L9 Quyền@Thân V ≠ Đ; L10 Khoa@Tỵ V ≠ Đ;
L11 Lộc@Mùi Đ ≠ B (L5). Loại bỏ.

**Cách B — chi đúng là chi dự kiến của engine, chữ độ sáng giữ
nguyên:** khớp mọi kiểm chéo trừ một chỗ:

- L8 Kỵ@Dậu H = ô đã biết H ✓ (kiểm cơ chế hóa×chi: Liêm Trinh vs
  Văn Xương cùng H)
- L10 Kỵ@Sửu Đ = L2 Đ ✓; L11 Lộc@Sửu Đ = L1 Đ ✓, Khoa@Dần V = L6 V ✓
  (khác sao gốc, cùng chữ — cơ chế hóa×chi đứng vững)
- L12 Lộc@Sửu Đ = L1/L11 Đ ✓
- **Mâu thuẫn duy nhất: L12 Khoa@Tỵ ghi B, ô đã biết là Đ** (1991
  Văn Khúc@Tỵ Đ; L12 Vũ Khúc@Tỵ). Hoặc chữ B đọc nhầm, hoặc độ sáng
  còn phụ thuộc sao gốc chứ không chỉ hóa×chi.

Giá trị 16 ô theo cách B (chưa đủ chắc để code vì chi chưa được đọc
lại độc lập và còn mâu thuẫn L12): Lộc Tý H, Mão B, Thìn V, Tuất V;
Quyền Thìn B, Tỵ B, Mùi V, Dậu H; Khoa Sửu Đ, Mão V, Mùi V, Thân Đ;
Kỵ Dần H, Mão H, Ngọ H, Mùi Đ.

## 4. Việc cần làm tiếp

1. **Lập lại lá 7–12 trên web** đúng đầu vào kế hoạch (nam, năm xem
   2026): L7 24/04/1998 18:00; L8 14/04/1986 18:00; L9 24/09/1988
   10:00; L10 14/05/1992 10:00; L11 24/01/1985 18:00; L12 24/05/1984
   02:00. Mỗi lá chụp ảnh bàn, đọc chi ở góc ô kèm cung chức năng +
   can chi trung tâm để neo, đối chiếu ngay với chi dự kiến ở bảng
   mục 2 trước khi ghi chữ độ sáng.
2. Chú ý riêng L12 Khoa Vũ Khúc@Tỵ: chữ là B hay Đ — quyết định cơ
   chế hóa×chi có thuần hay không.
3. Đủ 48/48 và hết mâu thuẫn mới lấp
   `QuyTacViet._doSongTuHoaDaBiet` + test ghim 48 ô, soát bug, commit
   đóng băng, đẩy master.

Chưa sửa code chuyến này: cây repo đang bẩn do đội sửa bug nhóm nên
sửa/nhỏ làm song song (theo điều kiện phối hợp đã giao), và bảng mới
chắc 32/48 ô.
