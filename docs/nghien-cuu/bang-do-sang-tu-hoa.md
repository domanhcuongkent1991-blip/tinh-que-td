# Bảng độ sáng tứ hóa — nghiên cứu 12/12/2026

Việc P1 (đối chiếu 12/12/2026 mục 2.3, mục 5): web tuvivietnam.vn ghi ký
hiệu độ sáng (M/V/Đ/B/H) kèm tứ hóa khác độ sáng sao gốc ở 4/4 trường
hợp của lá 12/12/2026. App cũ lấy độ sáng sao gốc nên sai cả 4.

**Kết luận ngắn:** chưa tìm được bảng độ sáng tứ hóa đầy đủ có căn cứ
(48 ô = 4 hóa × 12 chi) khớp với web. Chỉ có **8 ô quan sát trực tiếp**
từ 2 lá web. App triển khai đúng 8 ô đó; 40 ô còn lại tạm giữ quy tắc
cũ (độ sáng sao gốc) và ghi rõ là chưa biết — không bịa bảng.

## 1. Dữ liệu quan sát trực tiếp (8 ô)

### Lá 12/12/2026 07:15, can Bính (đối chiếu mục 2.3)

| Tứ hóa | Sao gốc | Chi | Web | Độ sáng sao gốc (app cũ) |
|---|---|---|---|---|
| Hóa Lộc | Thiên Đồng | Hợi | **(H)** | (Đ) |
| Hóa Quyền | Thiên Cơ | Mão | **(V)** | (M) |
| Hóa Khoa | Văn Xương | Ngọ | **(Đ)** | không có (phụ tinh) |
| Hóa Kỵ | Liêm Trinh | Thân | **(H)** | (V) |

### Lá mẫu 10/9/1991 02:00, can Tân (`docs/nghien-cuu/mau-la-so/ve_mau_4.py`)

| Tứ hóa | Sao gốc | Chi | Web | Độ sáng sao gốc |
|---|---|---|---|---|
| Hóa Lộc | Cự Môn | Thân | **(Đ)** | (Đ) |
| Hóa Quyền | Thái Dương | Thân | **(Đ)** | (H) |
| Hóa Khoa | Văn Khúc | Tỵ | **(Đ)** | (Đ) theo web |
| Hóa Kỵ | Văn Xương | Dậu | **(H)** | (H) theo web |

Bằng chứng web không lấy độ sáng sao gốc: cùng ô Thân lá 2026, web ghi
"Liêm Trinh (V)" nhưng "Hóa Kỵ (H)"; lá 1991 "Thái Dương (H)" nhưng
"Hóa Quyền (Đ)".

## 2. Các giả thuyết đã kiểm — đều không khớp đủ 8 ô

1. **Độ sáng sao gốc** (quy tắc cũ của app): sai 5/8 ô.
2. **Chỉ phụ thuộc độ sáng sao gốc + loại hóa:** loại bỏ — Hóa Lộc sao
   gốc (Đ) cho (Đ) ở Thân nhưng (H) ở Hợi.
3. **Bảng đắc/hãm tứ hóa trong sách phổ biến** (Tân Biên và các trang
   chép lại, tra 12/12/2026):
   - Hóa Lộc vượng Thìn/Tuất/Sửu/Mùi/Dần/Mão, hãm Tý/Ngọ/Thân/Dậu
     (một số bản thêm Tỵ/Hợi) → Thân phải hãm, web ghi (Đ). **Không khớp.**
   - Hóa Quyền đắc Thìn/Tuất/Sửu/Mùi, hãm Tý/Ngọ/Thân/Dậu/Hợi →
     Thân phải hãm, web ghi (Đ). **Không khớp.**
   - Hóa Khoa đắc Dần/Thân/Hợi, hãm Tý/Dậu → Ngọ/Tỵ không thuộc nhóm
     đắc, web ghi (Đ) cả hai. **Không khớp** (một dị bản ghi Khoa vượng
     tứ mộ, hãm phần còn lại — cũng không khớp).
   - Hóa Kỵ đắc Thìn/Tuất/Sửu/Mùi, hãm các chi còn lại → khớp 2 ô Kỵ
     đã biết (Thân H, Dậu H), nhưng một dị bản khác ghi Kỵ vượng
     Thìn/Tuất/Dậu/Mão/Dần/Thân thì ngược hẳn. Chưa đủ để khẳng định
     cả hàng Kỵ.
4. **Bảng 7 mức của Toàn Thư** (miếu/vượng/đắc địa/lợi ích/bình hòa/
   không đắc địa/lạc hãm cho từng sao): áp cho sao gốc cũng không ra
   chữ web (vd Liêm Trinh Thân miếu, web Hóa Kỵ (H); Thiên Đồng Hợi
   miếu, web Hóa Lộc (H)).
5. **Ngũ hành hóa × hành chi:** Hóa Lộc (Mộc) ở Hợi (Thủy sinh Mộc)
   phải sáng nhưng web (H); ở Thân (Kim khắc Mộc) phải hãm nhưng web
   (Đ) — ngược. Không khớp.
