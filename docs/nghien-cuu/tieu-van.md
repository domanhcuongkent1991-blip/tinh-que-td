# Tháng tiểu vận (lưu nguyệt hạn) — công thức theo Tân Biên

> Lập ngày 09/12/2026. Chỉ nghiên cứu, **không sửa code app**. Nội dung sách
> được tóm tắt bằng lời của tài liệu này, không chép nguyên văn dài.
> Nhãn: **[ĐÃ XÁC MINH]** = đọc trực tiếp bản số hóa *Tử Vi Đẩu Số Tân Biên*
> (mục 10.3–10.4) hoặc kiểm chứng bằng lá mẫu; **[TRANH CÃI]** = sách/phái
> ghi nhiều cách, app phải chọn một quy ước.

## 1. Kết luận

**Đủ bằng chứng để chốt một công thức cho app**, nhưng phải ghi rõ đây là
**cách thứ nhất trong ba cách Tân Biên liệt kê**, không phải cách duy nhất
của mọi trường phái:

1. Tìm cung **lưu niên tiểu hạn** của năm xem (mục 2).
2. Coi cung tiểu hạn là tháng Giêng, đếm **nghịch** tới tháng sinh âm lịch.
3. Coi cung dừng là giờ Tý, đếm **thuận** tới giờ sinh; cung dừng là
   **Tháng 1** của năm xem.
4. Tháng 2–12 đi **thuận**, mỗi cung một tháng.

Tân Biên ghi cả ba cách khởi lưu nguyệt hạn và nói cách thứ nhất thường
được dùng, đồng thời mời người nghiên cứu thử nghiệm xem cách nào chính
xác hơn — tức chính sách thừa nhận điểm này còn **[TRANH CÃI]**. Lá mẫu
tuvivietnam.vn của dự án khớp **cách thứ nhất** và không khớp hai cách còn
lại lẫn phép Đẩu Quân khởi từ lưu Thái Tuế (mục 4), nên app theo lối
Nam Phái/Tân Biên + lá mẫu thì chốt cách thứ nhất là nhất quán.

## 2. Bước 1 — cung lưu niên tiểu hạn [ĐÃ XÁC MINH: Tân Biên mục 10.3]

Cung khởi theo nhóm tam hợp của chi năm sinh; ghi chi năm sinh vào cung
khởi rồi ghi tiếp các chi theo chiều nam thuận / nữ nghịch (chỉ xét giới
tính, không xét âm dương của can năm). Cung ghi chi của năm xem là cung
tiểu hạn của năm đó:

| Chi năm sinh | Cung khởi (ghi chi năm sinh) |
|---|---|
| Dần, Ngọ, Tuất | Thìn |
| Thân, Tý, Thìn | Tuất |
| Tỵ, Dậu, Sửu | Mùi |
| Hợi, Mão, Mùi | Sửu |

Tương đương theo tuổi âm (năm xem − năm sinh âm + 1): cung tiểu hạn =
cung khởi dịch (tuổi − 1) cung, nam thuận, nữ nghịch.

## 3. Bước 2 — tháng 1 và các tháng sau [ĐÃ XÁC MINH: Tân Biên mục 10.4 cách 1]

- Từ cung tiểu hạn, coi là tháng Giêng, đếm nghịch mỗi cung một tháng
  tới **tháng sinh âm lịch**.
- Coi cung dừng là giờ Tý, đếm thuận mỗi cung một giờ chi tới **giờ sinh**.
- Cung dừng là Tháng 1; Tháng 2–12 đếm thuận tiếp, mỗi cung một tháng.

Dạng công thức (chỉ số chi Tý = 0 … Hợi = 11, giờ Tý = 0 … Hợi = 11):

```
thang1 = (tieuHan - (thangSinhAm - 1) + gioSinhChi) mod 12
thangK = (thang1 + K - 1) mod 12        (K = 1..12)
```

Hai cách còn lại Tân Biên liệt kê **[TRANH CÃI]**: (2) đếm thuận tới
tháng sinh rồi thuận tới giờ sinh; (3) cung tiểu hạn là Tháng 1 luôn.
Ngoài sách, phái dùng **Đẩu Quân** khởi cùng phép đếm nghịch tháng /
thuận giờ nhưng từ cung lưu Thái Tuế (chi năm xem) thay vì cung tiểu hạn
— cho kết quả khác, không trộn với cách trên.

## 4. Kiểm chứng lá mẫu 10/9/1991, xem 2026 [ĐÃ XÁC MINH]

Đầu vào từ ảnh mẫu tuvivietnam.vn: nam, sinh dương lịch 10/9/1991
02:00, âm lịch 3/8 năm Tân Mùi, giờ Sửu; năm xem 2026 Bính Ngọ, 36 tuổi âm.

