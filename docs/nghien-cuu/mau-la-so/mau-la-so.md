# Mẫu lá số Tử Vi để duyệt trước khi code (09/12/2026)

Ảnh mẫu: `mau-la-so-1.png` (1080×1400, dữ liệu lá 10/9/1991 02:00,
năm xem 2026 như ảnh gốc). Script vẽ: `ve_mau.py`. Chưa sửa code app.

## Vì sao app hiện tại xấu (đối chiếu 2 ảnh gốc)

1. **Chữ sao to nhỏ không đều:** app co cỡ chữ theo số sao từng ô
   (ô Mệnh chữ bé xíu, ô Huynh Đệ chữ to) → mỗi ô một cỡ, nhìn lủng
   củng. Lá mẫu giữ **một cỡ cố định cho mọi sao phụ** ở mọi ô.
2. **Hai cột dính nhau:** app xếp 2 cột sát nhau không khoảng hở giữa
   (vd "Thiên ThọThiên Phúc", "Kinh DươngĐịa Không"). Lá mẫu cột trái
   căn trái, cột phải căn phải, chừa rãnh trống ở giữa.
3. **Màu loạn:** app trộn đỏ/xanh/tím/xám không hệ thống rõ. Lá mẫu
   màu theo ngũ hành của sao, nhất quán toàn lá.
4. **Đầu ô:** app tên cung to đè can.chi. Lá mẫu một hàng: can.chi
   trái (đỏ, nhỏ), tên cung giữa, tuổi đại vận phải — cùng một cỡ.
5. **Chân ô:** app chỉ chi + Trường Sinh + Tuần/Triệt dính nhau, thiếu
   tháng tiểu vận. Lá mẫu: chi trái, vòng Trường Sinh giữa (đậm),
   Tháng phải; Tuần/Triệt nhãn đen ở biên dưới ô.
6. **Ô giữa trống:** app dồn thông tin lên góc trái, nửa dưới trống.
   Lá mẫu căn giữa, đủ họ tên/năm/tháng/ngày/giờ/năm xem/Âm Dương/
   Mệnh/Cục/Chủ Mệnh/Chủ Thân + 3 dòng kết luận xanh.
7. **Chính tinh:** app có ô chính tinh bé hơn ô khác. Lá mẫu chính
   tinh giữa ô, một cỡ, đậm, màu nổi bật.

## Quy cách mẫu (áp khi code, quy đổi theo bề ngang màn hình)

- Font hẹp (condensed) để tên sao dài vừa nửa ô; **cỡ cố định từng
  tầng, không co theo số sao**: can.chi/tuổi/chân ô 22, tên cung 26
  đậm, chính tinh 30 đậm, sao phụ/lưu 24 (trên canvas 1080px;
  điện thoại 360dp chia 3: khoảng 7.3/8.7/10/8sp — nhỏ nhưng đều,
  phóng to xem chi tiết như hiện tại).
- Ô cung: đệm 8px; đầu ô 1 hàng; chính tinh căn giữa; sao phụ 2 cột
  trái căn trái/phải căn phải, hàng cao cố định 26px; sao lưu xám
  tiền tố `L.` cùng cỡ sao phụ, xếp tiếp 2 cột.
- Màu: chính tinh đỏ đậm; sao phụ theo ngũ hành (mẫu minh họa
  xanh lá/đen/đỏ hãm); sao lưu xám; Mệnh nền hồng nhạt, Thân nền
  xanh nhạt, đại vận hiện tại viền cam.
- Chân ô cố định đáy: chi | Trường Sinh đậm | Tháng; Tuần/Triệt
  nhãn đen chữ trắng ngay trên chân ô, giữa ô.
- Ô giữa 2×2 căn giữa toàn bộ thông tin + kết luận.
- Tháng tiểu vận trong mẫu lấy theo lá mẫu tuvivietnam.vn; công
  thức khởi tiểu vận còn tranh cãi — khi code cần chốt công thức
  hoặc bỏ cột Tháng, chờ duyệt.

## Khác app hiện tại

Chữ đều cỡ mọi ô, 2 cột có rãnh giữa, đầu/chân ô một hàng rõ,
ô giữa đầy và căn giữa, màu có hệ thống. Đánh đổi: ô nhiều sao
(Mệnh) chữ phụ vẫn nhỏ như lá mẫu — đó là bản chất lá số giấy,
đọc chi tiết bằng phóng to/bấm cung.

## Bản 2 (09/12/2026)

`mau-la-so-2.png`: nền vàng giấy ấm toàn lá (Mệnh hồng vàng,
Phúc Đức vàng xanh nhạt), hình âm dương chìm mờ ở ô giữa sau chữ.
Giữ nguyên bố cục/cỡ chữ cố định của bản 1.

## Bản 3 (09/12/2026)

`mau-la-so-3.png`: nền vàng nhạt giấy cho dễ nhìn (nền chính
#FEF8DC, ô giữa #FFFBE8), âm dương chìm ở ô giữa mờ hơn, giữ
nguyên bố cục/cỡ chữ cố định. Mệnh hồng nhạt, Phúc Đức vàng
xanh nhạt vẫn phân biệt được trên nền nhạt.