6. **"Vượng độ" tứ hóa theo một nguồn Nam phái** (Hóa Lộc: Dần/Thân
   nhập miếu, Tỵ/Hợi đắc địa, tứ mộ bình, Tý/Ngọ/Mão/Dậu lạc hãm):
   Thân miếu ≠ (Đ), Hợi đắc ≠ (H). Không khớp.

Nguồn web đã tra (12/12/2026): các trang sao Hóa Lộc/Hóa Quyền/Hóa
Khoa/Hóa Kỵ chép bảng đắc/hãm (tuvi.vn, hocvienlyso.org,
tracuutuvi.com, tuvinamphai.vn, tuvidausotoanthu.vn…), trang độ sáng
của tuvixemtuong.net/thienluan.vn (bảng độ sáng chỉ có cho 14 chính
tinh + một số phụ tinh, tứ hóa ghi "sáng nhất: —", tức không có bảng),
và bảng miếu/vượng 7 mức Toàn Thư quyển 2 (xingge.tw). Không nguồn nào
công bố bảng 4×12 khớp 8 ô trên. Nhiều nguồn còn khẳng định tứ hóa là
hóa khí, không phải sao độc lập, nên vốn không có độ sáng riêng —
chữ (M/V/Đ/H) kèm tứ hóa là quy ước riêng của phần mềm tuvivietnam.vn
(có thể là bảng nội bộ của họ, coi tứ hóa như sao trong bảng độ sáng
toàn bộ sao — web cũng ghi độ sáng cho phụ tinh).

## 3. Giả thuyết còn đứng được

Độ sáng tứ hóa phụ thuộc **loại hóa × chi đóng** (bảng riêng của web,
như bảng độ sáng của mọi sao khác trên lá web). 8 ô đã biết không mâu
thuẫn với giả thuyết này, nhưng chưa có cặp quan sát nào cùng hóa +
cùng chi khác sao gốc để loại trừ khả năng còn phụ thuộc sao gốc.
Mức chắc chắn: **trung bình** cho cơ chế hóa×chi; **cao** cho 8 ô đã
quan sát (đọc trực tiếp từ lá web, 2 lá độc lập).

## 4. Đã triển khai (12/12/2026)

- `QuyTacViet.doSongTuHoaDaBiet(hoa, chi)`: đúng 8 ô trên, ô khác
  trả null.
- Engine gắn `TuViSao.doSongTuHoa`: ô đã biết theo web; ô chưa biết
  tạm bằng độ sáng sao gốc (quy tắc cũ), sao phụ không có độ sáng gốc
  thì không hiện chữ — như trước.
- Test ghim: `test/tuvi/tuvi_sao_luu_tu_hoa_2026_test.dart` (4 ô lá
  2026 + 4 ô lá 1991 + bảng đúng 8 ô).

## 5. Giới hạn và việc còn lại

- 40/48 ô chưa biết: ở các ô đó chữ kèm tứ hóa có thể vẫn sai so với
  web (như 5/8 ô quan sát đã sai theo quy tắc cũ).
- Muốn đủ bảng cần đối chiếu thêm lá web có hệ thống: mỗi lá cho 4 ô;
  chọn ngày sinh phủ các can/chi còn thiếu, đọc chữ tứ hóa trên ảnh lá
  web rồi bổ sung vào `doSongTuHoaDaBiet` + test. Ước lượng cần
  ~10–15 lá nữa để phủ gần hết 48 ô (một số ô có thể không xuất hiện
  được do ràng buộc an sao — khi đó ghi rõ ô không tới được).
- Ưu tiên kiểm cặp cùng hóa + cùng chi khác sao gốc để khẳng định cơ
  chế hóa×chi trước khi tin bảng mở rộng.

## 6. Cập nhật 12/12/2026 — bảng đủ 48/48 ô

Đã đối chiếu thêm 12 lá trên tuvivietnam.vn (kế hoạch chọn ít lá phủ
nhiều ô nhất: `doi-chieu-do-sang-tu-hoa-ke-hoach.md`; kết quả nguyên
văn: `doi-chieu-do-sang-tu-hoa-ket-qua-web.md`; phân tích lệch đọc chi
lá 7–12 và lập lại chụp ảnh đối chiếu: `doi-chieu-do-sang-tu-hoa-phan-tich.md`).
Tổng 56 quan sát phủ đủ 48/48 ô, không mâu thuẫn; 7 ô quan sát ≥2 lần
khác sao gốc vẫn cùng chữ → cơ chế hóa × chi khẳng định. Bảng cuối
(Tý…Hợi):

| Hóa | Tý | Sửu | Dần | Mão | Thìn | Tỵ | Ngọ | Mùi | Thân | Dậu | Tuất | Hợi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Lộc | H | Đ | V | B | V | Đ | H | B | Đ | H | V | H |
| Quyền | H | Đ | V | V | B | B | B | V | Đ | H | V | B |
| Khoa | B | Đ | V | V | V | Đ | Đ | V | Đ | H | V | B |
| Kỵ | H | Đ | H | H | Đ | H | H | Đ | H | H | Đ | H |

Đã lấp vào `QuyTacViet.doSongTuHoa` (bỏ cơ chế tạm theo độ sáng sao
gốc), test ghim 48 ô + 12 lá đối chiếu ở
`test/tuvi/do_sang_tu_hoa_48_test.dart`.
