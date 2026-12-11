# Nghiên cứu tra cứu: Kinh Dịch + Mai Hoa Dịch Số (cho app Tinh Quẻ)

> Ngày viết: 2026-12-09. Phạm vi: tài liệu tra cứu nội bộ, **không sửa code**.
> Đối chiếu: `lib/kinhdich/`, `assets/data/kinh_dich/`, `data_sources/kinh_dich_ngo_tat_to.md`,
> `docs/superpowers/specs/2026-11-29-app-tinh-que-design.md` (mục 7–9, 13),
> các plan phase 1/2a/2b, `tools/build_kinh_dich_data.py`, `tools/build_ngtt_data.py`,
> `.gitignore`, màn Credits (`lib/core/data_credits/data_credits_page.dart`), và nguồn web công khai (chỉ đọc).
>
> Nhãn độ tin cậy dùng xuyên suốt:
> - **[ĐÃ XÁC MINH]** — kiểm trực tiếp trên code/dữ liệu trong repo, hoặc nhiều nguồn độc lập khớp nhau.
> - **[TỔNG HỢP]** — kiến thức truyền thống phổ biến, tổng hợp từ nguồn thứ cấp; không phải chân lý khoa học.
> - **[TRANH CÃI]** — các trường phái/sách nói khác nhau, chưa có chuẩn duy nhất; app phải ghi rõ quy ước đã chọn.
>
> Lưu ý: phần "luận cát hung" là quy ước của môn phái, không phải sự kiện kiểm chứng được.
> Phần bản quyền là tóm tắt thông tin, **không phải tư vấn pháp lý**.

---

## 1. Kinh Dịch: cấu trúc 64 quẻ / 384 hào

### 1.1. Khung văn bản [TỔNG HỢP]

- **Chu Dịch** (phần Kinh): 64 quẻ kép; mỗi quẻ có **thoán từ** (lời quẻ, còn gọi quẻ từ)
  và **6 hào từ**. **Kinh Dịch** thường chỉ Chu Dịch + **Thập Dực** (mười thiên truyện giải kinh:
  Thoán truyện, Tượng truyện, Hệ từ truyện — mỗi thiên hai phần — Văn ngôn, Thuyết quái, Tự quái, Tạp quái).
- Chia hai thiên: **Thượng kinh** quẻ 1–30 (Kiền → Ly), **Hạ kinh** quẻ 31–64 (Hàm → Vị Tế).
  Thứ tự 1–64 thông hành gọi là thứ tự **Văn Vương / King Wen**.
- Truyền thống gán: Phục Hy vẽ bát quái, Văn Vương viết thoán từ, Chu Công viết hào từ,
  Khổng Tử làm Thập Dực. Giới nghiên cứu hiện đại coi đây là truyền thuyết quy thuộc;
  lời quẻ/hào thành hình khoảng Tây Chu, Thập Dực soạn muộn hơn qua nhiều tay. **[TRANH CÃI về tác giả]**

### 1.2. Hào, quái, quẻ [ĐÃ XÁC MINH — khớp code app]

- Hào dương = nét liền (⚊), hào âm = nét đứt (⚋). Đếm **từ dưới lên**: hào 1 (Sơ) → hào 6 (Thượng).
- Tên hào = vị trí + âm/dương: dương gọi **Cửu** (9), âm gọi **Lục** (6). Vd Sơ Cửu, Lục Nhị, Thượng Lục.
- Ba hào = một **quái** (quẻ đơn); 2³ = **8 quái**. Hai quái chồng nhau: **hạ quái** (nội, hào 1–3)
  + **thượng quái** (ngoại, hào 4–6) = một **quẻ kép**; 8×8 = **64 quẻ**.
- Tổng hào từ: 64 × 6 = **384 hào**. Riêng quẻ Kiền có thêm **Dụng Cửu**, quẻ Khôn thêm **Dụng Lục**
  (lời dùng khi cả sáu hào cùng biến) → tổng số lời hào là **386**, nhưng con số chuẩn để nói vẫn là 384 + 2 dụng hào.
  App đã ghi đúng điểm này: `data_sources/kinh_dich_ngo_tat_to.md` mở đầu và model `Hao`
  (`lib/kinhdich/model/que.dart`: dụng hào dùng `n = 7/8`).
- Tên quẻ tiếng Việt thường đọc tượng quái trên trước, quái dưới sau, rồi tên riêng
  (vd Thiên Sơn Độn = Càn trên, Cấn dưới). Đảo trên–dưới cho quẻ khác hẳn (Thái 11 ≠ Bĩ 12).

