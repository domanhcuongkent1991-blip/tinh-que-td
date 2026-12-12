# Nghiên cứu độ dễ nhìn giao diện Tinh Quẻ + chuẩn bị vẽ mẫu

Ngày: 12/12/2026. Phạm vi: chỉ đọc, không sửa code app. Đối chiếu: ảnh chụp thật
của chủ nhân (màn Lịch: tiêu đề "Tháng 12 năm 20…" bị cắt năm; thẻ ngày chọn
dưới lịch thừa/lặp thẻ Hôm nay; chú thích nhỏ hoa thường lẫn lộn; nhiều viên
thuốc nhãn), skill `tinh-que-giay-do` + `uxui-pro-max`, theme
`lib/core/theme/app_theme.dart`, mẫu duyệt phong cách A
`docs/nghien-cuu/giao-dien-moi/` (lịch ngày + kinh dịch), code màn Lịch
(`lich_thang_page.dart`, `lich_chi_tiet_page.dart`, `chip_danh_gia.dart`) và
module Kinh Dịch (`home_page.dart`, `gieo_page.dart`, `ket_qua_page.dart`).

> **Lưu ý trạng thái code:** đội widget v2-08 đang sửa file chưa commit.
> Cây làm việc hiện tại ĐÃ có sửa cho 2 lỗi trong ảnh chụp (tiêu đề tháng
> bọc `FittedBox` co chữ + thanh tháng 2 hàng; thẻ dính dưới chỉ hiện khi
> chọn ngày khác hôm nay và rút còn 1 dòng). Nghiên cứu này đánh giá cả
> phần sửa dở đó: đúng hướng, nhưng còn điểm yếu nêu ở mục 1.1–1.2. Số
> dòng/cỡ chữ trích dưới đây là của cây làm việc lúc đọc, có thể trôi.

## 0. Tóm tắt kết luận

1. **Màu giấy dó không phải vấn đề chính.** Mọi cặp chữ/nền đang dùng đều
   đạt AA (đo lại ở mục 3), trừ vàng nghệ làm chữ (đã cấm và code hiện tại
   tuân thủ) và viền thẻ quá nhạt khiến thẻ "tan" vào nền.
2. **Vấn đề chính là cỡ chữ nhỏ + mật độ.** Theme kế thừa thang Material 3
   mặc định mà không chốt cỡ riêng: nội dung chính `bodyMedium` 14sp, thông
   tin thật (can chi, giờ tốt, mô tả module, thời điểm gieo) lại nằm ở
   `bodySmall` **12sp**, chú thích 12sp, số âm trong ô 11sp, dấu ●/○ 8sp,
   ★ 9sp. Với tiếng Việt dấu chồng (ế, ộ, ữ) và người dùng lớn tuổi, 12sp
   là mức "đọc được khi dí mắt", không phải "dễ nhìn".
3. **Phân cấp yếu vì quá nhiều cỡ gần nhau:** 22 / 16 / 14 / 13 / 12 / 11sp
   cùng xuất hiện trên một màn; tiêu đề mục (16 serif) chỉ hơn nội dung
   (14 sans) 2sp nên mắt không quét được cấu trúc.
4. **Viên thuốc (chip/pill) dùng quá tay:** chip hoàng/hắc + chip đánh giá
   + 6 chip giờ tốt + chip theme — hình viên thuốc gợi ý "bấm được" nhưng
   không chip nào bấm được, cao chỉ ~24–28dp. Chúng ăn diện tích và tạo
   nhiễu thị giác ngang hàng với nội dung chính.
5. Đề xuất: chốt thang chữ riêng trong theme (nội dung 16, phụ 14, chú
   thích tối thiểu 13, không chữ có nghĩa nào dưới 12), gộp chip thành
   dòng chữ có ký hiệu, tăng khoảng trắng dọc, và vẽ mẫu theo bố cục chi
   tiết ở mục 6–7 trước khi code.

## 1. Vấn đề xếp hạng

### P0 — Chặn trải nghiệm / sai thông tin nhìn thấy

