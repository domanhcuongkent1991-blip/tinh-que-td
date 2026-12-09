# Nghiên cứu Tử Vi Đẩu Số Việt Nam — tài liệu tra cứu cho Tinh Quẻ

> Ngày lập: 2026-12-09. Phạm vi: quy tắc lập lá số, 12 cung, sao, tứ hóa/lưu hóa,
> diễn giải, khác biệt lối Việt/Trung, nguồn dữ liệu và giấy phép; đối chiếu với
> code hiện tại trong `lib/tuvi/`. Đây là tài liệu nghiên cứu, **không sửa code**.
>
> Tử Vi là hệ thống truyền thống/convention, không phải khoa học đã kiểm chứng.
> "Đã xác minh" trong tài liệu này nghĩa là *khớp nguồn/code/fixture đã kiểm*,
> không có nghĩa dự đoán đúng.

## 0. Cách đọc mức tin cậy

| Nhãn | Nghĩa |
|---|---|
| **[ĐÃ XÁC MINH]** | Đọc trực tiếp trong repo (code/test/ledger/asset) hoặc trang nguồn chính thức/giấy phép, có dẫn file/URL. |
| **[TỔNG HỢP]** | Kiến thức phổ thông của môn, tổng hợp từ nhiều nguồn thứ cấp; dùng để tra cứu, chưa đối chiếu từng câu với cổ tịch. |
| **[TRANH CÃI]** | Khác trường phái/dị bản sách; không có đáp án duy nhất. App phải *chọn một quy ước và ghi ledger*, không "sửa cho đúng tuyệt đối". |

Nguồn repo chính đã đọc: `lib/tuvi/logic/tuvi_engine.dart`,
`lib/tuvi/logic/quy_tac_viet.dart`, `lib/tuvi/model/{tuvi_input,tuvi_chart,ten_tieng_viet}.dart`,
`lib/tuvi/data/tuvi_dien_giai_loader.dart`, `lib/tuvi/pages/la_so_page.dart`,
`docs/ledger-quy-uoc.md` (Q1–Q7), `docs/superpowers/specs/2026-12-05-tuvi-design.md`,
`pubspec.yaml`, `assets/data/tuvi/dien_giai.json`, `tools/build_tuvi_dien_giai.py`,
`lib/core/data_credits/data_credits_page.dart`.

---

## 1. Kết luận nhanh

1. **[ĐÃ XÁC MINH] App không tự viết engine lõi.** `ziwei_core ^1.1.0` (kéo
   `ephemeris_lite`, MPL-2.0) tính phần lõi; lớp `QuyTacViet` phủ lên để sửa
   các điểm lệch lối Việt và tự an 12 sao engine không có. Model UI là
   `TuViChart` riêng, không lộ model của thư viện.
2. **[ĐÃ XÁC MINH] Lối Việt của app = một quy ước cụ thể, không phải "lối Việt
   duy nhất":** chuẩn đối chiếu là nhatnguyet 0.4.0 (fixture 12 ca, sau mở rộng
   14 ca) + lá mẫu tuvivietnam.vn; chỗ hai nguồn vênh nhau đã chốt trong
   `docs/ledger-quy-uoc.md` Q1–Q7 (giờ Tý, can cung, Khôi/Việt Canh–Tân,
   Lưu Hà Canh, Thiên Trù Quý…).
3. **[ĐÃ XÁC MINH] Bốn chốt lịch quan trọng:** GMT+7 cố định; giờ Tý 23:00–23:59
   mặc định *mở ngày mới* (`nextDay`, Q1 — khác lối nhatnguyet cổ); tháng nhuận
   tính như tháng trước (`asPrevious`); tứ hóa can Canh theo lối Việt
   (Thiên Đồng Hóa Khoa, Thái Âm Hóa Kỵ).
4. **[ĐÃ XÁC MINH] Diễn giải offline đợt 1 chỉ phủ 14 chính tinh:**
   `dien_giai.json` có 2.016 mục `m` = 14 sao × 12 chi × 12 cung, map 71 tên sao,
   nhưng `s` (nghĩa nền) rỗng; phụ tinh/tạp diệu bấm vào sẽ báo "Chưa có diễn
   giải cho sao này (đợt 1)". Nguồn: nhatnguyet/ziwei-knowledge, CC BY-NC 4.0.
5. **[ĐÃ XÁC MINH] Lưu hóa hiện chỉ là tứ hóa theo can năm xem** gắn nhãn
   `[L]/[Q]/[K]/[Kỵ]` lên sao; chưa có sao lưu (Lưu Lộc Tồn, Lưu Thiên Mã…),
   chưa có tiểu vận/lưu niên cung, phi hóa/tự hóa, cách cục tự động.
6. **[TRANH CÃI] Các điểm không nên tranh luận "đúng/sai" khi bảo trì:**
   tứ hóa Canh (và Mậu/Nhâm/Tân ở phái khác), giờ Tý muộn, tháng nhuận,
   Khôi/Việt tuổi Canh–Tân, Hỏa/Linh chiều đếm, can cung theo can năm hay
   can ngày, tiểu hạn vs lưu Thái Tuế. Xem §8 và ledger.
7. **[ĐÃ XÁC MINH — rủi ro giấy phép lớn nhất]** Dữ liệu diễn giải
   CC BY-NC 4.0 **cấm dùng thương mại**; trong khi repo có `LICENSE` Apache-2.0
   và mô tả "bản cá nhân". Nếu phát hành thu phí/quảng cáo/kiếm tiền, phải xin
   phép riêng hoặc thay dữ liệu. Ngoài ra màn Credits hiện **chưa có mục
   ziwei_core/ephemeris_lite (MPL-2.0)** — xem §10.3.

---

## 2. Đầu vào và quy tắc lập lá số

### 2.1. Đầu vào tối thiểu [TỔNG HỢP + ĐÃ XÁC MINH ở app]

Lá số xác định bởi: **năm–tháng–ngày–giờ sinh âm lịch + giới tính**.
Giới tính bắt buộc vì chiều đại vận và một số sao (Hỏa/Linh…) phụ thuộc
Âm/Dương Nam Nữ. App (`TuViInput`):