### 1.3. Quy ước nhị phân trong app [ĐÃ XÁC MINH]

- `binary` là chuỗi 6 ký tự `'0'/'1'` theo thứ tự **bottom→top** (hào 1 trước), vd Độn 33 = `001111`.
- Bảng `kingWenByBinary` (`lib/kinhdich/data/king_wen_map.dart`) sinh tự động từ cột `hao` của
  dataset nhatnguyet, cấm sửa tay. **Bẫy đã ghi trong spec mục 7.23:** binary của dataset
  Wilhelm đọc **top→bottom** — chỉ dùng tra text, không dùng để map quẻ.

---

## 2. Bát quái: Tiên Thiên, Hậu Thiên, ngũ hành

### 2.1. Bảng bát quái [ĐÃ XÁC MINH — khớp `MaiHoa.quaiBits` + nhiều nguồn]

Hào ghi theo thứ tự dưới → trên (1 = dương/liền, 0 = âm/đứt):

| Số Tiên Thiên | Quái | Hào (dưới→trên) | Tượng | Ngũ hành | Phương vị Hậu Thiên |
|---|---|---|---|---|---|
| 1 | Càn (Kiền) ☰ | 1-1-1 | Trời | Kim | Tây Bắc |
| 2 | Đoài ☱ | 1-1-0 | Đầm | Kim | Tây |
| 3 | Ly ☲ | 1-0-1 | Lửa | Hỏa | Nam |
| 4 | Chấn ☳ | 1-0-0 | Sấm | Mộc | Đông |
| 5 | Tốn ☴ | 0-1-1 | Gió | Mộc | Đông Nam |
| 6 | Khảm ☵ | 0-1-0 | Nước | Thủy | Bắc |
| 7 | Cấn ☶ | 0-0-1 | Núi | Thổ | Đông Bắc |
| 8 | Khôn ☷ | 0-0-0 | Đất | Thổ | Tây Nam |

Câu thuộc lòng tượng nét: "Càn ba liền, Khôn sáu đứt, Chấn ngửa chậu, Cấn úp bát,
Ly giữa rỗng, Khảm giữa đầy, Đoài trên khuyết, Tốn dưới đứt." [TỔNG HỢP]

### 2.2. Tiên Thiên (Phục Hy) vs Hậu Thiên (Văn Vương) [TỔNG HỢP]

Hai đồ khác nhau ở **phương vị** và **quái số**, không phải hai bộ quái khác nhau:

| Điểm xét | Tiên Thiên (Phục Hy) | Hậu Thiên (Văn Vương) |
|---|---|---|
| Ý nghĩa | Thứ tự **sinh thành** quái (thái cực → lưỡng nghi → tứ tượng → bát quái); "thể" | Thứ tự **vận dụng** theo mùa/phương, gắn Lạc Thư; "dụng" |
| Quái số | Càn 1, Đoài 2, Ly 3, Chấn 4, Tốn 5, Khảm 6, Cấn 7, Khôn 8 | Số Lạc Thư: Khảm 1, Khôn 2, Chấn 3, Tốn 4, (trung cung 5), Càn 6, Đoài 7, Cấn 8, Ly 9 |
| Phương vị chính | Càn Nam, Khôn Bắc, Ly Đông, Khảm Tây; Đoài Đông Nam, Chấn Đông Bắc, Tốn Tây Nam, Cấn Tây Bắc | Ly Nam, Khảm Bắc, Chấn Đông, Đoài Tây; Tốn Đông Nam, Càn Tây Bắc, Cấn Đông Bắc, Khôn Tây Nam |
| Dùng ở đâu | **Mai Hoa lấy quái số Tiên Thiên để lập quẻ** (chia 8 lấy dư) | Phong thủy/la kinh định phương; ngũ hành quái để luận |

Điểm hay nhầm: phương vị ghi trong bảng 2.1 là phương vị **Hậu Thiên** (cách trình bày phổ biến,
khớp Thuyết Quái truyện), còn con số 1–8 dùng trong Mai Hoa là số **Tiên Thiên**.
Trộn hai hệ số này là lỗi kinh điển khi lập trình.

### 2.3. Ngũ hành sinh khắc [TỔNG HỢP]

- **Tương sinh:** Mộc → Hỏa → Thổ → Kim → Thủy → Mộc.
  (Mộc sinh Hỏa, Hỏa sinh Thổ, Thổ sinh Kim, Kim sinh Thủy, Thủy sinh Mộc.)