**1.1. Tiêu đề tháng bị cắt năm ("Tháng 12 năm 20…").**
Nguyên nhân gốc: một hàng chứa nút ‹ + tiêu đề `titleLarge` 22sp + nút › +
2 nút phụ ("Hôm nay", "Đổi âm ↔ dương") nên tiêu đề bị bóp. Sửa dở hiện tại
(2 hàng + `FittedBox(scaleDown)`) hết cắt, nhưng `FittedBox` co chữ lặng lẽ:
ở 320dp + cỡ chữ hệ thống 1,3×, tiêu đề hiệu dụng bị kéo xuống dưới cỡ
người dùng đã chọn trong cài đặt máy — người chọn chữ to vì mắt kém lại
nhận chữ nhỏ đúng ở tiêu đề quan trọng nhất màn. Cách đúng: rút ngắn chuỗi
("Tháng 12 · 2026") và/hoặc giảm cỡ tiêu đề tháng xuống 20sp để vừa thật,
không co giả. Xem bố cục mục 6.

**1.2. Thẻ ngày chọn dưới lịch lặp thẻ Hôm nay.**
Đã sửa dở đúng hướng (chỉ hiện khi chọn ngày khác hôm nay, 1 dòng + nút
Xem chi tiết). Còn yếu: dòng tóm tắt `titleMedium` 16sp `maxLines: 1` +
ellipsis — ở 320dp/1,3× tên lễ dài sẽ bị cắt "…" đúng lỗi 1.1; nút
"Xem chi tiết" chiếm ~130dp ngang. Đề xuất: cho tối đa 2 dòng, nút thu
thành "Chi tiết ›" hoặc xuống hàng khi chữ hệ thống ≥1,3×.

### P1 — Khó đọc / khó quét

**1.3. Chữ thông tin thật ở 12sp (`bodySmall`).** Can chi + giờ tốt trong
thẻ Hôm nay, mô tả "Rút bài, đọc nghĩa" / "Lập lá số 12 cung", dòng thời
điểm gieo, lý do đánh giá phụ — đều 12sp màu chữ phụ. Đây là nội dung
người dùng mở app để đọc, không phải chú thích. Chuẩn uxui-pro-max: chữ
nền 16, không body <12; app lịch vạn niên cho người lớn tuổi nên nền 16,
phụ 14.

**1.4. Chú thích dưới lưới: 12sp, 3 loại thông tin dồn 1 đoạn, hoa thường
lẫn lộn.** "● hoàng đạo · ○ hắc đạo · ★ ngày lễ. Hoàng/hắc đạo tính theo
tháng âm; lịch đổi ngày lúc 0:00. Năm 1900–2100, giờ Việt Nam (UTC+7)."
Câu 1 thường, câu 2 hoa đầu câu, trộn chú giải ký hiệu + quy ước tính +
phạm vi dữ liệu. Người dùng phải đọc hết mới biết phần nào cần. Tách:
dòng chú giải ký hiệu riêng (13sp, hoa đầu dòng thống nhất), quy ước/
phạm vi gộp 1 dòng phụ hoặc chuyển vào Chi tiết ngày/Cài đặt.