- Nhập dương lịch (mặc định) hoặc âm lịch (`laAmLich`, kèm cờ `thangNhuan`);
  âm → dương bằng `vnlunar` ở GMT+7, có kiểm tra khứ hồi.
- Giờ:phút 0–23/0–59; năm dương hỗ trợ 1900–2199; `namXem` mặc định năm hiện tại.
- Múi giờ **cố định GMT+7 cho toàn app** (`kMuiGioVi = 420` phút), không hỏi
  nơi sinh/múi giờ sinh. Hệ quả: người sinh ngoài Việt Nam hoặc sinh ở miền
  Nam trước 13/6/1975 (từng dùng GMT+8) sẽ lệch nếu nhập giờ đồng hồ địa
  phương nguyên văn — app hiện không cảnh báo việc này. **[ĐÃ XÁC MINH từ code;
  mốc lịch sử GMT+8 miền Nam là TỔNG HỢP, cần nguồn riêng nếu đưa vào UI.]**

12 giờ chi (giờ đồng hồ địa phương): Tý 23–01, Sửu 01–03, Dần 03–05, Mão 05–07,
Thìn 07–09, Tỵ 09–11, Ngọ 11–13, Mùi 13–15, Thân 15–17, Dậu 17–19, Tuất 19–21,
Hợi 21–23. **[TỔNG HỢP]**

### 2.2. Các bước lập lá [TỔNG HỢP; app ủy quyền cho ziwei_core]

1. **Đổi dương → âm** theo lịch Việt Nam (GMT+7); xác định can chi năm/tháng/
   ngày/giờ, Âm/Dương của can năm.
2. **An cung Mệnh:** khởi Dần = tháng Giêng, đếm thuận tới tháng sinh; từ đó
   coi là giờ Tý, đếm **nghịch** tới giờ sinh → cung Mệnh.
   **Cung Thân:** cùng điểm tháng, đếm **thuận** theo giờ sinh. Thân chỉ rơi
   vào Mệnh/Phu Thê/Tài Bạch/Thiên Di/Quan Lộc/Phúc Đức.
3. **An 12 cung chức năng** đếm nghịch từ Mệnh (xem §3); gán **can cho từng
   cung** bằng ngũ hổ độn từ can năm (Dần khởi: Giáp/Kỷ→Bính, Ất/Canh→Mậu,
   Bính/Tân→Canh, Đinh/Nhâm→Nhâm, Mậu/Quý→Giáp; rồi +1 can mỗi cung).
   App chốt cách này ở ledger Q2. **[ĐÃ XÁC MINH]**
4. **Định ngũ hành cục** từ nạp âm can chi cung Mệnh: Thủy Nhị (2), Mộc Tam (3),
   Kim Tứ (4), Thổ Ngũ (5), Hỏa Lục (6). Số cục dùng để an Tử Vi và tuổi khởi
   đại vận. Phân biệt với **nạp âm bản Mệnh** (theo can chi *năm* sinh) — app
   tính riêng bằng bảng 30 cặp trong `quy_tac_viet.dart`.
5. **An sao Tử Vi** theo cục + ngày sinh âm (bảng tra/phép chia ngày cho số
   cục, điều chỉnh tiến/lùi theo số bù); **Thiên Phủ** đối xứng với Tử Vi qua
   trục Dần–Thân; 12 chính tinh còn lại an theo khoảng cách cố định hai nhóm
   Bắc Đẩu/Nam Đẩu (§4.1).
6. **An phụ tinh/tạp diệu** theo can năm, chi năm, tháng, ngày, giờ sinh
   (mỗi sao một công thức đếm); **Tuần/Triệt** theo can chi năm; ba vòng
   Tràng Sinh/Bác Sỹ/Thái Tuế (§4.4).
7. **Tứ hóa** theo can năm sinh (§5); **đại vận** 10 năm/chặng khởi từ cung
   Mệnh ở tuổi = số cục, chiều thuận nếu Dương Nam/Âm Nữ, nghịch nếu
   Âm Nam/Dương Nữ (§6).
8. **Chủ Mệnh/Chủ Thân** tra theo chi năm/cung Thân (app lấy từ catalog
   `ziwei_core`: `lifeMaster`/`bodyMaster`).

### 2.3. App đang cấu hình engine thế nào [ĐÃ XÁC MINH]

`lapZiweiCore()` trong `tuvi_engine.dart`:

```dart
ratHourMode: tyMoNgayMoi ? RatHourMode.nextDay : RatHourMode.currentDay
leapMonthStrategy: LeapMonthStrategy.asPrevious
calendarOptions: CalendarOptions(mode: localAstronomical, utcOffsetMinutes: 420)
rules: ZiweiRuleSelection(sihua: {'geng': 'option2'}) // tứ hóa Canh lối Việt
```

Sau đó `TuViEngine.lap()` ghi đè/tự an theo nhatnguyet (chi tiết §4.5, §8.3),
gắn độ sáng 5 mức, tứ hóa, đại vận, tứ hóa lưu, rồi dựng `TuViChart`
(12 cung index theo chi Tý=0…Hợi=11, mỗi cung có can, `chiCung` 0=Mệnh,
cờ Thân/Tuần/Triệt, tuổi bắt đầu đại vận, danh sách sao).

Kiểm chứng đã ghi trong repo: khớp fixture nhatnguyet 12 ca (144/144 ô cho
12 sao tự an), đối chiếu 3 lá tuvivietnam.vn, `flutter test` 269/269 tại
2026-12-07 (ledger). **[ĐÃ XÁC MINH là ghi chép trong repo; nghiên cứu này
không chạy lại test.]**

---

## 3. Mười hai cung

Thứ tự đếm **nghịch** từ Mệnh (app: `tenCung` trong `ten_tieng_viet.dart`;
`chiCung = (cungMenh - chi + 12) % 12`). Ý nghĩa tóm tắt là **[TỔNG HỢP]**
theo lối Tam Hợp phổ biến ở Việt Nam:

| # | Cung | Lĩnh vực thường luận | Cung đối (xung chiếu) |
|---|---|---|---|
| 0 | Mệnh | bản thân, tính cách, diện mạo, nền tảng đời người | Thiên Di |
| 1 | Huynh Đệ | anh chị em, bạn thân ngang hàng | Nô Bộc |
| 2 | Phu Thê | hôn nhân, bạn đời | Quan Lộc |
| 3 | Tử Tức | con cái, cấp dưới/sản phẩm tạo ra | Điền Trạch |
| 4 | Tài Bạch | tiền bạc, cách kiếm/giữ tiền | Phúc Đức |
| 5 | Tật Ách | sức khỏe, bệnh tật, tai ách | Phụ Mẫu |
| 6 | Thiên Di | ra ngoài, môi trường xã hội, di chuyển | Mệnh |
| 7 | Nô Bộc (Giao Hữu) | bạn bè, cấp dưới, người giúp việc | Huynh Đệ |
| 8 | Quan Lộc (Sự Nghiệp) | công việc, địa vị | Phu Thê |
| 9 | Điền Trạch | nhà đất, tài sản cố định, gia đình gốc | Tử Tức |
| 10 | Phúc Đức | phúc phần, tinh thần, hưởng thụ, tổ tiên | Tài Bạch |
| 11 | Phụ Mẫu | cha mẹ, bề trên, giấy tờ/pháp lý (mở rộng hiện đại) | Tật Ách |

Ghi chú tra cứu:

- **Cung Thân** không phải cung thứ 13; là một trong 6 cung trên được đánh dấu
  thêm, thường luận là phần "thân thể/hành động nửa đời sau" bổ sung cho Mệnh.
  App tô nền ô Thân + nhãn "Thân". **[TỔNG HỢP + ĐÃ XÁC MINH hiển thị]**
- **Tam hợp:** Mệnh–Tài Bạch–Quan Lộc; Huynh Đệ–Tật Ách–Điền Trạch;
  Phu Thê–Thiên Di–Phúc Đức; Tử Tức–Nô Bộc–Phụ Mẫu. Cùng **xung chiếu**
  (cung đối) và **giáp cung** (hai cung kề) tạo khung đọc "tam phương tứ
  chính" của phái Tam Hợp. App hiện **chưa** tự gom tam hợp/xung chiếu khi
  diễn giải. **[TỔNG HỢP]**
- Tên gọi biến thể: Nô Bộc ↔ Giao Hữu, Quan Lộc ↔ Sự Nghiệp, Phúc Đức ↔
  Phúc Phần. App dùng Nô Bộc/Quan Lộc/Phúc Đức. **[ĐÃ XÁC MINH]**

---

## 4. Sao: chính tinh, phụ tinh, tạp diệu, vòng

### 4.1. Mười bốn chính tinh [TỔNG HỢP; danh sách ĐÃ XÁC MINH trong code]

Hai nhóm an theo Tử Vi/Thiên Phủ:

- **Bắc Đẩu (theo Tử Vi, đếm nghịch có cách quãng):** Tử Vi, Thiên Cơ,
  (cách 1) Thái Dương, Vũ Khúc, Thiên Đồng, (cách 2) Liêm Trinh.
- **Nam Đẩu (theo Thiên Phủ, đếm thuận):** Thiên Phủ, Thái Âm, Tham Lang,
  Cự Môn, Thiên Tướng, Thiên Lương, Thất Sát, (cách 3) Phá Quân.

Tính chất một dòng (chỉ để tra nhanh, không thay diễn giải theo cung/độ sáng):

| Sao | Nét chính thường gán |
|---|---|
| Tử Vi | đế vương, tổ chức, thể diện, làm chủ |
| Thiên Cơ | trí tuệ, mưu lược, biến động, máy móc |
| Thái Dương | quang minh, danh tiếng, nam giới/cha, cho đi |
| Vũ Khúc | tài tinh cứng, tiền bạc, quyết đoán, cô độc |
| Thiên Đồng | phúc tinh, hưởng thụ, ôn hòa, trẻ con |
| Liêm Trinh | đào hoa + tù tinh, tình cảm, pháp lý, giam hãm |
| Thiên Phủ | kho tàng, bảo thủ, giữ của, bao dung |
| Thái Âm | điền sản/tài sản tích lũy, nữ giới/mẹ, tĩnh |
| Tham Lang | dục vọng, đào hoa, tài nghệ, giao tế |
| Cự Môn | khẩu thiệt, ám tinh, tranh luận, nghiên cứu |
| Thiên Tướng | ấn tinh, phò tá, công bằng, ăn mặc |
| Thiên Lương | ấm tinh, che chở, y dược, nguyên tắc |
| Thất Sát | tướng tinh, sát phạt, độc lập, biến động lớn |
| Phá Quân | hao tinh, phá cũ dựng mới, xung động |

**Độ sáng:** lối Việt phổ biến dùng 5 mức **Miếu (M) > Vượng (V) > Đắc (Đ) >
Bình (B) > Hãm (H)** theo chi đóng. App dùng bảng 14×12 của nhatnguyet
(`doSongChinhTinh`), chỉ gắn cho chính tinh; `ziwei_core` gốc có thang 7 mức
nên lớp phủ thay hẳn. **[ĐÃ XÁC MINH]** Một số sách/phái Trung dùng thêm mức
"Lợi/Nhàn/Bất" — khác thang, không so trực tiếp được. **[TRANH CÃI/thang đo]**

**Vô chính diệu:** cung không có chính tinh thì mượn chính tinh cung xung
chiếu để luận (có giảm lực, tùy phái). App không đánh dấu/mượn sao tự động;
diễn giải đợt 1 cũng không có mục cho trường hợp này. **[TỔNG HỢP + ĐÃ XÁC MINH thiếu]**

### 4.2. Phụ tinh chính [ĐÃ XÁC MINH danh sách trong `_loaiSao`]

App xếp 14 sao sau là `phuTinh` từ catalog engine:

- **Thuận/cát:** Tả Phù, Hữu Bật (theo tháng), Văn Xương, Văn Khúc (theo giờ),
  Thiên Khôi, Thiên Việt (theo can năm), Lộc Tồn (theo can năm),
  Thiên Mã (theo chi năm, chỉ ở Dần/Thân/Tỵ/Hợi).
- **Hung/sát:** Kình Dương (trước Lộc Tồn 1 cung), Đà La (sau Lộc Tồn 1 cung),
  Hỏa Tinh, Linh Tinh (theo chi năm + giờ + Âm Dương Nam Nữ — app ghi đè),
  Địa Không, Địa Kiếp (theo giờ).