- **Tương khắc:** Mộc → Thổ → Thủy → Hỏa → Kim → Mộc.
  (Mộc khắc Thổ, Thổ khắc Thủy, Thủy khắc Hỏa, Hỏa khắc Kim, Kim khắc Mộc.)
- **Tỷ hòa:** cùng hành (kể cả hai quái khác nhau nhưng cùng hành, vd Càn–Đoài đều Kim).

---

## 3. Mai Hoa Dịch Số

### 3.1. Nguồn gốc và tác giả [TRANH CÃI]

- Mai Hoa Dịch Số (梅花易數) tương truyền gắn với **Thiệu Ung / Thiệu Khang Tiết (1011–1077)** đời Tống;
  tên gọi từ giai thoại "quan mai" (hai chim sẻ tranh cành mai rơi xuống đất, lập quẻ đoán việc).
- Học thuật hiện đại **không coi sách Mai Hoa Dịch Số hiện hành là do Thiệu Ung tự viết**:
  sách không có trong thư mục đời Tống lẫn danh mục tác phẩm của ông trong Tống sử;
  nhiều khả năng là bản biên soạn đời sau (có ý kiến cho là đời Minh) mượn khung tiên thiên số của ông.
  App nên viết "tương truyền gắn với Thiệu Khang Tiết", không khẳng định tác giả.
- Đặc trưng: lập quẻ từ **số** (thời gian, số đếm, số chữ, âm thanh, vật tượng bắt gặp lúc động tâm),
  **luôn đúng một hào động**, luận chủ yếu bằng **Thể–Dụng + ngũ hành** (mục 4).
  Khác Lục Hào gieo xu (0–6 hào động, luận nạp giáp/thế ứng/dụng thần) — trộn hai lối luận
  thường bị coi là không nhất quán. [TỔNG HỢP]

### 3.2. Lập quẻ theo năm/tháng/ngày/giờ [ĐÃ XÁC MINH — công thức khớp code + ≥3 nguồn độc lập]

Đầu vào đều theo **âm lịch Việt Nam** (múi +7):

- **Năm** = số thứ tự địa chi năm: Tý 1, Sửu 2, Dần 3, Mão 4, Thìn 5, Tỵ 6, Ngọ 7, Mùi 8, Thân 9, Dậu 10, Tuất 11, Hợi 12 (không dùng can, không dùng số năm dương lịch).
- **Tháng** = số tháng âm lịch 1–12. **Ngày** = số ngày âm lịch 1–30.
- **Giờ** = số thứ tự địa chi giờ, mỗi chi 2 tiếng: Tý 23h–1h = 1, Sửu 1h–3h = 2, …, Hợi 21h–23h = 12.

Công thức (dư 0 thì lấy chính số chia — phép dư ở đây trả về 1..số chia, không trả 0):

```
thượng quái = (năm + tháng + ngày)          mod 8   (dư 0 → 8 = Khôn)
hạ quái     = (năm + tháng + ngày + giờ)    mod 8   (dư 0 → 8)
hào động    = (năm + tháng + ngày + giờ)    mod 6   (dư 0 → 6)
```

Số dư tra bảng Tiên Thiên ở mục 2.1. Hào động đếm từ dưới lên (1 = Sơ).

**Ví dụ chuẩn của app** (test `test/kinhdich/mai_hoa_test.dart`): năm Tỵ 6, tháng 8, ngày 3, giờ Tỵ 6
→ thượng (6+8+3)=17 mod 8 = 1 Càn; hạ 23 mod 8 = 7 Cấn; hào động 23 mod 6 = 5
→ **Thiên Sơn Độn (33), hào 5 động → quẻ biến Hỏa Sơn Lữ (56)**. Tính tay lại khớp.

Ví dụ đối chiếu ngoài: năm Giáp Thìn (5), tháng 8, ngày 15, giờ Thìn (5)
→ thượng 28 mod 8 = 4 Chấn; hạ 33 mod 8 = 1 Càn; hào động 33 mod 6 = 3
→ Lôi Thiên Đại Tráng (34), hào 3 động, biến Lôi Trạch Quy Muội (54). [nguồn nhatnguyet.org]

### 3.3. Lập quẻ theo số [TỔNG HỢP — có biến thể]

Phép hai số phổ biến:

```
thượng quái = số1 mod 8   (dư 0 → 8)
hạ quái     = số2 mod 8   (dư 0 → 8)
hào động    = (số1 + số2) mod 6   (dư 0 → 6)          ← biến thể A
hào động    = (số1 + số2 + giờ chi) mod 6             ← biến thể B (neo thêm thời khắc động tâm)
```