**1.5. Eyebrow viết hoa toàn bộ tiếng Việt.** "HÔM NAY — THỨ BẢY 12/12/2026",
"THỨ BẢY · 12 THÁNG 12 NĂM 2026", "GIEO QUẺ" (letterSpacing 2). Chữ hoa
tiếng Việt mất hình dáng từ, dấu chồng trên chữ hoa khó phân biệt
(Ấ/Ầ/Ẩ), đọc chậm hơn chữ thường rõ rệt. Mẫu A cũng dùng eyebrow hoa —
đây là điểm mẫu duyệt cần sửa khi vẽ mẫu mới, không chép nguyên. Thay
bằng chữ thường đậm 13–14sp, hoặc hoa chỉ 2–3 chữ đầu ("Hôm nay · Thứ bảy
12/12/2026").

**1.6. Viên thuốc nhãn tràn lan, trông bấm được mà không bấm được.**
Thẻ Hôm nay: 2 chip (hoàng/hắc + đánh giá) — hai chip này nói gần như
cùng một ý (hoàng đạo ≈ tốt) nên vừa thừa vừa chiếm 1 hàng riêng. Chi
tiết ngày: 2 chip + 6 chip giờ. Chip cao ~24dp (padding dọc 4 + chữ 13),
viền 1,2 màu đậm — thị giác nặng hơn cả tiêu đề mục. Giữ viên thuốc chỉ
cho thứ thật sự là "nhãn trạng thái" (tối đa 1 hàng/màn) hoặc thứ bấm
được; còn lại thành dòng chữ "● Hoàng đạo · Thanh Long — ngày tốt".

**1.7. Dấu trong ô lịch quá nhỏ để mang nghĩa.** ●/○ 8sp, ★ 9sp trong ô
cao 54dp: ở điện thoại thật dấu hoàng/hắc gần như chấm bụi, phân biệt
● với ○ ở 8sp rất khó — mà đây là thông tin quét nhanh cả tháng. Tăng
dấu lên 10sp, số âm 11→12sp (xem ngân sách ô ở mục 5).

**1.8. Phân cấp tiêu đề/nội dung/chú thích chênh quá ít.** `titleLarge`
22 serif dùng cho cả 3 vai (thẻ Hôm nay, thanh tháng, tháng âm chi tiết);
`titleMedium` 16 serif cho mục; body 14; small 12. Tỉ lệ mục:nội dung =
16:14 ≈ 1,14 — dưới ngưỡng quét mắt (~1,25). Serif ở 16sp cho tiêu đề mục
nhỏ cũng kém rõ hơn sans đậm cùng cỡ.

### P2 — Tinh chỉnh

**1.9. Thẻ tan vào nền.** Thẻ `#FBF6E9` trên nền `#F3E9D2` chỉ chênh
1,12:1; viền `#D8C49A` trên nền 1,42:1 — ngoài trời sáng, ranh giới thẻ
gần như biến mất, bố cục trông phẳng và "trôi". Đậm viền lên
`#C9AE7E` (1,77:1 trên nền) hoặc thêm bóng rất nhẹ; ô ngày chọn
`#EFE0BE` trên nền 1,08:1 + viền vàng nghệ 1,2 — trạng thái chọn yếu,
đổi viền ô chọn sang nâu mực/đỏ son 1,5dp.

**1.10. Ngày ngoài tháng không mờ đi.** Số dương ngoài tháng dùng chữ phụ
`#6B5636`, nhưng số âm mọi ô cũng chữ phụ — hai lớp thông tin khác vai
trùng màu, lưới trông đồng đều, khó thấy ranh giới tháng. Ngoài tháng:
giảm thêm độ đậm bằng màu riêng đạt ≥3:1 cho số lớn (vd `#8A7550` đo lại
trước khi chốt) + bỏ dấu ●/○/★ ở ô ngoài tháng.

**1.11. Khoảng cách dọc trong thẻ quá sát.** Thẻ Hôm nay padding 12 (nơi
khác 16), các dòng cách nhau 2–4dp — dấu tiếng Việt dòng dưới chạm dấu
dòng trên. Chuẩn: padding thẻ 16, dòng chính cách nhau ≥6dp, mục cách
nhau 20–24dp (hiện 16).

**1.12. Đỏ son dùng cho cả tiêu đề lẫn hành động.** Tên quẻ
`headlineMedium` đỏ son, "GIEO QUẺ" đỏ son, số âm to đỏ son, nút chính đỏ
son, ngày lễ/CN đỏ son, mức Xấu đỏ son. Đỏ mất vai "hành động/cảnh báo".
Tên quẻ + Gieo quẻ về nâu mực; đỏ giữ cho nút chính, số ngày âm (dấu ấn
mẫu A), lễ/CN, xấu.

**1.13. Vùng chạm:** ô lịch ở 320dp rộng (320−32)/7 ≈ **41dp < 44dp**
(cao 54 đạt); icon info quy ước ở Kết quả gieo là icon 16dp trong
`Tooltip` — vùng chạm thực tế ~16dp, vi phạm nặng nhất app; chip không
bấm được nhưng trông như nút (1.6). Nút theme đã chốt min-height 44 —
tốt, giữ.

## 2. Hiện trạng theme (đối chiếu code)

`lib/core/theme/app_theme.dart` — điểm mạnh: token tập trung
`GiayDoColors`, cấm hardcode hex (tuân thủ tốt ngoài Tử Vi/Kỳ Môn có bảng
màu riêng), Noto Serif/Sans đã bundle thật (skill ghi "chưa có file Noto"
đã cũ), nút min 44dp, bo góc thẻ 16 thống nhất, ép sáng.

Điểm yếu gốc của nhiều lỗi trên: **`_textTheme()` không chốt cỡ chữ nào**
— kế thừa nguyên thang Material 3 (titleLarge 22, titleMedium 16,
bodyLarge 16, bodyMedium 14, bodySmall 12, labelSmall 11) và chỉ đổi
font/màu. Mọi màn tự vá bằng `fontSize:` rời (toàn app: 13×9 chỗ, 12×8,
11×4, 8/9 mỗi 1) nên không có thang chung để kiểm. `bodySmall`/`labelSmall`
bị ép màu chữ phụ trong theme — dùng chúng cho nội dung thật là tự làm
mờ nội dung. Chip theme 13sp, nav label 12sp (có logic co nhãn ở
`main_shell.dart`, sàn 8,5sp — ở 320dp/1,3× nhãn hiệu dụng ≈13sp, chấp
nhận được nhưng sàn 8,5 quá thấp nếu sau này thêm tab).

## 3. Tương phản giấy dó (đo lại độc lập, WCAG)

| Cặp chữ / nền | Tỉ lệ | Kết luận |
|---|---|---|
| Nâu mực `#3B2A1A` / nền `#F3E9D2` | 11,36:1 | AAA |
| Nâu mực / thẻ `#FBF6E9` | 12,70:1 | AAA |
| Nâu mực / ô chọn `#EFE0BE` | 10,49:1 | AAA |
| Chữ phụ `#6B5636` / nền | 5,78:1 | AA chữ nhỏ |
| Chữ phụ / thẻ | 6,47:1 | AA |
| Chữ phụ / ô chọn | 5,34:1 | AA |
| Đỏ son `#B33A2B` / nền | 4,89:1 | AA, sát ngưỡng |
| Đỏ son / thẻ | 5,47:1 | AA |
| Đỏ son / ô chọn | **4,52:1** | AA vừa khít — số CN/lễ trong ô đang chọn là ca xấu nhất |
| Trắng / đỏ son (nút chính) | 5,90:1 | AA |
| Xanh tốt `#256B4C` / nền · thẻ · ô chọn | 5,29 · 5,92 · 4,89:1 | AA |
| Trắng / xanh tốt | 6,39:1 | AA |
| Vàng nghệ `#C08A2D` / nền · thẻ | 2,52 · 2,81:1 | **Cấm làm chữ** (code hiện tuân thủ: chỉ viền ô chọn + gạch trang trí) |
| Viền thẻ `#D8C49A` / nền | 1,42:1 | Quá nhạt (mục 1.9) |
| Thẻ / nền (chênh mặt) | 1,12:1 | Thẻ tan vào nền |

Số đo khớp ghi chú trong theme/skill. Đề xuất màu bổ sung (đo sẵn):
chữ phụ đậm cho chú thích nhỏ `#5D4A2E` = 7,00:1 trên nền, 7,83:1 trên
thẻ, 6,47:1 trên ô chọn; nếu cần chữ "vàng" cho eyebrow thì vàng đậm
`#7A5A1F` = 5,26:1 trên nền, 5,88:1 trên thẻ (đạt AA, vẫn giữ cảm giác
vàng nghệ); viền thẻ `#C9AE7E` = 1,77:1 trên nền.

## 4. Mật độ thông tin

**Màn Lịch (tháng):** AppBar (tiêu đề + 3 icon) → thẻ Hôm nay 7 lớp
(eyebrow, tiêu đề âm, can chi, giờ tốt, 2 chip, số 40) → thanh tháng 2
hàng (‹ tiêu đề › / Hôm nay + Đổi âm↔dương) → hàng thứ → lưới 42 ô × 3
dòng → đoạn chú thích 3 câu → (thẻ dính) → nav 5 mục. Vấn đề không phải
số lượng mà là **mọi lớp cùng trọng lượng thị giác**: 2 nút phụ dưới
thanh tháng tốn nguyên 1 hàng 44dp cho hành động ít dùng; chú thích 3 câu
nằm ngay dưới lưới cạnh tranh với lưới. Gọn được ~90–110dp chiều cao
(2 nút phụ nhập vào hàng thanh tháng dạng icon/nút gọn; chú thích rút 1
dòng) để lưới tháng 6 tuần + thẻ Hôm nay cùng thấy trên màn 700dp.

**Kinh Dịch:** Trang chủ module nhẹ (hộp Gieo quẻ + 2 card + quẻ gần
nhất) — mật độ ổn, chỉ lỗi chữ nhỏ/viết hoa/đỏ. Màn Kết quả gieo là màn
dày nhất module: dòng thời điểm 12sp + tên quẻ + tên Hán + 2 cột hào +
thoán từ + lời hào động + 2 nút chi tiết + tượng + luận giải AI + nút —
nhưng thứ tự ưu tiên đã đúng (đọc chính lên đầu). Thiếu là phân cấp:
tiêu đề mục 16 serif đỏ/nâu lẫn nhau, đoạn văn 14sp dài không giãn dòng
đủ cho tiếng Việt. Màn Gieo quẻ: 2 thẻ, nút "Random" tiếng Anh lạc lõng
(đổi "Ngẫu nhiên"), hàng Random/Gieo theo số ở 320dp/1,3× dễ chật.

## 5. 320dp + cỡ chữ hệ thống 1,3× và vùng chạm

- Ô lịch 320dp: rộng ~41dp (dưới chuẩn 44, không sửa được nếu giữ lề 16
  + 7 cột; giảm lề màn xuống 12dp ở màn hẹp → ô ~42,3dp; chấp nhận ngoại
  lệ có ghi chú vì cao 54dp và khoảng cách tâm ô vẫn ≥41dp — hoặc bỏ lề
  ngang lưới, lưới tràn sát mép: ô 45,7dp đạt chuẩn, thẻ trên vẫn lề 16).
  **Đề xuất vẽ mẫu: lưới tràn sát mép (lề 8dp) → ô ~43,4dp, gần đạt;
  ghi rõ đánh đổi.**
- Kẹp `textScaler` 1,15 trong ô + `FittedBox` số âm: giữ lưới không vỡ
  nhưng người đặt chữ 1,3× chỉ nhận 1,15× trong ô — chấp nhận được cho
  lưới số, **không** áp cách này cho tiêu đề/nội dung (mục 1.1).
- Ngân sách ô cao 54dp với cỡ đề xuất: số dương 16 (dòng 18) + số âm 12
  (dòng 14) + dấu 10 (hộp 12) + đệm = ~48dp, còn dư — tăng được mà không
  tăng chiều cao lưới. Tháng 6 tuần: 324dp + hàng thứ 20dp.
- Mọi hàng nút 2 cột (Random/Gieo theo số; Xem chi tiết/Chi tiết quẻ
  biến; Gieo lại/Luận giải AI ở mẫu A) phải có phương án xếp dọc khi
  320dp/1,3×, không ellipsis nhãn nút.
- Vùng chạm tối thiểu 44×44 cho mọi thứ bấm được, kể cả icon info (bọc
  `IconButton` 44, icon vẽ 20), nút ‹ ›, ô lịch (ngoại lệ trên), nav.

## 6. Thông số đề xuất (chốt vào theme, không vá rời)

### Thang chữ (sp, tại cỡ hệ thống 1,0×)

| Vai | Cỡ / giãn dòng | Font, đậm, màu |
|---|---|---|
| Số ngày âm dấu ấn | 40 (thẻ) / 84 (chi tiết) | Serif 700, đỏ son |
| Tên quẻ / tiêu đề màn lớn | 26 / 32 | Serif 700, nâu mực |
| AppBar | 20 / 26 | Serif 600, nâu mực |
| Tiêu đề tháng, tiêu đề thẻ Hôm nay | 20 / 26 | Serif 600, nâu mực |
| Tiêu đề mục (Giờ hoàng đạo, Thoán từ…) | 18 / 24 | Serif 600, nâu mực |
| Tiêu đề thẻ nhỏ / nhãn nút | 16 / 22 | Sans 600, nâu mực (nút chính: trắng) |
| **Nội dung chính** | **16 / 24 (1,5)** | Sans 400, nâu mực |
| Nội dung phụ (can chi, mô tả, thời điểm) | 14,5→ dùng **15 / 22** | Sans 400, nâu mực hoặc chữ phụ đậm |
| Chú thích / chú giải ký hiệu | **13 / 19 tối thiểu** | Sans 400, `#5D4A2E` |
| Eyebrow | 13,5→ **14 / 20**, chữ thường | Sans 600, `#7A5A1F` hoặc chữ phụ đậm |
| Ô lịch: số dương / số âm / dấu | 16 / 12 / 10 | Sans 600/400, tabular |
| Nhãn nav | 12 (giữ, có co nhãn) | Sans 600/400 |

Sàn cứng: **không chữ có nghĩa nào dưới 12sp; chú thích dưới 13sp là lỗi
soát.** `bodySmall` trong theme nâng lên 13 và bỏ ép màu chữ phụ (màu do
nơi dùng chọn theo vai). Giãn dòng tiếng Việt ≥1,45 cho đoạn văn.

### Màu / khoảng cách / hình

- Giữ 5 token giấy dó + xanh tốt; thêm `chuPhuDam #5D4A2E`,
  `vangDam #7A5A1F` (chữ vàng đạt AA), viền thẻ đổi `#C9AE7E`.
- Lề màn 16dp (lưới lịch 8dp), padding thẻ 16, khoảng mục 24, trong thẻ
  dòng cách nhau 6–8, chip (khi còn) padding 12×6, chữ 14/600, cao ≥32.
- Bo góc thẻ 16 giữ; viên thuốc chỉ cho trạng thái/giờ, tối đa 1 hàng/màn.
- Viền ô chọn: nâu mực 1,5dp trên nền ô chọn; hôm nay: đỏ son 1,6 giữ.

## 7. Bố cục màn Lịch cải thiện (đủ để vẽ ảnh mẫu)

Khung vẽ: 390×844 (bản chính) + kiểm tra lại ở 320dp/1,3×. Nền giấy
`#F3E9D2`, lề 16. Dữ liệu minh họa: Thứ bảy 12/12/2026, âm 24/10 Bính Ngọ
(như mẫu A, chỉ minh họa bố cục).

1. **AppBar** cao 56: trái trống (màn gốc), giữa "Lịch" 20 serif 600 nâu
   mực; phải 2 icon 44dp: chuông (Nhắc việc & giỗ), bánh răng/lịch sử
   theo nav hiện hành. Bỏ icon thứ ba nếu trùng nav dưới.
2. **Thẻ Hôm nay** (thẻ `#FBF6E9`, viền `#C9AE7E`, bo 16, padding 16):
   - Hàng trên: trái cột chữ, phải số "24" serif 700 đỏ son 44sp.
   - Dòng 1 eyebrow chữ thường: "Hôm nay · Thứ bảy 12/12/2026" 14/600
     vàng đậm `#7A5A1F`.
   - Dòng 2 tiêu đề: "Ngày 24 tháng 10 âm lịch" 20 serif 600 nâu mực.
   - Dòng 3 phụ 15sp nâu mực: "Ngày Giáp Tý · tháng Ất Hợi · năm Bính Ngọ".
   - Dòng 4 trạng thái **không viên thuốc**: "● Hoàng đạo (Thanh Long) ·
     ngày tốt" 15/600 xanh tốt; nếu hắc đạo: "○ Hắc đạo (…) · ngày xấu"
     chữ phụ đậm/đỏ son theo mức. Một dòng thay 2 chip.
   - Dòng 5: "Giờ tốt: Tý, Sửu, Thìn, Tỵ, Mùi, Tuất" 15sp nâu mực.
   - Cách dòng 6dp; toàn thẻ bấm → chi tiết ngày, chevron "›" nhỏ góc
     dưới phải hoặc dòng "Xem chi tiết ngày ›" 14/600 đỏ son ở cuối thẻ
     để rõ là bấm được.
3. **Thanh tháng 1 hàng** cao 48, cách thẻ 20: nút ‹ 44dp; giữa tiêu đề
   "Tháng 12 · 2026" 20 serif 600 (vừa 320dp/1,3× không co chữ: chuỗi
   ngắn hơn "Tháng 12 năm 2026" 5 ký tự); nút › 44dp; phải cùng hàng 2
   nút icon 44: "Hôm nay" dạng nút chữ gọn 14/600 đỏ son (chỉ hiện khi
   đang xem tháng khác) và icon đổi âm↔dương. Ở 320dp: tiêu đề căn trái
   sau ‹, cụm nút phải giữ nguyên — vẽ cả biến thể này.
4. **Hàng thứ** cao 22: T2 T3 T4 T5 T6 T7 CN, 13/600 chữ phụ đậm, CN đỏ
   son; căn giữa theo cột lưới.
5. **Lưới tháng** lề ngang 8, ô cao 54: số dương 16/600 nâu mực (CN/lễ
   đỏ son), số âm 12 chữ phụ đậm, dấu ● xanh/○ chữ phụ/★ đỏ son 10sp
   cùng hàng dưới. Hôm nay: viền đỏ son 1,6 bo 10. Đang chọn: nền
   `#EFE0BE` + viền nâu mực 1,5. Ngoài tháng: số dương `#8A7550` (đo lại
   ≥3:1), không dấu. Mùng 1 âm hiện "1/11" 12sp, nhuận thêm chấm nhỏ
   thay chữ "nhuận" dài.
6. **Chú giải 1 dòng** dưới lưới, cách 10, 13sp `#5D4A2E`, hoa đầu dòng:
   "● Hoàng đạo · ○ Hắc đạo · ★ Ngày lễ". Dòng quy ước ("Hoàng/hắc đạo
   tính theo tháng âm · đổi ngày lúc 0:00 · giờ Việt Nam") 13sp cùng màu,
   hàng riêng — hoặc bỏ khỏi màn tháng, để ở chi tiết. Vẽ mẫu gồm cả hai
   dòng để chủ nhân chọn.
7. **Thẻ dính ngày chọn** (chỉ khi chọn ngày khác hôm nay): nền thẻ,
   viền trên `#C9AE7E`, padding 12×16: dòng 1 "Thứ năm 17/12/2026 ·
   29/10 âm lịch" 16/600 nâu mực (tối đa 2 dòng, không ellipsis); dòng 2
   nếu có lễ "★ …" 14 đỏ son; nút "Chi tiết ›" đỏ son chữ trắng cao 44
   bên phải, ở 320dp/1,3× nút xuống hàng dưới, rộng hết.
8. **Nav dưới** 5 mục giữ nguyên, nhãn 12, mục chọn đỏ son + icon đầy.

## 8. Bố cục màn Kinh Dịch cải thiện (màn Kết quả gieo, đủ để vẽ mẫu)

Chọn màn Kết quả vì mẫu A Kinh Dịch là màn này và đây là màn đọc chính
của module. Khung 390×844, nền giấy, lề 16. Minh họa: Thủy Hỏa Ký Tế,
hào 3 động, biến Thủy Lôi Truân (như mẫu A).

1. **AppBar**: ‹ quay lại 44; giữa "Kết quả gieo" 20 serif 600; phải icon
   chia sẻ/lưu nếu có (44).
2. **Dòng thời điểm** 14sp chữ phụ đậm, không icon đồng hồ 16:
   "12/12/2026 15:52 · Mai Hoa theo giờ" + nút icon info 44 (icon vẽ 20)
   ở cuối hàng cho quy ước.
3. **Thẻ quẻ** (thẻ, viền `#C9AE7E`, bo 16, padding 20, căn giữa):
   - Sơ đồ hào gốc trái, mũi tên → giữa, hào biến phải; hào động tô đỏ
     son + chấm ● cạnh; dưới mỗi cột nhãn 14/600: "Quẻ gốc" / "Quẻ biến",
     cột gốc thêm "(hào 3 động)" 13 chữ phụ đậm. Cả cột bấm được ≥44.
   - Tên quẻ gốc "Thủy Hỏa Ký Tế" 26 serif 700 **nâu mực** (bỏ đỏ);
     dưới: "Quẻ 63 · hào 3 động, biến Thủy Lôi Truân" 15sp chữ phụ đậm.
   - Tên Hán (nếu hiện) 15sp chữ phụ đậm cùng dòng phụ, không hàng riêng
     `bodyLarge` như hiện tại.
4. **Mục đọc chính**, cách thẻ 24, mỗi mục: tiêu đề 18 serif 600 nâu mực
   + gạch vàng nghệ 18×2,5 dưới tiêu đề (trang trí, giữ từ chi tiết
   ngày), đoạn văn 16/24 nâu mực:
   - "Thoán từ" + đoạn.
   - "Lời hào 3 (hào động)" + đoạn.
   - "Tượng" + đoạn.
   - "Luận giải sâu (AI)" + nút/đoạn; ghi rõ AI ngay tiêu đề phụ 13sp.
5. **Hàng nút cuối**: trái nút viền "Gieo lại" (viền chữ phụ đậm, chữ nâu
   mực, cao 48, bo 24), phải nút chính đỏ son "Luận giải AI" chữ trắng
   16/600 cao 48. Ở 320dp/1,3× xếp dọc, nút chính trên. Hai nút "Xem chi
   tiết / Chi tiết quẻ biến" hiện tại gộp thành chạm vào cột hào (mục 3)
   + 1 dòng link "Xem chi tiết quẻ gốc › · quẻ biến ›" 15/600 đỏ son —
   bớt 1 hàng nút.
6. Trang chủ Kinh Dịch (chỉnh nhẹ, không vẽ riêng): "Gieo quẻ" chữ thường
   20 serif 600 nâu mực thay "GIEO QUẺ" đỏ letterSpacing; mô tả 15sp;
   card Tarot/Tử Vi mô tả 14sp tối thiểu; "Quẻ gần nhất" tiêu đề mục 18.
   Màn Gieo quẻ: "Random" → "Ngẫu nhiên", nút cao 48, hàng 2 nút xếp dọc
   ở 320dp/1,3×.

## 9. Việc cần chủ nhân duyệt khi xem mẫu

1. Eyebrow chữ thường vàng đậm thay chữ hoa (mẫu A cũ là chữ hoa).
2. Bỏ 2 viên thuốc trong thẻ Hôm nay, thay 1 dòng trạng thái có ký hiệu.
3. Tiêu đề tháng rút "Tháng 12 · 2026" + nút phụ nhập 1 hàng.
4. Lưới lịch tràn lề 8dp để ô gần đạt 44dp.
5. Tên quẻ/Gieo quẻ về nâu mực, đỏ son chỉ cho hành động + dấu ấn ngày.
6. Chú thích quy ước: giữ 2 dòng dưới lưới hay chuyển vào chi tiết.

Sau khi duyệt mẫu: chốt thang chữ + 3 token mới vào `app_theme.dart` một
lần, sửa theo thang (không vá `fontSize` rời), kiểm 320dp + 1,3× và
soát bug độc lập theo quy trình v2 trước khi bàn giao.
