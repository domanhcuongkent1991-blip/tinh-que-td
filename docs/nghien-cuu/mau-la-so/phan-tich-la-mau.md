# Phân tích lá số mẫu tuvivietnam.vn để học theo (09/12/2026)

Ảnh mẫu: `~/workspace/user/files/1000101448_1_5pna.jpg` (lá
10/9/1991 02:00, năm xem 2026). Ảnh app mới:
`~/workspace/user/files/1000101523_0_aoeq.jpg`. Ảnh mẫu vẽ lại học
theo mẫu, giữ nền vàng nhạt + âm dương chìm đã duyệt:
`mau-la-so-4.png` (script `ve_mau_4.py`). Chưa sửa code app.

Nguyên tắc rút ra từ skill uxui_pro_max áp vào lá số: một hệ token
màu/cỡ chữ cố định cho mọi ô (không co theo số sao), phân tầng thị
giác rõ (chính tinh > tên cung > sao phụ > đầu/chân ô), màu mang
nghĩa nhất quán toàn lá chứ không trang trí từng ô.

## 1. Bố cục tổng thể

- Lưới 4×4, ô giữa gộp 2×2. Viền ô mỏng, đen/nâu sẫm, đều nhau;
  mọi ô cung **cùng một nền**, không tô riêng Mệnh/Thân, không viền
  nổi bật cho đại vận hiện tại.
- Thân cư ghi ngay trong tên cung: `PHÚC <THÂN>` cùng hàng đầu ô,
  không huy hiệu riêng. App hiện tại **thiếu hẳn dấu Thân** trên lá
  (ô Phúc Đức không có nhãn Thân) — điểm phải sửa.
- Đại vận hiện tại ở lá mẫu không đánh dấu màu; chỉ đọc tuổi ở góc
  phải đầu ô. App viền cam ô Tử Tức + tô hồng Mệnh/xanh Phúc: nổi
  hơn mẫu, nhưng phá hệ màu ngũ hành của sao (nền hồng làm sao đỏ
  khó đọc). Mẫu 4 bỏ tô nền/viền để học đúng mẫu; nếu muốn giữ dấu
  đại vận thì chỉ viền mỏng, không đổi nền.

## 2. Đầu ô và chân ô

| Phần | Lá mẫu | App hiện tại |
|---|---|---|
| Can.chi | Góc trái, chữ nhỏ đậm, đỏ sẫm/cam | Tương tự, hơi to |
| Tên cung | Giữa, in hoa, đậm đen, cỡ vừa | Đậm đen nhưng to hơn, chen can.chi ở ô tên dài |
| Tuổi đại vận | Góc phải, nhỏ, thường | Tương tự |
| Chân ô trái | Một chi (xem lưu ý dưới) | Chi của cung |
| Chân ô giữa | Vòng Trường Sinh, đậm đen | Đậm, tương tự |
| Chân ô phải | `Tháng N` tiểu vận, nhỏ thường | Có, tương tự |
| Tuần/Triệt | Nhãn đen nhỏ, chữ trắng, **giữa ô, ngay dưới Trường Sinh, cưỡi viền đáy** | Viên đen to hơn, nằm trong ô phía trên chân ô |

Lưu ý chi ở chân ô lá mẫu **không phải chi cung**: Tử Tức (Q.Tỵ)
ghi Hợi, Phu Thê (G.Ngọ) ghi Tị, Huynh Đệ (Ấ.Mùi) ghi Sửu, Mệnh
(B.Thân) ghi Dần… App ghi chi cung (Tỵ/Ngọ/Mùi/Thân). Chưa rõ chi
này là chi gì (khởi tiểu hạn/đại hạn?) — **không chép theo khi chưa
xác minh**, mẫu 4 tạm giữ chi như lá mẫu để đối chiếu, khi code
phải chốt nghĩa trước.

## 3. Cỡ chữ: sao nào to, sao nào bé

Một cỡ cố định từng tầng cho **mọi ô**, không co theo số sao:

| Tầng | Lá mẫu (tỉ lệ) | Mẫu 4 (canvas 1080px) | App hiện tại |
|---|---|---|---|
| Chính tinh | To nhất ô, đậm, căn giữa | 29 đậm | To, đậm, nhưng **tất cả đỏ** |
| Tên cung | Vừa, đậm, in hoa | 22 đậm | To hơn mẫu |
| Sao phụ/tạp/vòng/lưu | Một cỡ đều mọi ô, hàng sát nhau | 21, hàng 24px | Đều cỡ nhưng nhỏ hơn chính tinh nhiều, hàng thưa hơn |
| Can.chi/tuổi/chân ô | Nhỏ nhất, can.chi + Trường Sinh đậm | 19–20 | Nhỏ, tương tự |
| Nhãn Tuần/Triệt | Rất nhỏ, đậm trắng trên đen | 18 đậm | To hơn mẫu |

Đậm/nhạt trong sao phụ: **tứ hóa, lục cát và sao trọng yếu in đậm**
(Văn Khúc, Hóa Khoa, Hóa Lộc, Hóa Quyền, Hồng Loan, Thiên Không,
Thiên Khôi, Thiên Hỷ, Hữu Bật, Thiên Việt, Lộc Tồn, Tả Phù, Thiên
Hình, Địa Kiếp, Linh Tinh, Hỏa Tinh); tạp diệu/vòng sao chữ thường.
App hiện tại sao phụ gần như cùng độ đậm, không phân tầng này.

## 4. Màu sao: theo ngũ hành, không theo loại sao

Đây là khác biệt lớn nhất. Lá mẫu tô màu từng sao theo ngũ hành
của sao, nhất quán toàn lá; app tô theo loại (chính tinh đỏ, phụ
xanh lá, tạp đen, lưu xám nghiêng) nên mất thông tin hành.

| Ngũ hành | Màu lá mẫu | Mã dùng ở mẫu 4 | Ví dụ trên lá |
|---|---|---|---|
| Mộc | Xanh lá | `#15803D` | Thiên Cơ, Thiên Lương, Tham Lang, Hóa Lộc, Hóa Quyền, Hóa Khoa, Tướng Quân, Tang Môn |
| Hỏa | Đỏ | `#C81E1E` | Thái Dương, Liêm Trinh, Thiên Việt, Thái Tuế, Hỏa Tinh, Linh Tinh, Địa Không, Địa Kiếp, Kiếp Sát |
| Thổ | Vàng cam | `#C26900` | Thiên Phủ, Tử Vi, Quốc Ấn, Thiên Phúc, Thiên Thọ, Cô Thần, Lộc Tồn, Tả Phù |
| Kim | Xám | `#6B7280` | Vũ Khúc, Thất Sát, Đà La, Thai Phụ, Hoa Cái, Bạch Hổ |
| Thủy | Đen | `#111827` | Thiên Đồng, Thái Âm, Cự Môn, Thiên Tướng, Phá Quân, Văn Khúc, Hồng Loan |

- Chính tinh cũng theo hành: Thiên Phủ/Tử Vi cam, Thiên Cơ/Lương
  xanh lá, Thái Dương/Liêm Trinh đỏ, Vũ Khúc/Thất Sát xám, còn lại
  đen. App cho mọi chính tinh đỏ — sai hệ mẫu.
- Đắc/hãm `(Đ)/(H)/(M)/(B)/(V)` đi kèm tên sao, cùng màu sao,
  không đổi màu riêng. Tứ hóa ghi như sao riêng (Hóa Lộc, Hóa
  Quyền, Hóa Khoa, Hóa Kỵ) trong cột phụ, đậm, màu hành; app ghi
  tắt `[L]/[Q]/[Kỵ]` cạnh chính tinh — khó đọc hơn mẫu.
- Sao lưu: tiền tố `L.`, **xám nhạt, chữ thường, không nghiêng**,
  cùng cỡ sao phụ, xếp tiếp trong 2 cột. App xám nghiêng.
