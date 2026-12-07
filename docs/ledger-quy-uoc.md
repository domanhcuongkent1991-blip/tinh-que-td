# Ledger quy ước Tử Vi

Sổ ghi quy ước đã chốt của repo. Mỗi mục ghi rõ: quy ước — lý do — hậu quả.
Bổ sung quy ước mới phải theo đúng khuôn này (lý do + hậu quả bắt buộc).

---

## Q1. Giờ Tý khuya 23:00–23:59 = "ngày Tý mở ngày mới" (nextDay) — MẶC ĐỊNH

- **Quy ước**: người sinh 23:00–23:59 ngày D được dựng lá theo ngày D+1
  (cờ `TuViEngine.lap(..., tyMoNgayMoi: true)` — mặc định; `false` = lối
  nhatnguyet cổ, giữ nguyên ngày).
- **Lý do**: khớp tuvivietnam.vn — nguồn lá số chuẩn của app
  (`nextDay(05/12/2026 23:30)` ra đúng lá `currentDay(06/12/2026 23:30)`,
  đã kiểm chứng trong `test/tuvi/tuvi_trang_test.dart`), và là mặc định
  của `ephemeris_lite`/`ziwei_core`.
- **Hậu quả**: Mệnh/Thân/cục/án sao theo NGÀY MỚI; can-chi trụ ngày/giờ
  (bát tự hiển thị) vẫn theo dương lịch sinh (23:30 ngày 5/12 → Giáp Dần
  / Giáp Tý). Fixture: lá `trang-nam-2026-12-05-2330` và ca
  `ty-khuya-2330` (12ca) đều là lá 28/10; muốn lối cổ dùng flag `false`.

## Q2. Can 12 cung = ngũ hổ độn từ can NĂM sinh (không phải can ngày)

- **Quy ước**: chuỗi can của 12 cung tính từ can năm qua
  `ziwei_core.computePalaceStems(yearGanIndex)`
  (`yin = (yearGan % 5) * 2 + 2` tại Dần, +1 can mỗi cung quanh vòng).
- **Lý do**: app = tuvivietnam.vn = chuẩn này — khớp ảnh 3 lá đối chiếu
  100% (lá 1 khớp hệ Nhâm Tý từ năm Mậu Tý ở 8/8 ô kiểm được; lá 2 khớp
  3/3 ô kèm số tuổi đại vận). Fixture cũ chép sai theo can ngày.
- **Hậu quả**: không sửa engine sang lối can-ngày (chuẩn TVDS VN cổ);
  mọi vector mới phải chép can cung theo hệ can NĂM.

## Q3. Thiên Khôi / Thiên Việt tuổi Canh/Tân: giữ bảng nhatnguyet

- **Quy ước**: tuổi Canh/Tân an Khôi tại Ngọ / Việt tại Dần
  (`thienKhoiViTri[6] = 6`) — bảng nhatnguyet, chuẩn app.
- **Lý do**: nhatnguyet (ca `doc-nhatnguyet`, 19/9/1990 Canh) ghi
  Ngọ/Dần; ảnh tuvivietnam ghi Khôi Dần/Việt Ngọ — khác phái thật.
  Đã quyết giữ bảng app (chỉ khác phái, không phải lỗi).
- **Hậu quả**: test lá tuổi Canh (`tuvi_trang_test.dart`) kỳ vọng
  Khôi Ngọ / Việt Dần, kèm ghi chú "khác phái với ảnh site"; không
  "sửa" app theo ảnh cho cặp tuổi này.

## Q4. Vector 3 lá site: chỉ in sao đậm; bổ sung 12-Thai còn thiếu

- **Quy ước**: `tuvi_trang_3la.json` chỉ chứa sao in đậm trên ảnh
  tuvivietnam; các ô 12-Thai app an chuẩn nhưng ảnh không in đậm
  (Tràng Sinh — lá 1 cung Thân, Quan Đới — lá 2 cung Sửu, Lâm Quan —
  lá 2 cung Dần, Dưỡng — lá 2 cung Tuất) được bổ sung để vector đủ
  2 chiều.
