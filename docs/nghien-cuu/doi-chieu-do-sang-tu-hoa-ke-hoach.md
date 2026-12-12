# Kế hoạch đối chiếu độ sáng tứ hóa với tuvivietnam.vn — 12/12/2026

Chủ nhân duyệt làm luôn sáng 12/12/2026. Căn cứ:
`bang-do-sang-tu-hoa.md` (bảng 48 ô = 4 hóa × 12 chi đóng, mới biết
chắc 8 ô, thiếu 40 ô). File này là danh sách đầu vào để phiên chính
chạy trình duyệt lập lá trên tuvivietnam.vn/lasotuvi/ansaotuvi/ và
đọc chữ độ sáng (M/V/Đ/B/H) kèm tứ hóa năm sinh.

## Cách tính danh sách

- Quét bằng engine Tử Vi của app (`TuViEngine.lap`, lối Việt đã khớp
  web) trên lưới 4.320 đầu vào: năm 1984–2023, tháng 1–12, ngày
  4/14/24, giờ 02:00/10:00/18:00, nam, năm xem 2026.
- Cả **48/48 ô đều tới được** trong vùng quét — không ô nào bị ràng
  buộc an sao chặn.
- Chọn tham lam ít lá nhất phủ 40 ô thiếu: **12 lá phủ đủ 40/40 ô**
  (7 lá đầu mỗi lá cho 4 ô mới; các lá sau 3/3/3/2/1 ô mới).
- Giới tính không ảnh hưởng vị trí sao tứ hóa nên dùng nam cho cả 12
  lá; năm xem 2026 cố định (chữ độ sáng đọc ở tứ hóa năm sinh, không
  phụ thuộc năm xem). Giờ sinh tránh biên đổi ngày (không dùng
  23:00–01:00).
- 12 lá đã chạy lại qua engine kiểm chứng từng ô (âm lịch + can năm
  ghi kèm để đối chiếu khi lập web).
- Kiểm cơ chế hóa×chi miễn phí: lá 8 có Kỵ@Dậu sao gốc Liêm Trinh
  (ô đã biết H với Văn Xương) và lá 12 có Khoa@Tỵ sao gốc Vũ Khúc
  (ô đã biết Đ với Văn Khúc) — nếu web cho cùng chữ thì cơ chế
  hóa×chi được khẳng định thêm 2 cặp.

## Bảng 48 ô — đã biết / sẽ quan sát ở lá nào

Ký hiệu: chữ in đậm = đã biết (kèm giá trị), L1…L12 = lá trong danh
sách dưới sẽ quan sát ô đó.

| Hóa | Tý | Sửu | Dần | Mão | Thìn | Tỵ | Ngọ | Mùi | Thân | Dậu | Tuất | Hợi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Lộc | L8 | L1 | L6 | L9 | L10 | L4 | L3 | L5 | **Đ** | L2 | L7 | **H** |
| Quyền | L3 | L4 | L2 | **V** | L8 | L10 | L1 | L11 | **Đ** | L7 | L6 | L5 |
| Khoa | L2 | L8 | L6 | L9 | L1 | **Đ** | **Đ** | L10 | L7 | L4 | L3 | L5 |
| Kỵ | L5 | L2 | L9 | L11 | L6 | L1 | L12 | L7 | **H** | **H** | L4 | L3 |

8 ô đã biết: Lộc Thân (Đ), Lộc Hợi (H), Quyền Mão (V), Quyền Thân
(Đ), Khoa Tỵ (Đ), Khoa Ngọ (Đ), Kỵ Thân (H), Kỵ Dậu (H) — từ lá
12/12/2026 07:15 can Bính và lá mẫu 10/9/1991 02:00 can Tân.

## Danh sách 12 lá cần lập trên web

Tất cả: **nam, năm xem 2026**, ngày giờ sinh dương lịch như cột đầu.
Cột "ô mới" là ô chưa biết dự kiến đọc được; ô ghi "(đã biết)" là ô
kiểm cơ chế, vẫn đọc chữ để đối chiếu.