- App dùng **biến thể B** (`lib/kinhdich/logic/so_ngau_nhien.dart`, spec mục 7.20 chốt sau phản biện).
  Biến thể A cũng được nhiều tài liệu trình bày (vd vugioi.com bài so sánh Lục Hào/Mai Hoa ghi A,
  bài "gieo quẻ theo số" ghi cả hai). Đây là **khác trường phái**, không phải đúng/sai tuyệt đối;
  nhãn UI "2 số tùy hứng" của app là trung thực, không nên gọi là "Mai Hoa chuẩn" duy nhất.
- Phép ba số: số 1 → thượng, số 2 → hạ, số 3 mod 6 → hào động. App chưa có.
- Truyền thống nhấn số phải "tự đến" (số động tâm buột miệng, số vật thấy được…);
  nút Random của app (`gieo_page.dart`, `Random()`) là tiện ích phần mềm, khác tinh thần đó — nên ghi rõ là số ngẫu nhiên máy sinh.

### 3.4. Các điểm còn tranh cãi khi lập quẻ theo giờ [TRANH CÃI]

| Điểm | Các lối | App đang chọn |
|---|---|---|
| Mốc đổi năm chi | Mùng 1 Tết âm lịch (dân gian) vs Lập Xuân (tiết khí, mệnh lý) | Setting, mặc định **Tết**; chọn Lập Xuân thì dùng mốc giao tiết thật từ asset (`lunar_service.dart`, `lap_xuan_loader.dart`) |
| Giờ Tý khuya 23:00–24:00 | Thuộc ngày hiện tại vs mở ngày mới (can chi: 23h đã là Tý của ngày kế) | Setting, mặc định **ngày hiện tại** (`tyMoNgayMoi = false`) |
| Tháng nhuận | Giữ nguyên số tháng / cộng thêm 1 / quy về tháng trước-sau theo tiết khí | **Giữ nguyên số tháng thường** (`LunarInfo.month`, có cờ `leapMonth` riêng nhưng không cộng) |
| Số năm | Số địa chi (phổ biến) vs số năm rút gọn kiểu khác | Số địa chi 1–12 |
| Hào động phép hai số | (s1+s2) vs (s1+s2+giờ) mod 6 | Có cộng giờ (biến thể B) |

Cả ba setting đầu đều đã được spec mục 7.21–22 và 13 ghi nhận là "không có chuẩn tuyệt đối" —
đó là cách xử lý đúng: cho người dùng chọn và ghi rõ mặc định.

---

## 4. Luận quẻ Mai Hoa: Thể–Dụng, quẻ hỗ, quẻ biến

### 4.1. Xác định Thể và Dụng [TỔNG HỢP — quy tắc phổ biến]

- Quái **chứa hào động** = **Dụng** (sự việc/đối tượng được hỏi).
- Quái **không chứa hào động** = **Thể** (người hỏi/chủ thể).
- Hào động 1–3 → hạ quái là Dụng, thượng quái là Thể. Hào động 4–6 → ngược lại.

Cảnh báo nguồn: một số bản tóm tắt trên mạng ghi **ngược** quy tắc này
(quái chứa hào động là Thể). Nguồn đối chiếu thẳng văn bản Mai Hoa Dịch Số (quyển 1–2)
và đa số tài liệu nhập môn đều theo quy tắc trên; đảo Thể/Dụng là đảo toàn bộ kết luận sinh khắc.

### 4.2. Năm quan hệ sinh khắc Thể–Dụng [TỔNG HỢP — quy ước môn phái]

| Quan hệ | Đọc theo truyền thống |
|---|---|
| Dụng sinh Thể | Thuận, được trợ giúp |
| Thể khắc Dụng | Thuận, mình chế ngự được việc |
| Thể Dụng tỷ hòa | Thuận/bình hòa |
| Thể sinh Dụng | Hao tổn, mình phải bỏ ra |
| Dụng khắc Thể | Nghịch, bị việc chế ngự |

Lớp luận mở rộng thường xét thêm: sinh khắc của **quẻ hỗ** và **quẻ biến** đối với Thể
(diễn biến giữa chừng và kết cục), **vượng suy theo mùa/tháng** của hành Thể/Dụng,
và tượng quái. Mức độ áp dụng không thống nhất giữa các tài liệu. [TRANH CÃI ở lớp mở rộng]

### 4.3. Quẻ chủ — quẻ hỗ — quẻ biến [ĐÃ XÁC MINH về cách dựng]

- **Quẻ chủ** (quẻ gốc): quẻ lập được, tình trạng hiện tại.
- **Quẻ hỗ**: lấy hào **2-3-4** làm hạ quái, hào **3-4-5** làm thượng quái của quẻ chủ;
  đọc là diễn biến ẩn bên trong. (Quẻ thuần Càn/Khôn thì hỗ là chính nó.)