- **Lý do**: ảnh site chỉ in đậm 1 phần sao; test đối chiếu 2 chiều
  ("mọi sao trên lá có trong vector" + "mọi sao trong vector có trên
  lá") cần vector bao trùm output app.
- **Hậu quả**: vector không phải "ảnh chép nguyên văn" — thiếu ô app
  có là sai, thừa ô app không có cũng là sai.

## Q5. Tên chuẩn app cho các sao ảnh chép thiếu dấu

- **Quy ước**: Quan Phủ / Thiên Thương / Phục Binh / Hỷ Thần dùng tên
  chuẩn của app trong fixture (ảnh site chép thiếu dấu: "Quan Phù",
  "Thiên Thượng", "Phục Bình", "Hi Thần").
- **Lý do**: kiểm chứng bằng chuỗi 12 sao Bác Thập/Tuế Kiện khép kín
  trên từng lá: ô L1 Ngọ và L3 Mùi là 官府 Quan Phủ (boshi12 — chuỗi
  Bác Sỹ→Thân, Lực Sĩ→Dậu, Thanh Long→Tuất, Tiểu Hao→Hợi, Tướng
  Quân→Tý, Tấu Thư→Sửu, Phi Liêm→Dần, Hỷ Thần→Mão, Bệnh Phù→Thìn,
  Đại Hao→Tỵ, Phục Binh→Ngọ, Quan Phủ→Mùi đối với lá 3), còn Quan Phù
  (官符, suijian12 = chi năm + 4) đã đúng chỗ khác; bảng chỉ có 1 sao
  mỗi vòng → ảnh ghi "Quan Phù" tại 2 ô đó là chép thiếu dấu.
- **Hậu quả**: không đổi tên engine theo ảnh; khi thêm lá mới mà ảnh
  ghi "Quan Phù"/"Thiên Thượng"/"Phục Bình"/"Hi Thần" thì ghi vào
  vector theo tên chuẩn app (kiểm chuỗi vòng 12 nếu nghi).

---
## Q6. Lưu Hà can Canh: app theo nhatnguyet/Tân Biên (Thân), site an Thìn

- **Quy ước**: Lưu Hà theo bảng nhatnguyet `LUU_HA_VI_TRI` (Tân Biên
  8.31–8.33): can Canh → Thân. tuvivietnam.vn lá B5 (Canh Tý) an Thìn.
- **Lý do**: lá B4 (Quý) hai nguồn cùng an Dần; lá B5 (Canh) là bằng chứng
  phủ nhánh đầu tiên tách hai dị bản — app giữ nguồn vector chính
  (nhatnguyet 0.4.0, `tu_vi_sao_phu_them.py`), không đổi theo site.
- **Hậu quả**: nếu thêm lá can Canh mới mà site vẫn an Thìn thì ghi nhận
  lệch, không sửa app.

## Q7. Thiên Trù can Quý: hợp nhất theo nhatnguyet/Tân Biên (Tuất)

- **Quy ước**: `QuyTacViet.thienTruViTri` (can Quý → Tuất) ghi đè
  `tianchu` của ziwei_core (an Hợi theo "sách Trung Hoa").
- **Lý do**: nhatnguyet 0.4.0 là nguồn vector chính (14/14 ca khớp engine);
  lá B4 (Quý Mão) tách dị bản: nhatnguyet an Tuất, ziwei_core an Hợi,
  ảnh site không an Thiên Trù ở cả hai cung (site thiếu sao phụ này).
- **Hậu quả**: sửa phải qua lớp phủ QuyTacViet, không sửa bảng rule
  generated của ziwei_core; khi nâng cấp ziwei_core cần giữ lớp phủ.

---

Chốt ngày 2026-12-07 — đối chiếu 3 lá tuvivietnam.vn + 12 ca nhatnguyet.
Kiểm chứng cuối: `flutter test` 269/269, `flutter analyze` sạch (2026-12-07).
