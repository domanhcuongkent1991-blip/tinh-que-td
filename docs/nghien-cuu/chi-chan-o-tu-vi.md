# Chi chân ô Tử Vi của tuvivietnam.vn — nghĩa và đề xuất (12/12/2026)

Mục T3 trong `doi-chieu-2026-12-12.md` (§2.5): chân mỗi ô lá web ghi
chi trái | Tràng Sinh giữa | Tháng phải; chi trái không phải chi cung
(lá 12/12/2026 luôn bằng chi cung + 2), app ghi chi cung và code có chú
thích chưa rõ nghĩa, không chép mù. Tài liệu này chỉ nghiên cứu + đề
xuất, **không sửa code Tử Vi**.

## 1. Kết luận

**Chi chân ô là chi của năm mà tiểu hạn (lưu niên tiểu hạn) đi vào
cung đó** — cách ghi tiểu hạn cổ điển trên lá số giấy: ghi chi năm
sinh vào cung khởi tiểu hạn, rồi ghi tiếp các chi kế tiếp vào các cung
kề, nam theo chiều thuận, nữ theo chiều nghịch, mỗi cung một chi.
Nhìn chân ô là biết năm nào (chi nào) tiểu hạn rơi vào cung ấy; cung
ghi đúng chi của năm xem chính là cung tiểu hạn của năm xem.

Mức chắc chắn: **cao**. Khớp 23/24 ô đã ghi trên hai lá độc lập của
chính web chuẩn (ô còn lại nghi đọc nhầm chữ, mục 3), khớp công thức
tiểu hạn app đã dùng cho tháng tiểu vận (`tieu-van.md` mục 2, Tân
Biên 10.3), và khớp mô tả nhãn này ở các nguồn độc lập (mục 5). Điểm
duy nhất chưa kiểm trực tiếp trên tuvivietnam.vn là chiều nghịch cho
nữ (cả hai lá mẫu đều nam) — sách và web khác đều ghi nữ nghịch.

Hệ quả quan trọng: chi chân ô **chỉ phụ thuộc chi năm sinh + giới
tính, không phụ thuộc năm xem**. Đổi năm xem thì chi chân ô đứng
nguyên; cái đổi là cung nào đang ghi chi của năm xem (cung tiểu hạn)
và nhãn Tháng ở chân phải.

## 2. Công thức

Cung khởi tiểu hạn theo nhóm tam hợp chi năm sinh (tuổi 1 ở cung
khởi): Dần/Ngọ/Tuất khởi Thìn; Thân/Tý/Thìn khởi Tuất; Tỵ/Dậu/Sửu
khởi Mùi; Hợi/Mão/Mùi khởi Sửu. Ghi chi năm sinh vào cung khởi, các
cung sau ghi chi kế tiếp: nam thuận (chi cung tăng dần), nữ nghịch
(chi cung giảm dần). Chỉ xét giới tính, không xét âm/dương can năm.

Dạng công thức (chỉ số chi Tý = 0 … Hợi = 11):

```
chiChanO(cung) = (chiNamSinh + chieu * (chiCung - cungKhoi)) mod 12
chieu = +1 (nam) / -1 (nữ)
```

Với nam, chi chân ô = chi cung + hằng số của lá, hằng số =
chi năm sinh − cung khởi. Đó là lý do lá 12/12/2026 thấy "+2" ở cả 12
cung: hằng số của lá đó tình cờ bằng 2, không phải quy tắc "+2".

## 3. Kiểm chứng trên hai lá của web chuẩn

### Lá A — sinh 12/12/2026, Dương Nam, năm xem 2026 (đối chiếu §2.5)

Năm sinh Bính Ngọ: nhóm Dần–Ngọ–Tuất, cung khởi Thìn, ghi Ngọ ở
Thìn rồi thuận. Hằng số = Ngọ − Thìn = +2.

| Cung (chi cung) | Chi chân ô web | Dự đoán công thức |
|---|---|---|
| Mệnh (Thân) | Tuất | Tuất |
| Phụ Mẫu (Dậu) | Hợi | Hợi |
| Phúc Đức (Tuất) | Tý | Tý |
| Điền Trạch (Hợi) | Sửu | Sửu |
| Quan Lộc (Tý) | Dần | Dần |
| Nô Bộc (Sửu) | Mão | Mão |
| Thiên Di (Dần) | Thìn | Thìn |
| Tật Ách (Mão) | Tỵ | Tỵ |
| Tài Bạch (Thìn) | Ngọ | Ngọ |
| Tử Tức (Tỵ) | Mùi | Mùi |
| Phu Thê (Ngọ) | Thân | Thân |
| Huynh Đệ (Mùi) | Dậu | Dậu |

