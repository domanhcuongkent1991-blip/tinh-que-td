# MT-01 cổng đo fallback — kết luận 15/12/2026

Ảnh máy thật: `~/workspace/user/files/1000101976_0_isjt.jpg` (921×2048,
realme 8 Pro/ColorOS, widget lớn cắt "15" thành "1", widget nhỏ hiện đủ "15").
Crop phóng 3×: `crop-so-1-widget-lon.png`, `crop-so-15-widget-nho.png`,
`crop-dau-widget-lon.png`, `crop-dai-tuan.png`. Mẫu render font đóng gói
+ đối chứng hệ thống cùng cỡ: `mau-font-dong-goi.png`.

## Phân biệt font
- Số "1" widget lớn và "15" widget nhỏ trên máy thật: **không chân serif**
  ở chân số, cờ số "1" là nét chéo thẳng kiểu sans, số "5" và chữ
  "Thứ Ba/Âm 7/11/Hắc đạo" đều sans.
- Noto Serif Bold đóng gói render mẫu: số "1/5" có chân serif rõ,
  chữ có serif. Không khớp ảnh thật.
- Kết luận: launcher ColorOS **bỏ font đóng gói, render fallback sans
  hệ thống** (dáng Roboto/Noto Sans). Đây đúng nhánh fallback thiết kế
  mục 1.2 dự phòng.

## Ước lượng bề rộng hai chữ số của fallback
Đo pixel mực trên ảnh gốc: "15" widget nhỏ mực 95×67px, tỉ lệ
rộng/cao mực = 1,418. Đối chứng render 200px: Noto Serif Bold đóng gói
1,417 (advance thật 1,118em), Noto Sans Bold đóng gói 1,438 (1,144em),
Liberation Sans Bold 1,457 (1,112em), DejaVu Sans Bold 1,617 (1,392em,
font rộng cực đoan không có trên Android).
Tỉ lệ máy thật nằm trong dải sans thông dụng, xa DejaVu. Với tỉ lệ
chiều cao chữ hoa ~0,70em, advance hai chữ số fallback ước lượng
**~1,10–1,13em**, dưới bề rộng thiết kế **1,28em** với biên ~13%.
Kiểm chéo widget lớn: số "1" mực cao 117px khớp cỡ vật lý 68,4sp ở
phóng 130% × mật độ ~2,4 × cap-height 0,71; advance hai chữ số
~1,12em × 68,4 = 76,5dp > hộp 72dp — khớp nguyên nhân cắt chữ.

## Quyết cổng
Qua cổng: fallback ≤ 1,28em, code phương án C sửa theo thiết kế mục
1.3/1.5 không cần tính lại trần. Ảnh máy thật sau build vẫn là cổng
đóng MT-01.