- Vòng sao (Thái Tuế, Bác Sỹ, Trường Sinh…) trộn trong cột theo vị
  trí an sao, màu hành như sao khác; riêng tên vòng Trường Sinh ở
  chân ô đậm đen. App tô tím riêng cho vòng sao — mẫu không có tím.
- Nền lá mẫu trắng ngà/xám xanh rất nhạt, viền đen mỏng. Mẫu 4 giữ
  nền vàng nhạt `#FEF8DC` + ô giữa `#FFFBE8` đã duyệt; màu Thổ cam
  phải sẫm (`#C26900`) mới đủ tương phản trên nền vàng.

## 5. Hai cột sao và khoảng cách

- Lá mẫu: cột trái căn trái sát lề trái, **cột phải cũng căn trái
  tại một x cố định** (khoảng 52–55% bề ngang ô), chừa rãnh trống
  giữa hai cột; hàng cao đều, sát nhau; sao dồn từ trên xuống, ô
  ít sao để trống nửa dưới.
- App: cột phải **căn phải** sát lề phải nên mép trái cột phải
  răng cưa, tên dài chạm cột trái (Hóa Quyền–Đà La); hàng thưa hơn.
- Đệm ô mẫu rất nhỏ (khoảng 4–6px trên ảnh 1080). Mẫu 4: đệm 6px,
  cột phải bắt đầu ở giữa ô +2px, hàng 24px, chữ phụ 21px — tên
  dài nhất (Thiên Khốc (H), Kình Dương (Đ)) vừa ô, không tràn.

## 6. Ô giữa

- Lá mẫu: nhãn đen đậm căn trái (Năm/Tháng/Ngày/Giờ/Năm xem/Âm
  Dương/Mệnh/Cục/Chủ Mệnh/Chủ Thân), giá trị **xanh dương** ở cột
  riêng; tiêu đề xanh; 3 dòng kết luận xanh đậm (Âm Dương nghịch
  lý, Cục sinh Mệnh, Thân cư Phúc Đức); có đường tam phương mảnh
  và dấu triện — phần trang trí này không cần học.
- App: căn giữa toàn bộ, chữ đen, tiêu đề đỏ, kết luận xanh giữa.
  Mẫu 4 học mẫu: nhãn/giá trị hai cột căn trái, giá trị + kết luận
  xanh dương, giữ âm dương chìm sau chữ theo duyệt.

## 7. Điểm khác app hiện tại cần sửa khi code (chờ duyệt mẫu 4)

1. Màu sao theo ngũ hành từng sao (bảng mục 4), bỏ hệ màu theo
   loại và màu tím vòng sao; sao lưu xám nhạt không nghiêng.
2. Cột phải căn trái tại x cố định; hàng sao sát hơn.
3. Thêm dấu `<THÂN>` vào tên cung Thân cư; bỏ tô nền Mệnh/Phúc
   (hoặc giữ rất nhạt nếu chủ nhân muốn), cân nhắc bỏ viền cam
   đại vận.
4. Tứ hóa hiện như sao riêng đậm trong cột phụ thay `[L]/[Q]/[Kỵ]`.
5. Sao phụ trọng yếu/tứ hóa in đậm, tạp diệu thường.
6. Tuần/Triệt nhãn đen nhỏ dưới Trường Sinh, cưỡi viền đáy.
7. Ô giữa nhãn/giá trị hai cột, giá trị xanh dương.
8. Chốt nghĩa chi chân ô lá mẫu trước khi chép; chưa rõ thì giữ
   chi cung như app và ghi rõ khác mẫu.

Chưa kiểm: mã màu ngũ hành từng sao ngoài lá 10/9/1991 cần bảng
hành đầy đủ của mọi sao khi code (mẫu 4 mới gán cho sao trên lá
này, quan sát từ ảnh); chi chân ô lá mẫu chưa xác minh nghĩa.