Khớp 12/12. Kiểm chéo: cung ghi Ngọ (chi năm xem 2026) là Tài Bạch
(Thìn) — đúng cung tiểu hạn tuổi 1 (khởi Thìn). Tháng tiểu vận Mệnh
= 11 như đã đối chiếu; chi chân ô không phải chi của tháng đó
(tháng 11 âm chi Tý, chân ô Mệnh ghi Tuất).

### Lá B — nam sinh 10/9/1991 02:00, năm xem 2026 (lá mẫu 09/12/2026)

Năm sinh Tân Mùi: nhóm Hợi–Mão–Mùi, cung khởi Sửu, ghi Mùi ở Sửu rồi
thuận. Hằng số = Mùi − Sửu = +6. Số liệu chân ô lấy từ
`mau-la-so/ve_mau_4.py` (chép từ ảnh mẫu) và `mau-la-so/phan-tich-la-mau.md` §2.

| Cung (chi cung) | Chi chân ô ghi lại | Dự đoán công thức |
|---|---|---|
| Mệnh (Thân) | Dần | Dần |
| Phụ Mẫu (Dậu) | Mão | Mão |
| Phúc Đức (Tuất) | Thìn | Thìn |
| Điền Trạch (Hợi) | Tỵ | Tỵ |
| Quan Lộc (Tý) | Ngọ | Ngọ |
| Nô Bộc (Sửu) | Mùi | Mùi |
| Thiên Di (Dần) | Thân | Thân |
| Tật Ách (Mão) | Dậu | Dậu |
| Tài Bạch (Thìn) | Tuất | Tuất |
| Tử Tức (Tỵ) | Hợi | Hợi |
| Phu Thê (Ngọ) | "Tị" | **Tý** |
| Huynh Đệ (Mùi) | Sửu | Sửu |

Khớp 11/12; ô Phu Thê dự đoán Tý nhưng bản chép ghi "Tị". Web viết
Tý dạng "Tí" (đối chiếu §2.2 đã ghi web viết "C.Tí"), chữ nhỏ trên
ảnh dễ đọc nhầm Tí thành Tị — gần như chắc là lỗi đọc/chép, không
phải ngoại lệ của quy tắc (11 ô còn lại khóa chặt hằng số +6). Cần
phóng lại ảnh gốc lá mẫu để chốt ô này (mục 6).

Kiểm chéo: cung ghi Ngọ là Quan Lộc (Tý) — đúng cung tiểu hạn năm
2026 đã tính độc lập trong `tieu-van.md` mục 4 (36 tuổi, tiểu hạn ở
Tý). Hai đường tính khác nhau cho cùng một cung.

## 4. Các giả thuyết khác — đều bị loại

| Giả thuyết | Lá A | Lá B | Kết luận |
|---|---|---|---|
| Chi cung (app hiện tại) | Lệch cả 12 | Lệch cả 12 | Không phải |
| Chi cung đối / xung chiếu (+6) | Mệnh dự đoán Dần, web Tuất | Khớp (hằng số lá B tình cờ +6) | Loại — lá B khớp là trùng hợp |
| Tam hợp (±4) | Mệnh dự đoán Tý/Thìn, web Tuất | — | Loại |
| Nhị hợp (lục hợp) | Mệnh Thân hợp Tỵ, web Tuất | — | Loại |
| Chi tháng tiểu vận | Mệnh tháng 11 chi Tý, web Tuất | Mệnh tháng 3 chi Thìn, web Dần | Loại (cả hai lá chân ô = chi tháng − 2, nhưng đó là trùng hợp số học của hai lá này: hiệu số phụ thuộc tháng/giờ sinh, không phải hằng số) |
| Cung an Thân / Thân cư | Thân cư Tài Bạch (Thìn), không sinh ra dãy +2 | Thân cư Phúc Đức (Tuất), không sinh ra dãy +6 | Loại |
| Lưu niên mệnh (cung chi = chi năm xem) | Chỉ giải thích một ô, không giải thích dãy chi còn lại | Tương tự | Không đủ; dãy chi đầy đủ là phép ghi tiểu hạn |
| **Chi năm tiểu hạn vào cung (mục 2)** | **12/12** | **11/12 + 1 ô nghi đọc nhầm** | **Nhận** |

Lưu ý phái Trung Châu dùng lưu Thái Tuế thay tiểu hạn (`tu-vi.md`
§6): web chuẩn dùng tiểu hạn, và app đã theo tiểu hạn cho tháng tiểu
vận, nên ghi chi chân ô theo tiểu hạn là nhất quán với lựa chọn đã
chốt của app.

## 5. Nguồn độc lập mô tả đúng nhãn này