Ngoài ra 12 sao app tự an cũng xếp `phuTinh` theo nhatnguyet (§4.5), kể cả
Hoa Cái/Kiếp Sát/Lưu Hà/Địa Võng mà sách khác có thể xếp tạp diệu — đây là
quy ước phân loại của nguồn, không phải lỗi. **[ĐÃ XÁC MINH ghi chú trong code]**

### 4.3. Tạp diệu [ĐÃ XÁC MINH danh sách tên trong `tenSao`]

Các sao còn lại engine an mà app hiển thị, gồm (không liệt kê hết ~40):
Hồng Loan, Thiên Hỷ, Đào Hoa, Thiên Diêu, Thiên Hình, Tam Thai, Bát Tọa,
Ân Quang, Thiên Quý*, Thai Phụ, Phong Cáo, Thiên Tài, Thiên Thọ, Long Trì,
Phượng Các, Cô Thần, Quả Tú, Thiên Không, Thiên Thương, Thiên Sứ, Thiên Khốc,
Thiên Hư, Thiên Quan, Thiên Phúc, Thiên Trù*, Giải Thần*, Phá Toái,
Thiên Đức, Nguyệt Đức. (* = vị trí được lớp Việt ghi đè hoặc đối chiếu riêng.)

App **loại bỏ** khỏi lá: Âm Sát, Thiên Nguyệt (minor), Phi Liêm (đứng riêng),
Niên Giải, Thiên Vu, Đại Hao đứng riêng (vì Đại Hao đúng là ở vòng Bác Sỹ),
và toàn bộ vòng Tướng Quân (`*_jiangqian12`) — vì nhatnguyet/lá mẫu không an.
**[ĐÃ XÁC MINH: `keyKhongDung` + lọc `_jiangqian12` trong engine.]**
Lưu ý tên trùng truyền thống: Hoa Cái/Kiếp Sát vừa là sao đứng riêng vừa có
trong vòng Tướng Quân; Quan Phủ (vòng Bác Sỹ) khác Quan Phù (vòng Thái Tuế)
— ledger Q5 đã xử lý chép thiếu dấu trên ảnh mẫu.

**Tuần/Triệt:** không phải sao thường; là hai cung bị "không vong" theo can
chi năm (Tuần Trung Không Vong, Triệt Lộ Không Vong), thường luận làm giảm/
chặn lực sao trong cung, mạnh yếu tùy phái và vị trí (đặc biệt Mệnh/Thân/đại
vận). App chỉ đánh dấu nhãn Tuần/Triệt trên ô cung, không tự luận. **[TỔNG HỢP + ĐÃ XÁC MINH]**

### 4.4. Ba vòng 12 sao [ĐÃ XÁC MINH]

| Vòng | Khởi điểm/chiều (tóm tắt) | 12 sao |
|---|---|---|
| Tràng Sinh | theo cục, chiều theo Âm Dương Nam Nữ | Tràng Sinh, Mộc Dục, Quan Đới, Lâm Quan, Đế Vượng, Suy, Bệnh, Tử, Mộ, Tuyệt, Thai, Dưỡng |
| Bác Sỹ | tại Lộc Tồn, chiều theo Âm Dương Nam Nữ | Bác Sỹ, Lực Sĩ, Thanh Long, Tiểu Hao, Tướng Quân, Tấu Thư, Phi Liêm, Hỷ Thần, Bệnh Phù, Đại Hao, Phục Binh, Quan Phủ |
| Thái Tuế | tại chi năm, đếm thuận | Thái Tuế, Thiếu Dương, Tang Môn, Thiếu Âm, Quan Phù, Tử Phù, Tuế Phá, Long Đức, Bạch Hổ, Phúc Đức, Điếu Khách, Trực Phù |

App xếp cả ba vòng vào `LoaiSao.vong`; vòng Tràng Sinh dùng key trần nên phải
liệt kê tường minh (`vongTrangSinh`) — đã sửa lỗi rơi xuống tạp diệu 2026-12-06.

### 4.5. Lớp quy tắc Việt ghi đè/tự an [ĐÃ XÁC MINH]

Ghi đè vị trí engine: Hỏa Tinh/Linh Tinh (khởi theo chi năm, chiều theo
Âm Dương Nam Nữ), Giải Thần `= (10 − chi năm) % 12`, Thiên Khôi/Thiên Việt
(bảng nhatnguyet, Việt = `(8 − Khôi) % 12`), Thiên Trù (bảng Tân Biên).

Tự an 12 sao engine không có (công thức nhatnguyet 0.4.0 trong
`tuvi_engine.dart`): Thiên Quý, Đẩu Quân, Quốc Ấn (Lộc Tồn+8), Đường Phù
(Lộc Tồn−7), Thiên Giải, Địa Giải, Thiên Y, Thiên La (luôn Thìn),
Lưu Niên Văn Tinh, Lưu Hà, Hoa Cái, Kiếp Sát, Địa Võng (luôn Tuất).
Tên ở `tenSaoTuAn`; tổng tên sao map được: 123 key catalog (115 sao natal +
8 sao lưu `flow_*`; comment đầu map ghi 119 là số cũ) + 12 key tự an
(một phần bị lọc như §4.3 nên số sao hiện trên lá ít hơn).

---

## 5. Tứ hóa và lưu hóa

### 5.1. Tứ hóa sinh năm [ĐÃ XÁC MINH bảng app]

Tứ hóa không phải sao độc lập; là trạng thái Hóa Lộc/Hóa Quyền/Hóa Khoa/
Hóa Kỵ gắn lên sao theo **can năm sinh**. Bảng app (`tuHoaTheoCan`, thứ tự
Lộc–Quyền–Khoa–Kỵ):

| Can | Lộc | Quyền | Khoa | Kỵ |
|---|---|---|---|---|
| Giáp | Liêm Trinh | Phá Quân | Vũ Khúc | Thái Dương |
| Ất | Thiên Cơ | Thiên Lương | Tử Vi | Thái Âm |
| Bính | Thiên Đồng | Thiên Cơ | Văn Xương | Liêm Trinh |
| Đinh | Thái Âm | Thiên Đồng | Thiên Cơ | Cự Môn |
| Mậu | Tham Lang | Thái Âm | Hữu Bật | Thiên Cơ |
| Kỷ | Vũ Khúc | Tham Lang | Thiên Lương | Văn Khúc |
| **Canh** | **Thái Dương** | **Vũ Khúc** | **Thiên Đồng** | **Thái Âm** |
| Tân | Cự Môn | Thái Dương | Văn Khúc | Văn Xương |
| Nhâm | Thiên Lương | Tử Vi | Tả Phù | Vũ Khúc |
| Quý | Phá Quân | Cự Môn | Thái Âm | Tham Lang |