| Lá | Đầu vào web (nam, năm xem 2026) | Âm lịch / can năm (engine) | Ô dự kiến quan sát |
|---|---|---|---|
| L1 | 04/01/1984 10:00 | 02/12/1983 Quý Hợi | Lộc Phá Quân@Sửu, Quyền Cự Môn@Ngọ, Khoa Thái Âm@Thìn, Kỵ Tham Lang@Tỵ |
| L2 | 14/01/1984 10:00 | 12/12/1983 Quý Hợi | Lộc Phá Quân@Dậu, Quyền Cự Môn@Dần, Khoa Thái Âm@Tý, Kỵ Tham Lang@Sửu |
| L3 | 04/02/1984 02:00 | 03/01/1984 Giáp Tý | Lộc Liêm Trinh@Ngọ, Quyền Phá Quân@Tý, Khoa Vũ Khúc@Tuất, Kỵ Thái Dương@Hợi |
| L4 | 04/02/1984 10:00 | 03/01/1984 Giáp Tý | Lộc Liêm Trinh@Tỵ, Quyền Phá Quân@Sửu, Khoa Vũ Khúc@Dậu, Kỵ Thái Dương@Tuất |
| L5 | 14/03/1984 02:00 | 12/02/1984 Giáp Tý | Lộc Liêm Trinh@Mùi, Quyền Phá Quân@Hợi, Khoa Vũ Khúc@Hợi, Kỵ Thái Dương@Tý |
| L6 | 14/02/1987 18:00 | 17/01/1987 Đinh Mão | Lộc Thái Âm@Dần, Quyền Thiên Đồng@Tuất, Khoa Thiên Cơ@Dần, Kỵ Cự Môn@Thìn |
| L7 | 24/04/1998 18:00 | 28/03/1998 Mậu Dần | Lộc Tham Lang@Tuất, Quyền Thái Âm@Dậu, Khoa Hữu Bật@Thân, Kỵ Thiên Cơ@Mùi |
| L8 | 14/04/1986 18:00 | 06/03/1986 Bính Dần | Lộc Thiên Đồng@Tý, Quyền Thiên Cơ@Thìn, Khoa Văn Xương@Sửu, Kỵ Liêm Trinh@Dậu (đã biết H, kiểm cơ chế) |
| L9 | 24/09/1988 10:00 | 14/08/1988 Mậu Thìn | Lộc Tham Lang@Mão, Quyền Thái Âm@Dần, Khoa Hữu Bật@Mão, Kỵ Thiên Cơ@Dần |
| L10 | 14/05/1992 10:00 | 12/04/1992 Nhâm Thân | Lộc Thiên Lương@Thìn, Quyền Tử Vi@Tỵ, Khoa Tả Phù@Mùi, Kỵ Vũ Khúc@Sửu |
| L11 | 24/01/1985 18:00 | 04/01/1985 Ất Sửu | Lộc Thiên Cơ@Sửu (trùng ô L1, sao khác), Quyền Thiên Lương@Mùi, Khoa Tử Vi@Dần (trùng ô L6, sao khác), Kỵ Thái Âm@Mão |
| L12 | 24/05/1984 02:00 | 24/04/1984 Giáp Tý | Lộc Liêm Trinh@Sửu (trùng ô), Quyền Phá Quân@Tỵ, Khoa Vũ Khúc@Tỵ (đã biết Đ, kiểm cơ chế), Kỵ Thái Dương@Ngọ |

## Hướng dẫn đọc kết quả trên web

1. Lập từng lá đúng đầu vào trên (nam, dương lịch, năm xem 2026).
2. Đọc chữ độ sáng trong ngoặc kèm **tứ hóa năm sinh** (Hóa
   Lộc/Quyền/Khoa/Kỵ không tiền tố "L.") tại đúng cung chi ghi ở cột
   ô dự kiến; ghi nguyên văn chữ (M/V/Đ/B/H) cho từng ô.
3. Nếu vị trí sao tứ hóa trên web khác dự kiến của engine ở bất kỳ
   lá nào: dừng, ghi lại lệch đó trước (đó là lệch an sao, quan trọng
   hơn độ sáng), không tự suy ô.
4. Đọc xong 12 lá: bảng đủ 48/48 ô; bổ sung vào
   `QuyTacViet._doSongTuHoaDaBiet` + test ghim, cập nhật
   `bang-do-sang-tu-hoa.md`. Việc code đó làm sau khi có kết quả web,
   ngoài phạm vi file kế hoạch này.

## Giới hạn

- Dự kiến ô dựa trên engine app đã khớp web ở các lá đối chiếu trước;
  chưa lập web thật nên chưa phải bằng chứng — kết quả web mới là
  chuẩn.
- Chữ độ sáng kèm tứ hóa **lưu** năm xem chưa xét trong kế hoạch này;
  nếu web hiện chữ cho lưu tứ hóa thì ghi thêm làm dữ liệu phụ, không
  trộn vào bảng năm sinh.