- `tieu-van.md` mục 2 (nội bộ, đọc Tân Biên 10.3): "ghi chi năm sinh
  vào cung khởi rồi ghi tiếp các chi theo chiều nam thuận / nữ
  nghịch… Cung ghi chi của năm xem là cung tiểu hạn của năm đó."
- Lịch Tốt, bài đại hạn/tiểu hạn cách ghi trên lá số: năm sinh ghi ở
  ô khởi theo nhóm tam hợp, "nam ghi tiếp các năm theo chiều thuận,
  nữ ghi theo chiều nghịch, mỗi năm một ô. Muốn biết năm nào rơi vào
  cung nào, chỉ việc đếm tiếp đến tên năm cần xem."
  https://lichtot.com/tu-vi/dai-han-tieu-han-trong-tu-vi-la-gi-va-cach-ghi-tren-la-so.html
- Thiên Tuệ (lá số online, chú thích dưới bàn): "chữ ở mép thiên bàn
  là năm tiểu hạn đi qua cung đó" — cùng một nhãn, khác vị trí đặt
  (mép bàn thay vì chân ô).
  https://thientue.vn/lap-la-so-tu-vi.html?ngay=25&thang=11&nam=1991&gio=0&gioitinh=nam
- eTuvi, bài tiểu hạn: "cạnh can chi ở góc trái phía trên mỗi ô có
  nhãn nhỏ ghi tên con giáp: đó là năm tiểu hạn đi vào cung ấy."
  https://www.etuvi.vn/kien-thuc/van-han/tieu-han/

Tức là nhãn chi năm tiểu hạn là quy ước trình bày phổ biến; mỗi phần
mềm đặt một chỗ (góc ô, mép bàn, chân ô). tuvivietnam.vn đặt ở chân
ô trái, cạnh Tràng Sinh và Tháng — bộ ba chân ô đều thuộc lớp vận
hạn (tiểu hạn năm | vòng Tràng Sinh | lưu nguyệt tháng), hợp lý.

## 6. Đề xuất

**Đổi theo web: chân ô trái ghi chi năm tiểu hạn thay chi cung.**
Lý do: nghĩa đã rõ và kiểm chứng được, không còn là "chép mù"; chi
cung không mất thông tin vì đầu ô đã ghi can.chi của cung (vd
"B.Thân"); app đã có sẵn cung khởi + chiều tiểu hạn trong engine
(`tuvi_engine.dart` phần tháng tiểu vận: `cungKhoiTieuHan`,
`chieuTieuHan`, `chiNam`) nên chi phí sửa nhỏ. Giữ nguyên vị trí/bố
cục chân ô như hiện tại, chỉ đổi nội dung chi trái.

Việc sửa (đề xuất cho đợt code, tài liệu này không tự sửa):

1. Engine: thêm trường chi tiểu hạn cho từng cung, tính bằng công
   thức mục 2 từ `chiNam`, `cungKhoiTieuHan`, `chieuTieuHan` đã có;
   đưa vào model + JSON như `thangTieuVan`.
2. `la_so_page.dart`: chân ô trái hiện chi tiểu hạn thay `tenChi[c.chi]`;
   sửa hai chú thích "chưa rõ nghĩa nên giữ chi cung" thành giải
   thích nghĩa mới.
3. Thêm một dòng chú thích dễ hiểu cho người dùng (dưới lá số hoặc
   trong chi tiết cung), vd: "Chi ở chân ô: năm tiểu hạn đi vào cung
   — cung ghi chi năm nay là cung tiểu hạn của năm." Không có dòng
   này thì người dùng sẽ tưởng chi chân ô là chi cung và đọc sai.
4. Test ghim: lá A (12/12 chi chân ô như bảng mục 3), lá B (Mệnh
   Dần, Quan Lộc Ngọ…), và một lá nữ tự tính theo chiều nghịch để
   khóa công thức nữ (dự đoán: nữ tuổi Ngọ khởi Thìn ghi Ngọ, Mão
   ghi Mùi, Dần ghi Thân…).

Bằng chứng nên bổ sung trước/khi nghiệm thu (không chặn việc sửa,
vì mức chắc chắn đã cao):

- Một lá **nữ** trên tuvivietnam.vn để khẳng định chiều nghịch ngay
  trên web chuẩn (hiện mới có sách + web khác ghi nữ nghịch).
- Một lá **đổi năm xem** (cùng người, hai năm xem) để khẳng định chi
  chân ô đứng nguyên, chỉ nhãn Tháng và cung tiểu hạn đổi.
- Phóng lại ảnh gốc lá mẫu 1991, ô Phu Thê: xác nhận ghi "Tý/Tí"
  chứ không phải "Tị".