Ý nghĩa tra nhanh **[TỔNG HỢP]**: Lộc = tài lộc/duyên/cơ hội; Quyền = quyền
lực/chủ động/áp lực; Khoa = danh tiếng/học vấn/che chở, hóa giải; Kỵ = trở
ngại/chấp niệm/hao tổn, điểm nghẽn. Luận thật phải xét sao nào hóa, ở cung
nào, độ sáng, tam hợp/xung chiếu, Tuần/Triệt, đại vận/lưu niên chồng lên.

### 5.2. Dị bản tứ hóa [TRANH CÃI]

- **Can Canh** là điểm vênh nổi tiếng nhất: lối Việt Tân Biên/app dùng
  Nhật–Vũ–Đồng–Âm (Kỵ Thái Âm); nhiều sách/phái Trung Châu dùng
  Nhật–Vũ–Âm–Đồng (Kỵ Thiên Đồng), hoặc Thiên Phủ Hóa Khoa–Thiên Đồng
  Hóa Kỵ (khẩu quyết Vương Đình Chi). Nguồn nhatnguyet cũng ghi nhận cả hai
  dị bản trong sách và giữ Đồng Khoa–Âm Kỵ cho tiện ích của họ.
- **Can Mậu:** app Hữu Bật Hóa Khoa; Vương Đình Chi: Thái Dương Hóa Khoa.
  **Can Nhâm:** app Tả Phù Hóa Khoa; Vương Đình Chi: Thiên Phủ Hóa Khoa.
  **Can Tân** cũng được một số nguồn xếp vào nhóm tranh cãi.
- Hệ quả: đổi bảng tứ hóa là đổi toàn bộ luận giải Kỵ/Khoa; app đã khóa bằng
  `sihua: {'geng': 'option2'}` + bảng riêng, không đổi tùy tiện.

### 5.3. Lưu hóa, đại vận hóa, phi hóa [TỔNG HỢP + trạng thái app]

- **Lưu niên tứ hóa:** lấy can của năm xem, gắn tứ hóa lên cùng bảng sao.
  App làm đúng phần này: nếu `namXem != năm sinh âm`, tính
  `canXem = (namXem + 6) % 10`, tra `tuHoaTheoCan`, hiển thị nhãn lưu.
  Chưa xét: năm xem tính theo Tết âm hay 1/1 dương (app dùng số năm dương
  nhập vào), điệp Lộc/điệp Kỵ với tứ hóa sinh năm/đại vận.
- **Sao lưu:** Lưu Lộc Tồn/Kình/Đà/Khôi/Việt/Xương/Khúc/Thiên Mã theo can/chi
  năm xem; Lưu Thái Tuế tại chi năm xem. Catalog engine có 8 key `flow_*`
  và tên Việt đã map, nhưng app **chưa an/hiển thị**. **[ĐÃ XÁC MINH]**
- **Đại vận tứ hóa:** lấy can cung đại vận để phi hóa cho 10 năm đó.
  App chưa làm.
- **Phi hóa/tự hóa/lai nhân cung (phái Tứ Hóa/Khâm Thiên):** lấy can từng
  cung phi tứ hóa sang cung khác, truy nguồn Hóa Kỵ… App chưa làm; đây là
  hệ luận giải khác phái Tam Hợp, không nên trộn nửa vời vào diễn giải đợt 1.

---

## 6. Đại vận, tiểu vận, lưu niên

- **Đại vận [TỔNG HỢP; app ĐÃ XÁC MINH có]:** 12 chặng × 10 năm, khởi tại
  cung Mệnh từ tuổi = số cục (tuổi âm: năm xem − năm sinh âm + 1), đi thuận
  (Dương Nam/Âm Nữ) hoặc nghịch (Âm Nam/Dương Nữ) qua các cung. App lấy từ
  `zc.timeline().getDecades()`, hiện tuổi bắt đầu trên từng ô và chặng hiện tại.
- **Tiểu vận/tiểu hạn [TRANH CÃI cách khởi; app chưa có]:** mỗi năm một cung,
  khởi điểm theo chi năm + giới tính (nhiều dị bản: khởi Dần/Thân/Tỵ/Hợi theo
  tam hợp chi năm…). Phái Trung Châu thiên về **lưu Thái Tuế** thay tiểu hạn.
  App hiện không có tiểu vận; chỉ có đại vận + tứ hóa lưu.
- **Lưu niên:** cung lưu niên thường lấy cung có chi = chi năm xem làm Mệnh
  lưu niên rồi an lại 12 cung lưu; kèm sao lưu/tứ hóa lưu. App chưa dựng
  vòng cung lưu niên. **[ĐÃ XÁC MINH thiếu]**

---

## 7. Diễn giải: cách đọc và app đang có gì

### 7.1. Khung đọc Tam Hợp phổ biến [TỔNG HỢP]

1. Mệnh–Thân–Cục, nạp âm, Âm Dương thuận/nghịch lý; chính tinh Mệnh + độ sáng.
2. Tam phương tứ chính của cung cần xét (bản cung + tam hợp + xung chiếu),
   giáp cung; phụ tinh cát/hung, Tuần/Triệt.
3. Tứ hóa sinh năm rơi vào cung nào; cách cục (tổ hợp sao có tên, vd Sát Phá
   Tham, Tử Phủ Vũ Tướng, Cơ Nguyệt Đồng Lương, Nhật Nguyệt tịnh minh…).
4. Đại vận hiện tại (cung, sao, tứ hóa đại vận) → lưu niên (tiểu vận/lưu
   Thái Tuế, sao lưu, tứ hóa lưu) → lưu nguyệt/nhật nếu cần.
5. Đối chiếu thực tế đời người; tránh kết luận tuyệt đối từ một sao một cung.

### 7.2. Diễn giải offline trong app [ĐÃ XÁC MINH]

- Asset `assets/data/tuvi/dien_giai.json` sinh bởi
  `tools/build_tuvi_dien_giai.py` từ dataset ziwei-knowledge đã kiểm định
  ngoài repo; chỉ giữ `text_vi` loại interpretation, không nhúng cổ tịch Hán.
- Nội dung: `m` = 2.016 mục chính tinh × chi × cung (mỗi mục gồm nghĩa sao +
  câu theo độ sáng/cung), `sao` = 71 map tên Việt→key Latin, `s` = rỗng,
  `nguon` = "nhatnguyet/ziwei-knowledge (CC BY-NC 4.0) — Data: Nhat Nguyet".
- UI: bấm cung → danh sách sao, mở từng sao xem nghĩa tra bằng
  `giaiCho(tên sao, chi, tên cung)`. Vì `m` chỉ có 14 chính tinh, mọi phụ
  tinh/tạp diệu/vòng đều hiện "Chưa có diễn giải cho sao này (đợt 1)".
- Chưa có: nghĩa 12 cung riêng, nghĩa phụ tinh tại cung (dataset có nhóm
  minor-star-in-palace 662 mục theo spec nhưng chưa nhập), tứ hóa, cách cục
  (37 pattern theo spec), đại vận/lưu niên text, mượn sao vô chính diệu,
  tam hợp/xung chiếu tự động. AI luận sâu (nếu bật ở nơi khác) không nằm
  trong `lib/tuvi/` đã đọc.

### 7.3. Cảnh báo nội dung [TỔNG HỢP/khuyến nghị]

Diễn giải sao-đơn-lẻ dễ gây hiểu lầm (đặc biệt Tật Ách/sức khỏe, Tài Bạch/
đầu tư, Phu Thê). Nên giữ disclaimer "tham khảo tinh thần, không phải lời
khuyên y tế/tài chính/pháp lý" và tránh ngôn ngữ định mệnh tuyệt đối —
nhất quán với disclaimer app đã có ở màn Credits.

---

## 8. Khác biệt lối Việt / Trung và các trường phái

### 8.1. Bức tranh trường phái [TỔNG HỢP]

- **Nam Phái Tân Biên / Tam Hợp Việt Nam:** phổ biến nhất ở Việt Nam, gắn với
  *Tử Vi Đẩu Số Tân Biên* (Vân Đằng Thái Thứ Lang; truyền bá bởi Thiên Lương
  theo một số nguồn). Đọc tam hợp–giáp cung, nhiều phụ/tạp diệu, độ sáng
  5 mức, cung Thân, Tuần/Triệt chính–phó, vòng Thái Tuế.
- **Trung Châu Tam Hợp** (Vương Đình Chi, nền *Toàn Thư*): 60 tinh hệ theo
  cặp chính tinh + đối cung, tứ hóa phân tầng sinh năm/đại vận/lưu niên,
  lưu Thái Tuế thay tiểu hạn, một số sao an khác (Nguyệt Giải, Thiên Vu,
  Thiên Nguyệt, Âm Sát; Hỏa/Linh chiều đếm khác).
- **Khâm Thiên Tứ Hóa / Bắc Phái Phi Hóa** (Đài Loan): tối giản ~18 sao lõi,
  trọng phi hóa/tự hóa/lai nhân, nhẹ độ sáng/Tuần Triệt/tạp diệu.

Không phái nào "đúng tuyệt đối"; mỗi phái là hệ convention tự nhất quán.
App chọn **một** lối (Tân Biên qua nhatnguyet + lá mẫu tuvivietnam.vn) và
không cho người dùng chọn trường phái (spec §3). **[ĐÃ XÁC MINH quyết định]**

### 8.2. Lịch: GMT+7 vs GMT+8 [ĐÃ XÁC MINH bằng nguồn lịch]

Âm lịch Việt và Trung dùng cùng quy tắc thiên văn (tháng bắt đầu ngày sóc,
tháng 11 chứa Đông Chí, tháng nhuận là tháng không trung khí đầu tiên),
khác **múi giờ quy đổi**: Việt UTC+7 (105°Đ), Trung UTC+8. Khi sóc/trung khí
rơi vào khoảng 23:00–24:00 giờ Việt, mùng 1 lệch 1 ngày; hiếm hơn lệch cả
tháng nhuận: Tết 1985 Việt 21/01, Trung 20/02 (lệch một tháng); Tết 2007
Việt 17/02, Trung 18/02; 2030/2053 dự kiến lệch 1 ngày. Sinh trong các cửa
sổ này mà dùng engine lịch Trung sẽ sai năm/tháng âm → sai toàn lá.
App cố định `utcOffsetMinutes: 420` + `localAstronomical` (spec ghi mặc định
`historical` của engine lệch ở 1985). Lưu ý lịch sử: trước 1968 miền Bắc/
trước 1975 miền Nam từng theo GMT+8; app áp GMT+7 cho mọi năm 1900–2199 —
đây là quy ước hiện đại phổ biến cho app, nhưng lá người sinh giai đoạn đó
có thể khác lịch đương thời. **[TRANH CÃI lịch sử, đã ghi ở §2.1]**

### 8.3. Bảng điểm vênh cụ thể và chốt của app