- **Quẻ biến**: đảo âm/dương **hào động** (dương→âm, âm→dương), năm hào còn lại giữ nguyên;
  đọc là chiều hướng về sau. App dựng đúng cách này (`MaiHoa.fromQuai`, `QueBienResolver`).
- Quan hệ phụ hay gặp trong tra cứu Kinh Dịch (không riêng Mai Hoa): **quẻ đối** (đảo cả 6 hào),
  **quẻ đảo/tổng** (lật ngược thứ tự hào). App chưa có.

### 4.4. Đọc lời quẻ/lời hào song song [TỔNG HỢP]

Ngoài luận Thể–Dụng, người đọc vẫn tra thoán từ của quẻ chủ, hào từ của hào động,
và thoán từ quẻ biến. Mai Hoa chính tông coi lời quẻ là tham khảo, sinh khắc Thể–Dụng là trục chính;
app hiện đi đường ngược lại (hiển thị văn bản Ngô Tất Tố của quẻ gốc + quẻ biến, chưa luận Thể–Dụng) —
đó là lựa chọn sản phẩm, cần ý thức rõ khi viết mô tả tính năng.

---

## 5. Đối chiếu app Tinh Quẻ đang làm gì [ĐÃ XÁC MINH trên code, 2026-12-09]

### 5.1. Đã có

| Hạng mục | Thực tế trong repo |
|---|---|
| Gieo Mai Hoa theo giờ | `lib/kinhdich/logic/mai_hoa.dart` — đúng công thức mục 3.2, dư 0 → 8/6, bảng Tiên Thiên đúng |
| Gieo 2 số | `so_ngau_nhien.dart` — biến thể B (cộng giờ chi vào hào động), chặn số < 1 |
| Âm lịch | `lunar_service.dart` dùng `vnlunar` (thuật toán Hồ Ngọc Đức, múi +7); setting Tết/Lập Xuân, Tý khuya |
| Quẻ biến | Đảo hào động → tra King Wen; màn kết quả hiện quẻ gốc (đánh dấu hào động) + quẻ biến |
| Văn bản 64 quẻ | `assets/data/kinh_dich/ngtt/que_01..64.json`: thoán từ, thoán truyện, tượng truyện, hào từ + tượng hào, Văn ngôn (chỉ Kiền/Khôn), các tầng giải nghĩa Trình Di / Chu Hy / tiên Nho. Đếm thật: 62 quẻ × 6 hào + Kiền 7 mục (gồm Dụng Cửu `n=7`) + Khôn 7 mục (gồm Dụng Lục `n=8`) = **386 mục hào**, không mục nào thiếu dịch nghĩa |
| Khung 64 quẻ | `que_64_vi.json`: đủ 64 quẻ, binary duy nhất 64, King Wen 1–64; `giaiThuong` (dịch nghĩa thoán từ) và `giaiImage` (tượng) không rỗng |
| Test | `mai_hoa_test.dart` (ví dụ Độn 33→Lữ 56, dư 0), `so_ngau_nhien_test.dart`, `que_bien_test.dart`, `ngtt_data_test.dart`… |

### 5.2. Chưa có / khoảng trống so với Mai Hoa truyền thống

- **Không có Thể–Dụng, ngũ hành sinh khắc, quẻ hỗ** trong `lib/kinhdich/` (grep không thấy
  `theDung`/`nguHanh`/`hoQue` hay tương đương). Đây là trục luận chính của Mai Hoa (mục 4)
  nhưng app chưa triển khai; phần luận hiện dựa vào văn bản Ngô Tất Tố + AI luận giải sâu.
- `que_64_vi.json` trên đĩa hiện tại: trường `hao` rỗng cho cả 64 quẻ và `luanGiai` là
  **placeholder** "(Chưa có đoạn luận giải tổng hợp…)" cho cả 64 quẻ — tức bản asset hiện tại
  **không còn chứa text tinix**. Nhưng `tools/build_kinh_dich_data.py` vẫn đọc
  `data_sources/interpretations.js` (tinix) + `iching_wilhelm_translation.js` để sinh lại asset;
  hai file đó hiện **không có** trong `data_sources/` (chỉ còn `kinh_dich_ngo_tat_to.md`),
  nên chạy lại script lúc này sẽ lỗi thiếu file. Màn Credits vẫn liệt kê tinix + Wilhelm–Baynes.
  → Trạng thái dữ liệu và script/credits đang lệch nhau; cần một quyết định dọn dẹp (ngoài phạm vi tài liệu này).