1. **Tiểu hạn:** tuổi Mùi thuộc Hợi–Mão–Mùi, khởi Sửu ghi Mùi; nam đếm
   thuận ghi tiếp các chi, chi Ngọ (2026) rơi vào cung **Tý**
   (Mùi@Sửu, Thân@Dần, Dậu@Mão, Tuất@Thìn, Hợi@Tỵ, Tý@Ngọ, Sửu@Mùi,
   Dần@Thân, Mão@Dậu, Thìn@Tuất, Tỵ@Hợi, **Ngọ@Tý**).
2. **Đếm nghịch tháng sinh:** Tý là Giêng → Hợi 2, Tuất 3, Dậu 4, Thân 5,
   Mùi 6, Ngọ 7, **Tỵ 8** (tháng sinh 8).
3. **Đếm thuận giờ sinh:** Tỵ là Tý → **Ngọ là Sửu**. Vậy Tháng 1 ở Ngọ.
4. **Đi thuận 12 tháng** đối chiếu ảnh mẫu:

| Tháng | Cung (chi) | Tên cung trên lá mẫu |
|---|---|---|
| 1 | Ngọ | Phu Thê |
| 2 | Mùi | Huynh Đệ |
| 3 | Thân | Mệnh |
| 4 | Dậu | Phụ Mẫu |
| 5 | Tuất | Phúc Đức |
| 6 | Hợi | Điền Trạch |
| 7 | Tý | Quan Lộc |
| 8 | Sửu | Nô Bộc |
| 9 | Dần | Thiên Di |
| 10 | Mão | Tật Ách |
| 11 | Thìn | Tài Bạch |
| 12 | Tỵ | Tử Tức |

Khớp toàn bộ nhãn Tháng 1–12 trên ảnh mẫu. Kiểm tra phân biệt: cách 2
của Tân Biên cho Tháng 1 ở Thân, cách 3 cho Tháng 1 ở Tý, phép Đẩu Quân
khởi từ lưu Thái Tuế Ngọ cho Tháng 1 ở Tý — đều không khớp ảnh mẫu.
Chỉ cách 1 khớp.

## 5. Điểm biên cần ghi quy ước khi code

- **Tháng nhuận:** đoạn Tân Biên đã đọc không quy định. Đề xuất nhất quán
  với quy ước hiện tại của app: sinh tháng nhuận tính như tháng trước;
  năm xem có tháng nhuận thì tháng nhuận dùng chung cung với tháng chính
  đứng trước (cách một số phần mềm hiện nay áp dụng). Đây là quy ước
  chọn, không phải điều sách đã chốt.
- **Giờ Tý 23:00–23:59:** tháng/giờ sinh lấy theo cùng quy ước lập lá
  hiện tại của app (giờ Tý mở ngày mới) để không lệch đầu vào giữa các
  lớp hạn.
- **Mốc năm xem:** tiểu hạn/tháng tính theo năm âm lịch của năm xem
  (đổi cung từ Tết), nhất quán với tuổi âm ở mục 2; app hiện nhập năm
  xem dạng số năm dương nên cần ghi rõ quy ước này khi hiển thị.
- Nhãn hiển thị nên ghi "Tháng 1…12" ở chân ô như lá mẫu; đây là lớp
  lưu nguyệt hạn, phân biệt với sao Đẩu Quân cố định trên lá gốc.

## 6. Nguồn

- Vân Đằng Thái Thứ Lang, *Tử Vi Đẩu Số Tân Biên*, Sài Gòn 1956, Phần I
  mục 10.3 (lưu niên tiểu hạn) và 10.4 (lưu nguyệt hạn, ba cách, thường
  dùng cách thứ nhất) — đọc bản số hóa:
  https://www.scribd.com/document/521647575/Tu-Vi-Dau-So-Tan-Bien
  và bản archive.org đã ghi trong `du-lieu-dien-giai-sao-phu.md` mục 7.
  Sách chưa rõ năm mất tác giả, không coi là public domain; tài liệu này
  chỉ tóm tắt công thức, không chép đoạn dài.
- Đối chiếu thứ cấp cùng công thức cách 1 + dị bản Đẩu Quân:
  https://www.etuvi.vn/kien-thuc/van-han/luu-nguyet/
- Đối chiếu bảng khởi tiểu hạn nam thuận/nữ nghịch:
  https://tuvibachviet.vn/thu-vien/tieu-han-luu-thai-tue
- Lá mẫu kiểm chứng: ảnh tuvivietnam.vn nam sinh 10/9/1991 02:00, xem
  2026, do chủ nhân cung cấp 09/12/2026 (Tháng 1 Phu Thê Ngọ …
  Tháng 12 Tử Tức Tỵ).
- Tài liệu nội bộ: `tu-vi.md` mục 6 (tiểu vận trước đây ghi tranh cãi
  cách khởi), `du-lieu-dien-giai-sao-phu.md` mục 7 (thư mục Tân Biên).