| Điểm | Các cách làm | App chốt [ĐÃ XÁC MINH] |
|---|---|---|
| Giờ Tý 23:00–23:59 | (a) mở ngày mới từ 23:00; (b) giữ ngày cũ tới 24:00 (Dạ Tý/nhatnguyet cổ) | **(a) mặc định** `nextDay` khớp tuvivietnam.vn; cờ `tyMoNgayMoi:false` = (b). Trụ ngày/giờ hiển thị vẫn theo ngày sinh dương (Q1) |
| Tháng nhuận | (a) như tháng trước; (b) như tháng sau; (c) chia đôi ngày 15 | **(a)** `asPrevious`. Sách Việt cũng không thống nhất: Nguyễn Phát Lộc giữ số tháng, Tinh Thành lấy tháng sau/chia đôi cho Đẩu Quân |
| Tứ hóa Canh | Đồng Khoa–Âm Kỵ vs Âm Khoa–Đồng Kỵ vs Phủ Khoa–Đồng Kỵ | **Đồng Khoa–Âm Kỵ** (§5.2) |
| Can 12 cung | ngũ hổ độn từ can năm vs (một số tài liệu Việt cổ) từ can ngày | **Can năm** (Q2, khớp ảnh lá mẫu) |
| Khôi/Việt Canh–Tân | nhatnguyet: Khôi Ngọ/Việt Dần; ảnh tuvivietnam: Khôi Dần/Việt Ngọ | **nhatnguyet** (Q3) |
| Hỏa/Linh | khởi/chiều đếm khác theo phái (Trung Châu đếm thuận cả Âm Nam/Dương Nữ) | **nhatnguyet**: Dương Nam/Âm Nữ Hỏa thuận–Linh nghịch, ngược lại đảo |
| Thiên Trù Quý | Tuất (Tân Biên/nhatnguyet) vs Hợi ("sách Trung Hoa"/ziwei_core) | **Tuất**, ghi đè engine (Q7) |
| Lưu Hà Canh | Thân (nhatnguyet/Tân Biên) vs Thìn (tuvivietnam lá B5) | **Thân** (Q6) |
| Tập sao | thêm/bớt tạp diệu, vòng Tướng Quân, Âm Sát/Thiên Vu… | Theo nhatnguyet/lá mẫu; loại §4.3 |
| Độ sáng | 5 mức Việt vs 7 mức engine/phái Trung | **5 mức** M/V/Đ/B/H |
| Tiểu hạn vs lưu Thái Tuế | Tam Hợp dùng tiểu hạn; Trung Châu lưu Thái Tuế | **Chưa làm cả hai**; chỉ đại vận + tứ hóa lưu |
| Năm xem/lưu niên | mốc Tết âm vs 1/1 dương; sao lưu có/không | Theo số năm nhập; chỉ tứ hóa lưu, chưa sao lưu |

---

## 9. Đối chiếu app hiện tại (tóm tắt kỹ thuật)

| Hạng mục | Trạng thái |
|---|---|
| Engine lõi | `ziwei_core ^1.1.0` + `ephemeris_lite` (MPL-2.0), cấu hình §2.3 |
| Lớp Việt | `quy_tac_viet.dart`: bảng tứ hóa, độ sáng 14×12, nạp âm, Hỏa/Linh, Khôi/Việt, Lộc Tồn, Thiên Trù, Lưu Hà, Hoa Cái, Kiếp Sát, Địa Võng, danh sách loại sao |
| Tự an | 12 sao (§4.5) trong `tuvi_engine.dart` |
| Model | `TuViChart/TuViCung/TuViSao/DaiVan`, JSON round-trip; sao có loại + độ sáng (chính tinh) + tứ hóa |
| UI | Lưới 4×4 cố định theo chi, nhãn Thân/Tuần/Triệt, tuổi đại vận, nhãn tứ hóa + lưu hóa, chi tiết cung + diễn giải chính tinh |
| Diễn giải | 2.016 mục chính tinh CC BY-NC 4.0; phụ tinh chưa có |
| Vận hạn | Đại vận 12 chặng + hiện tại; tứ hóa lưu theo năm xem; chưa tiểu vận/sao lưu/phi hóa |
| Kiểm chứng | Fixture nhatnguyet 12→14 ca, 3 lá tuvivietnam.vn, ledger Q1–Q7 |
| Khoảng trống đáng chú ý | Credits thiếu ziwei_core/ephemeris_lite; URL credits nhatnguyet chỉ tới trang dataset chung; không cảnh báo nơi sinh/múi giờ lịch sử; diễn giải phụ tinh/cách cục chưa nhập; vô chính diệu/tam hợp chưa tự luận |

---

## 10. Nguồn dữ liệu và giấy phép

### 10.1. Bảng nguồn — giấy phép — được phép dùng

| Nguồn | Dùng vào việc gì ở app | Giấy phép | Được phép / điều kiện |
|---|---|---|---|
| `ziwei_core` 1.1.0 (pub.dev, publisher redsc1.com) | Engine lập lá lõi | **MPL-2.0** [ĐÃ XÁC MINH pub.dev] | Dùng cả thương mại; giữ thông báo giấy phép; nếu **sửa file MPL** phải công bố mã nguồn file đã sửa theo MPL; file riêng của app không bị ép mở. App đang dùng nguyên bản qua lớp phủ — giữ nguyên cách này |
| `ephemeris_lite` 1.1.0 | Lịch/thiên văn dưới ziwei_core | **MPL-2.0** | Như trên |
| nhatnguyet 0.4.0 (mã Python) | Công thức quy tắc Việt, fixture 12 ca, tên sao, độ sáng | **MIT** phần mã [ĐÃ XÁC MINH ghi trong code/credits + PyPI] | Dùng/sửa/bán được; giữ copyright + MIT notice ở nơi thích hợp (đầu file đã ghi nguồn) |
| nhatnguyet/ziwei-knowledge (Hugging Face) | Diễn giải offline 2.016 mục | **CC BY-NC 4.0** [ĐÃ XÁC MINH trong asset/credits] | Chia sẻ/sửa cho **phi thương mại**, ghi công "Data: Nhat Nguyet (nhatnguyet.org)", nêu thay đổi; **không** dùng thương mại nếu không xin phép riêng |
| `vnlunar` ^1.2.0 | Đổi âm↔dương GMT+7 khi nhập âm lịch | **BSD-3-Clause** [ĐÃ XÁC MINH pub.dev] | Dùng cả thương mại; giữ copyright/điều kiện/tuyên bố miễn trừ; không dùng tên tác giả để quảng bá |
| tuvivietnam.vn (lá mẫu) | Đối chiếu/chuẩn lá, Q1–Q6 | Không có giấy phép mở công bố | Chỉ tham chiếu kiểm chứng nội bộ; **không** chép nội dung/dữ liệu hàng loạt vào app nếu chưa có phép |
| iztro (SylarLong, JS/TS) / dart_iztro | Không dùng (đã loại dart_iztro ở spec) | MIT | Được phép dùng thương mại kèm notice, nhưng trường phái Trung + lỗi đã ghi ở spec; chỉ nên tham khảo thuật toán |
| Cổ tịch Tử Vi (Toàn Thư/Toàn Tập…) | Nền tri thức; app không nhúng text Hán | Văn bản cổ gốc thuộc public domain; **bản dịch/biên tập hiện đại còn bản quyền** | Trích cổ văn gốc kèm nguồn được; không chép bản dịch tiếng Việt hiện đại (Tân Biên, sách dịch…) nếu chưa rõ phép |
| Sách/web diễn giải hiện đại khác | Tham khảo nghiên cứu này | Mặc định còn bản quyền | Chỉ tóm tắt ý bằng lời của mình + dẫn nguồn; không sao chép đoạn dài/bảng diễn giải độc quyền |

### 10.2. Lưu ý CC BY-NC và mốc đổi giấy phép nhatnguyet [ĐÃ XÁC MINH qua web, cần chốt hồ sơ]

Trang nhatnguyet.org cho biết từ **20/11/2026** các dataset readings/knowledge
chuyển sang CC BY-NC 4.0 (bản phát hành trước đó giữ CC BY 4.0), credit
"Data: Nhat Nguyet (nhatnguyet.org)", thương mại phải hỏi riêng; cổ tịch
public domain nhưng phần phân đoạn/liên kết/kiểm chứng là công trình của
Nhat Nguyet. App đang ghi CC BY-NC 4.0 trong asset + credits — **cứ theo
nhãn chặt hơn này** trừ khi hồ sơ kiểm định (`G:\_KIEMDINH\2026-12-08\...`
theo script) chứng minh bản đã tải thuộc release CC BY cũ. Không tự suy
"đã tải trước mốc nên được thương mại".

### 10.3. Việc cần làm về giấy phép (khuyến nghị, chưa sửa code)

1. Thêm mục Credits cho `ziwei_core` + `ephemeris_lite` (MPL-2.0) và bảo đảm
   bản phát hành kèm thông báo giấy phép của package (Flutter thường gom
   license của dependency qua `LicenseRegistry`/trang licenses — cần kiểm
   trên bản build thật).
2. Sửa URL credits nhatnguyet trỏ đúng dataset/package thay vì trang chung
   `https://huggingface.co/datasets/nhatnguyet` (hiện cả 3 mục nhatnguyet
   dùng chung URL này); ghi rõ credit line theo yêu cầu nguồn.
3. Quyết định mô hình phát hành: nếu có thu phí/quảng cáo/upsell, dữ liệu
   CC BY-NC phải xin phép hoặc thay bằng nội dung tự viết/nguồn mở thương mại.
   `LICENSE` Apache-2.0 của repo không "ghi đè" được giấy phép dữ liệu bên trong.
4. Giữ nguyên tắc không sửa trực tiếp file MPL của ziwei_core; mọi hiệu chỉnh
   qua lớp phủ `QuyTacViet` như hiện tại để tránh nghĩa vụ công bố mã sửa.

---

## 11. Nguồn tham khảo

Repo (đường dẫn tương đối từ gốc repo):

- `lib/tuvi/logic/tuvi_engine.dart`, `lib/tuvi/logic/quy_tac_viet.dart`
- `lib/tuvi/model/ten_tieng_viet.dart`, `lib/tuvi/model/tuvi_chart.dart`,
  `lib/tuvi/model/tuvi_input.dart`
- `lib/tuvi/data/tuvi_dien_giai_loader.dart`, `lib/tuvi/pages/la_so_page.dart`
- `docs/ledger-quy-uoc.md`, `docs/superpowers/specs/2026-12-05-tuvi-design.md`
- `assets/data/tuvi/dien_giai.json`, `tools/build_tuvi_dien_giai.py`, `pubspec.yaml`

Web (chỉ đọc, truy cập 2026-12-09):

- ziwei_core trên pub.dev (MPL-2.0): https://pub.dev/packages/ziwei_core/score
- Publisher redsc1.com (ziwei_core/ephemeris_lite MPL-2.0): https://pub.dev/publishers/redsc1.com/packages
- vnlunar (BSD-3-Clause): https://pub.dev/packages/vnlunar/license
- nhatnguyet trên PyPI (mã MIT, dữ liệu/CC): https://pypi.org/project/nhatnguyet/0.2.0/
- Nhat Nguyet — giấy phép dataset CC BY-NC 4.0 từ 20/11/2026: https://nhatnguyet.org/en/blog/huan-luyen-ai-voi-du-lieu-tu-vi
- Nhat Nguyet — các trường phái, tứ hóa Canh: https://nhatnguyet.org/en/kien-thuc/bai-viet/tu-vi-co-nhung-phai-nao-vi-sao-cung-mot-la-so-ma-cac-phai-doc-ra-khac-nhau-003785
- Nhat Nguyet — tháng nhuận/giờ Tý theo các sách: https://nhatnguyet.org/kien-thuc/bai-viet/sinh-thang-nhuan-gio-ty-lap-la-so-tu-vi-theo-thang-nao-6ffb9f
- Nhat Nguyet — âm lịch Việt/Trung lệch 2.814 ngày 1900–2100: https://nhatnguyet.org/en/blog/am-lich-viet-nam-khac-trung-quoc
- Nam Phái Tân Biên vs Trung Châu vs Khâm Thiên: https://tuvy.app/blog/tu-vi-nam-phai-tan-bien-vs-trung-chau-vs-kham-thien-khac-nhau-gi
- Tứ hóa Lục Bân Triệu vs Vương Đình Chi (Mậu/Canh/Nhâm): https://www.tuvikieuoanhtran.com/blog/tam-hop-phai-an-phu-ta-tu-hoa-loc-ton-va-sat-tinh
- Cách lập lá số 6 bước: https://www.tuvithientuong.vn/kien-thuc/cach-lap-la-so-tu-vi
- Giờ Tý sớm/muộn: https://tuvy.app/blog/gio-ty-som-va-gio-ty-muon-da-ty-trong-tu-vi-bat-tu.html
- iztro (MIT): https://github.com/sylarLong/iztro
- dart_iztro (MIT, app đã loại): https://github.com/EdwinXiang/dart_iztro

> Các trang blog/thương mại ở trên là nguồn thứ cấp cho phần [TỔNG HỢP]/
> [TRANH CÃI]; khi cần chốt quy ước mới cho app, ưu tiên fixture kiểm chứng
> được + ghi ledger như Q1–Q7, thay vì trích một trang web đơn lẻ.