- Chưa có phép ba số, lập quẻ theo vật/âm thanh/chữ; nút Random sinh số bằng máy (xem 3.3).

---

## 6. Nguồn văn bản và bản quyền

### 6.1. Ngô Tất Tố — Kinh Dịch dịch giải

- Ngô Tất Tố (1893 – **20/04/1954**); bản *Kinh Dịch* chú giải hoàn thành **1953**. [ĐÃ XÁC MINH — nhiều nguồn tiểu sử khớp]
- Nội dung bản dịch giải trong app (theo `data_sources/kinh_dich_ngo_tat_to.md`):
  lời kinh (thoán từ, thoán truyện, tượng truyện, hào từ, tượng hào; Kiền/Khôn thêm Dụng Cửu/Dụng Lục và Văn ngôn)
  với nguyên văn Hán + dịch âm + dịch nghĩa, kèm giải nghĩa Trình Di (Truyện), Chu Hy (Bản Nghĩa),
  lời bàn tiên Nho. Nguồn chép ghi là bản số hóa trên AnyFlip (bản TVE-4U);
  hai chỗ thiếu trong bản số hóa đã ghi rõ tại chỗ (tượng hào 5 quẻ Đại Quá bổ sung theo lời kinh chuẩn;
  tượng hào 2 quẻ Vị Tế chỉ ghi lời kinh chuẩn để tham khảo).
- **Thời hạn bảo hộ:** Luật Sở hữu trí tuệ Việt Nam, Điều 27 khoản 2 điểm b: tác phẩm văn học
  được bảo hộ quyền tài sản suốt đời tác giả + **50 năm tiếp theo năm tác giả chết**,
  chấm dứt 24h ngày 31/12 của năm cuối → với năm mất 1954, quyền tài sản hết hạn **31/12/2004**.
  Ở các nước theo chuẩn đời + 70 năm cũng đã hết (31/12/2024). Kết luận thực dụng:
  **văn bản của chính Ngô Tất Tố đã thuộc phạm vi công cộng về quyền tài sản**. [ĐÃ XÁC MINH về mốc luật + năm mất]
- Lưu ý còn lại: (a) quyền nhân thân về đặt tên/đứng tên/bảo vệ toàn vẹn tác phẩm được bảo hộ
  **vô thời hạn** ở Việt Nam — vẫn phải ghi tên tác giả, không xuyên tạc; (b) một **ấn bản cụ thể**
  (biên tập, chú thích bổ sung, trình bày, bản số hóa của nhà xuất bản/đơn vị số hóa) có thể mang
  quyền riêng của người biên soạn/số hóa — hết hạn của tác giả gốc không tự động xóa quyền của lớp biên tập sau này;
  (c) app đang giữ asset ngtt ngoài git (`.gitignore`) dù ghi "public domain" trong Credits —
  đó là lựa chọn thận trọng của dự án, không phải yêu cầu của giấy phép.

### 6.2. tinix-bazi-pro (sadboid4) — không LICENSE

- Repo GitHub **không có file LICENSE** (license: null) — đã kiểm chứng ở vòng phản biện của dự án
  (spec mục 9) và ghi trong Credits. Theo nguyên tắc mặc định của GitHub/luật bản quyền:
  **không có giấy phép = tác giả giữ mọi quyền**; được xem và fork trên GitHub không đồng nghĩa
  được sao chép/phân phối/tạo bản phái sinh; **ghi credit không thay thế giấy phép**.
- Quyết định của dự án (spec mục 7.19): giữ cho **bản cá nhân trong vòng tin cậy**,
  `data_sources/` ngoài git, không phát hành công khai. Cần nói thẳng: đây là **chấp nhận rủi ro**,
  không phải quyền được cấp. Muốn phát hành: bỏ/tự viết lại phần luận giải đó hoặc xin phép tác giả.
- Hiện trạng: asset trên đĩa đã là placeholder (mục 5.2), nhưng script sinh asset vẫn phụ thuộc nguồn này.

### 6.3. Wilhelm–Baynes — còn bản quyền

- Richard Wilhelm dịch Hán → Đức, *I Ging* xuất bản **1924**; ông mất **1930** →
  bản tiếng Đức đã hết hạn ở chuẩn đời + 70 (từ 2001).
- Cary F. Baynes dịch Đức → Anh, *The I Ching, or Book of Changes* xuất bản **1950**
  (Bollingen/Pantheon, lời tựa Jung); bà mất **1977**. Bản dịch là tác phẩm phái sinh có quyền riêng:
  - Chuẩn đời + 70: bảo hộ tới hết **2047**, vào phạm vi công cộng từ 01/01/2048.
  - Mỹ (tác phẩm xuất bản 1950, nếu gia hạn đúng): 95 năm từ năm xuất bản → tới hết **2045**,
    công cộng từ 01/01/2046 — đây là gốc của con số "~2046" ghi trong spec của dự án.
  - Dù theo mốc nào, **hiện tại vẫn còn bản quyền**; đã có trường hợp nhà xuất bản
    (Princeton, giữ quyền Bollingen) gửi yêu cầu gỡ text Wilhelm–Baynes khỏi website.
- Hệ quả cho app: repo `adamblvck/iching-wilhelm-dataset` gắn MIT chỉ bao **phần đóng gói**,
  không cấp quyền cho text Baynes bên trong. Bản dịch tiếng Việt `giaiThuong` của dự án
  (`translations/que_64_giai_thuong_vi.json`) ghi rõ nền là Wilhelm–Baynes đối chiếu Hán văn —
  bản dịch phái sinh từ một bản còn quyền vẫn mang rủi ro khi phát hành công khai,
  dù file dịch do chính chủ nhân viết. Đường sạch đã ghi trong spec: chuyển nền sang
  **James Legge (1882, bản 2 1899 — phạm vi công cộng)** hoặc dịch thẳng từ Hán văn cổ
  (Chu Dịch nguyên văn thuộc phạm vi công cộng; dataset opencosmos-ai/iching gắn CC0).

### 6.4. Bảng nguồn — giấy phép — được phép dùng

| Nguồn | Nội dung dùng trong app | Giấy phép / tình trạng | Được phép dùng thế nào |
|---|---|---|---|
| Chu Dịch nguyên văn Hán (qua opencosmos-ai/iching) | Đối chiếu khi dịch; có Dụng Cửu/Dụng Lục | Văn bản cổ công cộng; dataset **CC0** | Tự do dùng, kể cả thương mại; ghi nguồn là phép lịch sự |
| Ngô Tất Tố, *Kinh Dịch* dịch giải (1953) | Toàn bộ 4 tab nội dung 64 quẻ (asset ngtt) | Tác giả mất 1954; quyền tài sản hết hạn 31/12/2004 (VN, đời+50) | Dùng tự do về quyền tài sản; **vẫn ghi tên tác giả**, không xuyên tạc; cẩn trọng quyền của ấn bản/bản số hóa cụ thể |
| nhatnguyet/64-que-kinh-dich (Hugging Face) | Tên quẻ, tên Hán, binary, quái trên/dưới, tượng; sinh bảng King Wen | **CC BY 4.0** | Dùng cả thương mại, **bắt buộc ghi credit** "Nhat Nguyệt, CC BY 4.0" |
| sadboid4/tinix-bazi-pro | Luận giải tiếng Việt theo quẻ (`luanGiai`) — asset hiện tại đã placeholder | **Không LICENSE** = giữ mọi quyền | **Không có quyền sao chép/phân phối**; dự án chỉ chấp nhận rủi ro cho bản cá nhân, ngoài git; phát hành phải bỏ/tự viết/xin phép |
| adamblvck/iching-wilhelm-dataset (text Wilhelm–Baynes 1950) | Nền dịch `giaiThuong`; đối chiếu nghĩa hào | MIT cho đóng gói; **text Baynes còn bản quyền** (~2046 Mỹ / hết 2047 đời+70) | Chỉ đối chiếu tại máy cho bản cá nhân theo quyết dự án; không ghi text tiếng Anh vào file tracked; phát hành phải đổi nền Legge/Hán văn |
| James Legge, *The Yî King* (1882/1899) | Chưa dùng — phương án thay thế khi phát hành | Phạm vi công cộng | Tự do dùng |
| vnlunar (package Dart) | Âm lịch Việt múi +7 | BSD-3-Clause | Dùng tự do, giữ thông báo bản quyền/giấy phép |
| Bản dịch VI của chủ nhân (`translations/…`) | `giaiThuong` tiếng Việt | Của chủ nhân, nhưng phái sinh từ nền Baynes | Commit được theo quyết dự án; rủi ro phái sinh còn khi phát hành (xem 6.3) |

---

## 7. Tóm tắt kết luận cho Tinh Quẻ

1. **Công thức lập quẻ của app đúng** với cách trình bày phổ biến (giờ: chia 8/8/6, số Tiên Thiên,
   dư 0 → 8/6; ví dụ Độn 33 hào 5 → Lữ 56 tính tay khớp). Các điểm khác phái
   (Tết/Lập Xuân, Tý khuya, tháng nhuận, hào động phép hai số) đã có setting hoặc ghi rõ quy ước — giữ cách đó.
2. **Phần luận Mai Hoa đặc trưng (Thể–Dụng, ngũ hành sinh khắc, quẻ hỗ) chưa có trong app.**
   Nếu bổ sung, dùng quy tắc mục 4.1 (quái chứa hào động = Dụng) và bảng mục 4.2;
   ghi nhãn là quy ước môn phái.
3. **Văn bản Ngô Tất Tố dùng được** (quyền tài sản đã hết hạn từ 2005 ở Việt Nam),
   với điều kiện ghi tên tác giả và lưu ý quyền của ấn bản/số hóa cụ thể.
4. **Hai nguồn rủi ro khi phát hành công khai:** tinix (không giấy phép — ghi credit không đủ)
   và Wilhelm–Baynes (còn bản quyền; MIT của dataset đóng gói không bao text).
   Đường sạch: Legge 1899 / Hán văn CC0 + tự viết luận giải.
5. **Lệch trạng thái cần dọn:** asset `que_64_vi.json` hiện là placeholder không còn tinix,
   nhưng script sinh asset + Credits vẫn theo nguồn cũ và file nguồn tinix/Wilhelm không còn trong `data_sources/`.

## Nguồn tham khảo chính

Trong repo: `docs/superpowers/specs/2026-11-29-app-tinh-que-design.md` mục 7–9, 13;
`docs/superpowers/plans/2026-12-01-tinhque-phase2a-lao-hoa.md`, `…phase2b-ngo-tat-to.md`;
`lib/kinhdich/logic/mai_hoa.dart`, `so_ngau_nhien.dart`, `lunar_service.dart`, `que_bien.dart`;
`data_sources/kinh_dich_ngo_tat_to.md` (mở đầu); `.gitignore`.

Web (truy cập 2026-12-09, chỉ đọc):

- Mai Hoa Dịch số — Wikipedia tiếng Việt: https://vi.wikipedia.org/wiki/Mai_Hoa_D%E1%BB%8Bch_s%E1%BB%91
- Lập quẻ Mai Hoa theo năm tháng ngày giờ âm lịch — Nhật Nguyệt: https://nhatnguyet.org/kien-thuc/bai-viet/lap-que-mai-hoa-theo-nam-thang-ngay-gio-am-lich-4f2b42
- Thể và Dụng trong Mai Hoa Dịch Số — Nhật Nguyệt: https://nhatnguyet.org/kien-thuc/bai-viet/mai-hoa-dich-so-the-dung-va-nam-quan-he-sinh-khac-4c31fc
- Mai Hoa Dịch Số: Thể Dụng, quẻ hỗ — vugioi.com: https://vugioi.com/bai-viet/mai-hoa-dich-so-the-dung-que-ho-que-bien
- Gieo quẻ theo số: hai số, ba số — vugioi.com: https://Vugioi.com/bai-viet/gieo-que-theo-so-hai-so-ba-so-va-so-dong-tam
- Tiên thiên hậu thiên đồ quái — vugioi.com: https://vugioi.com/bai-viet/tien-thien-hau-thien-do-quai
- Mai Hoa Dịch Số là gì, có thật do Thiệu Ung viết không — Nhật Nguyệt (bản EN): https://nhatnguyet.org/en/kien-thuc/bai-viet/mai-hoa-dich-so-la-gi-co-that-do-thieu-ung-viet-khong-927eea
- Ngô Tất Tố — Wikipedia tiếng Việt: https://vi.wikipedia.org/wiki/Ng%C3%B4_T%E1%BA%A5t_T%E1%BB%91
- Luật Sở hữu trí tuệ, Điều 27 (bản Wikisource): https://vi.wikisource.org/wiki/Lu%E1%BA%ADt_S%E1%BB%9F_h%E1%BB%AFu_tr%C3%AD_tu%E1%BB%87_Vi%E1%BB%87t_Nam_s%E1%BB%ADa_%C4%91%E1%BB%95i,_b%E1%BB%95_sung_2009/Ph%E1%BA%A7n_th%E1%BB%A9_hai/Ch%C6%B0%C6%A1ng_II
- Cary Baynes — Wikipedia tiếng Anh: https://en.wikipedia.org/wiki/Cary_Baynes
- Licensing a repository (không giấy phép = giữ mọi quyền) — GitHub Docs: https://docs.github.com/en/enterprise-server@3.12/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository
