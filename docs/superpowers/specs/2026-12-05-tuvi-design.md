# Tinh Quẻ — Spec: Module Tử Vi Đẩu Số (lối Việt)

Ngày: 2026-12-05
Trạng thái: ĐÃ DUYỆT 2026-12-05 — bổ sung cho doc tổng
`2026-11-29-app-tinh-que-design.md` (quyết định 7.24–26, 7.29–30). Plan triển
khai: `docs/superpowers/plans/2026-12-05-tinhque-tuvi.md`.

---

## 1. Ý định và lý do

Tab "Tử Vi" trong app hiện là trang giữ chỗ. Chủ nhân muốn lập được lá số Tử Vi
**đúng lối Việt Nam** như lá số chủ nhân vẫn lấy trên tuvivietnam.vn: nhập ngày
giờ sinh + giới tính → lá số 12 cung, sao, tứ hóa, đại vận, có diễn giải tiếng
Việt và có AI luận sâu. Lá số **nam và nữ lập khác nhau** nên giới tính là dữ liệu
bắt buộc, không được suy đoán.

Tài liệu này ghi những gì đã chốt; những gì builder tự quyết nằm ở mục 11.

## 2. Mục tiêu

- Lập lá số Tử Vi 12 cung, ~100+ sao, tứ hóa, đại vận 12 chặng, theo **lối Việt**
  (mục 7.2) — chạy offline.
- Hiển thị lưới lá số 4×4 như trang mẫu, bấm cung để xem chi tiết + diễn giải.
- Xem lại lá số trong Lịch sử.
- Diễn giải offline (nền Nhat Nguyệt + tự viết) và AI luận sâu (tùy chọn, cần key).
- Kết quả **trùng với lá số trang tuvivietnam.vn** ở những lá đã lấy làm chuẩn.

## 3. Không mục tiêu

- Không làm phong thủy, la kinh, ngày giờ hoàng đạo.
- Không làm bàn theo năm/tháng/ngày cho Tử Vi ở đợt này (lưu niên chỉ hiển thị
  sao lưu + tứ hóa lưu khi có "năm xem" — nếu dữ liệu cho phép).
- Không cài đặt trường phái cho người dùng chọn (đã chốt một lối Việt duy nhất).
- Không gọi mạng để lập lá số; không dùng dart_iztro.

## 4. Anti-goals (thất bại dù chạy được)

- **Ra kết quả khác trang mẫu ở lá chuẩn** mà không có giải thích — xem mục 8.
- **Nam/nữ cho cùng kết quả** ở cùng ngày giờ — bắt buộc có test cặp nam/nữ.
- Dùng diễn giải Nhat Nguyệt mà **không ghi credit** hoặc dùng cho mục đích
  thương mại (CC BY-NC 4.0).
- Model của `ziwei_core` lộ thẳng ra UI (khóa app vào một thư viện).

## 5. Ràng buộc

- Flutter/Dart, offline-first, theme "Đêm huyền bí", tiếng Việt, không GetX.
- Thêm package `ziwei_core` 1.1.0 (kéo `ephemeris_lite` 1.1.0) — cả hai MPL-2.0,
  dùng nguyên bản không sửa → chỉ cần ghi license. **Cài package mới phải được
  chủ nhân duyệt ở phiên chính** (quy tắc tải/cài).
- Dữ liệu tải từ Internet (knowledge Nhat Nguyệt) đi qua quy trình kiểm định
  `G:\_KIEMDINH` (xin phép + marker + scan + seal) rồi mới chuyển vào assets.
- Cấu trúc module theo mẫu sẵn có: `model` + `logic` (Riverpod) + `data` (rootBundle)
  + `pages`; dữ liệu sinh bằng script trong `tools/`; test song song trong `test/`.

## 6. Approaches (các cách đã cân nhắc)

| Cách | Mô tả | Đánh giá |
|---|---|---|
| A. `dart_iztro` | engine có sẵn vi_VN | **Loại** — chạy thật 12 ca: ném lỗi khi GetX locale là vi_VN/en_US; sai mốc giờ ở giờ lẻ và 23h; đổi năm theo Lập xuân; đại vận theo chi năm |
| B. `ziwei_core` + module quy tắc Việt | dùng ziwei_core tính phần lõi, tự viết phần lệch trường phái | **ĐÃ CHỌN** (chủ nhân chốt 2026-12-05) |
| C. Port `nhatnguyet` sang Dart | dịch ~2.300 dòng Python lõi Tử Vi + lịch + bát tự | Bỏ — chủ nhân không chọn; khối lượng và rủi ro chép lỗi lớn hơn B |
| D. Port iztro JS | dịch engine TypeScript | Bỏ — cùng trường phái Trung với A, vẫn phải viết phần lối Việt |

Lý do chọn B: ziwei_core chạy đúng cả 12 ca × 4 biến thể ngay lần đầu, thuần
Dart, ~14 ms/lá, cấu hình được 3 điểm lệch lịch (giờ Tý muộn, tháng nhuận, lịch
Việt Nam) và tứ hóa tuổi Canh; phần còn lệch là số sao đếm trên đầu ngón tay.

## 7. Cách làm (đã chọn)

### 7.1 Kiến trúc lớp

```
lib/tuvi/
  model/      TuViChart, TuViCung, TuViSao, DoSong (enum), TuHoa (enum), DaiVan
  logic/      tuvi_engine.dart     ← ziwei_core + quy tắc Việt → TuViChart
              quy_tac_viet.dart    ← các sao lệch trường phái + độ sáng 5 mức
              tuvi_controller.dart (Riverpod)
              tuvi_prompts.dart    ← prompt AI riêng của Tử Vi
  data/       tuvi_data_repository.dart (diễn giải qua rootBundle)
  pages/      tuvi_home_page.dart (nhập), la_so_page.dart (lưới 4×4),
              cung_chi_tiet_page.dart
assets/data/tuvi/   diễn giải JSON (sinh bằng tools/tuvi_*.py)
test/tuvi/          test song song
```

`TuViChart` là model riêng của app: 12 cung theo chi Tý..Hợi (can, tên cung, tuổi
bắt đầu đại vận, danh sách sao kèm độ sáng + tứ hóa, Tuần/Triệt, vòng Trường
sinh/Bác Sĩ/Thái Tuế), thân cung, ngũ hành mệnh (nap âm), cục, chủ mệnh, chủ
thân, 4 trụ ngày sinh, 12 chặng đại vận, năm xem.

### 7.2 Engine và "quy tắc Việt"

ziwei_core được gọi với cấu hình đã chạy đúng trong spike:

- `ratHourMode: RatHourMode.currentDay` — giờ Tý 23:00–24:00 **không** đổi ngày.
- `leapMonthStrategy: LeapMonthStrategy.asPrevious` — tháng nhuận tính là tháng trước.
- `calendarOptions: CalendarOptions(mode: CalendarMode.localAstronomical,
  utcOffsetMinutes: 420)` — lịch Việt Nam (mặc định `historical` lệch ở năm 1985).
- Tứ hóa tuổi Canh: Thiên Đồng Hóa Khoa, Thái Âm Hóa Kị (tuỳ chọn tứ hóa can `geng`).
- `gender` truyền đúng từ form.

Phần lệch trường phái so với ziwei_core (ziwei_core theo lối Trung) phải **tự
viết** — lấy công thức từ mã nguồn `nhatnguyet` (MIT, ghi nguồn trong đầu file) và
ghim bằng vector:

| Phần | Lối Việt cần ra |
|---|---|
| Linh Tinh | khởi Tỵ (ziwei_core: Mão) |
| Giải Thần | tại Tuất (ziwei_core: Dần) |
| Thiên Khôi / Thiên Việt tuổi Canh | Khôi tại Sửu, Việt tại Mùi |
| Hỏa Tinh với nữ | khởi Dậu (khác nam) |
| Sao ziwei_core không có | Thiên Quý, Đẩu Quân, Quốc Ấn, Thiên Giải, Địa Giải, Đường Phù, Thiên Y, Thiên La, Lưu Niên Văn Tinh, Lưu Hà, Hoa Cái, Kiếp Sát, Địa Võng |
| Độ sáng | 5 mức Miếu/Vượng/Đắc/Bình/Hãm (ziwei_core 7 mức) |

*(Đính chính sau duyệt, 2026-12-05 — đọc lại ảnh mẫu + chạy cấu hình kết hợp:)*
Cấu hình ziwei_core kết hợp cả 4 lựa chọn đã chạy 12/12 ca, khớp
nhatnguyet ở ngày âm, 4 trụ (trừ trụ ngày/giờ hiển thị lúc 23:xx), Mệnh/Thân/
Cục, 14 chính tinh, 12 phụ tinh chính, tứ hóa, Tuần/Triệt, 3 vòng, đại vận.

*(ĐÍNH CHÍNH 2026-12-06 — mục "app không an Lưu Hà" ở đây là SAI, do đọc nhầm
ô trong ảnh mẫu.)* Ảnh lá mẫu 08/08/2008 10:30 in rõ dòng **"Lưu Hà"** ở
cung **Tỵ** (cùng ô Lộc Tồn), không phải "không có ở cung Thìn"; nhatnguyet
cũng có Lưu Hà ở **12/12** ca fixture, khớp bảng `LUU_HA_VI_TRI`
(9,10,7,4,5,6,8,3,11,2) theo can năm. ⇒ **App an Lưu Hà** (theo nhatnguyet +
trang mẫu). Trang có an Lưu Niên Văn Tinh ("LN Văn Tinh" ở cung Thân).

(Tứ hóa các can khác Canh: giữ mặc định của ziwei_core — đã khớp nhatnguyet ở
12 ca.)

Cách hiện thực (builder chọn sau một spike nhỏ, ghi ở mục 11): *(a)* vá vào
ruleset của ziwei_core qua `ZiweiRuleModule`/`ZiweiRuleset.withModule`, hoặc
*(b)* lớp phủ — ziwei_core tính xong rồi `quy_tac_viet.dart` bổ sung/đổi các sao
lệch. **Đề xuất (b)** vì mỗi sao kiểm được độc lập, không phụ thuộc API vá.

Phần đã khớp nhatnguyet ↔ ziwei_core ở 12/12 ca (dùng nguyên): ngày âm, 4 trụ,
Mệnh/Thân/Cục, vị trí Tử Vi–Thiên Phủ, 14 chính tinh, 12 phụ tinh chính,
Tuần/Triệt, 12 chặng đại vận, 3 vòng.

### 7.3 Dữ liệu vào (form)

| Trường | Ghi chú |
|---|---|
| Họ tên | tùy chọn, chỉ để hiển thị |
| Loại lịch | dương (mặc định) / âm |
| Ngày/tháng/năm | nhập âm → đổi sang dương bằng `vnlunar` (đã có); có ô "tháng nhuận" |
| Giờ:phút | dạng `HH:mm`; app tự quy đổi giờ chi |
| Giới tính | **bắt buộc**, hai lựa chọn rõ ràng, chưa chọn thì không lập |
| Năm xem | mặc định năm hiện tại |
| Nút "Ngay bây giờ" | điền thời điểm hiện tại |

### 7.4 Giao diện

Lưới 4×4, vị trí cung cố định theo chi như lá số chuẩn:

```
[Tỵ ] [Ngọ] [Mùi] [Thân]
[Thìn] [ 1 ] [ 2 ] [Dậu]
[Mão ] [ 3 ] [ 4 ] [Tuất]
[Dần] [Sửu] [Tý ] [Hợi]
```

- 4 ô giữa: (1) họ tên + ngày giờ sinh (dương/âm, 4 trụ can chi); (2) năm xem +
  tuổi + âm dương (Dương Nam/Âm Nữ…); (3) Mệnh (nap âm), Cục, Chủ Mệnh, Chủ Thân;
  (4) nút "Luận giải" + tóm tắt nhanh.
- Mỗi ô cung: nhãn can chi viết tắt (Giáp=G, Ất=Ấ, Bính=B, Đinh=Đ, Mậu=M, Kỷ=K,
  Canh=C, Tân=T, Nhâm=N, Quý=Q); tên cung + tuổi bắt đầu đại vận; sao chính kèm
  độ sáng trong ngoặc `(M) (V) (Đ) (B) (H)`; sao phụ; dòng dưới cùng: vòng
  Trường sinh · cung tháng · sao lưu (nếu có năm xem).
- Bấm ô → trang chi tiết cung: đủ sao, độ sáng, tứ hóa, diễn giải.
- Lưới cuộn hai chiều + thu phóng bằng hai ngón; hỗ trợ xoay ngang. Chữ nhỏ nhưng
  phải đọc được trên màn hình ~360dp — builder đo trên emulator.
- Màu lấy từ theme, không hardcode hex; icon không dùng emoji.

### 7.5 Diễn giải offline

- Nền: `nhatnguyet/ziwei-knowledge` (CC BY-NC 4.0) — 12 cung, chính tinh + phụ
  tinh, độ sáng, tứ hóa, cách cục. Credit bắt buộc:
  "Data: Nhat Nguyet (nhatnguyet.org) — CC BY-NC 4.0".
- Tự viết thêm phần knowledge không có; phần tự viết đi vào đợt **duyệt gom cuối**
  như doc tổng 7.12 (không chặn giữa đường), mỗi mục có trường `nguon`.
- **Đợt 1**: nghĩa 12 cung; nghĩa từng sao (chính + phụ) kèm độ sáng; cách cục
  chỉ hiện khi lá số khớp cách cục có sẵn. **Đợt sau**: text theo đại vận/lưu niên
  (doc tổng 7.11).
- Cấu trúc `ziwei-knowledge` (xem mô tả trên Hugging Face 2026-12-05 qua công cụ
  đọc trang — builder kiểm lại tên cột trên file thật): 6 nhóm — `star` (71: nghĩa
  sao), `major-star-in-palace` (2.016) và `minor-star-in-palace` (662): sao tại
  cung theo chi kèm độ sáng + đoạn văn tiếng Việt, `four-transformations` (4),
  `pattern` (37: cách cục), `passages` (894: cổ tịch). **Không có nhóm "nghĩa 12
  cung" riêng** → nghĩa 12 cung tự viết. Đợt 1 lấy `star`, hai nhóm *-in-palace,
  `four-transformations`; `pattern` chỉ làm nếu điều kiện khớp tra được trực tiếp
  từ lá số, nếu không thì báo và để đợt sau.

### 7.6 AI luận sâu

- Prompt riêng `tuvi_prompts.dart` (không dùng `KdPrompts`): gửi JSON rút gọn
  (4 trụ, Mệnh/Thân/Cục, 12 cung với chính tinh + độ sáng + tứ hóa, chặng đại vận
  hiện tại) + câu hỏi tùy chọn của người dùng.
- Chỉ gọi khi người dùng bấm "Luận giải sâu (cần key)"; luồng hiển thị và lưu
  dùng chung cơ sở hiện có; output AI lưu vào lịch sử.

### 7.7 Lịch sử, điều hướng, credits

- `pubspec.yaml`: thêm `ziwei_core: ^1.1.0` + khai báo assets.
- `lib/app.dart`: thay `PlaceholderPage(tieuDe: 'Tử Vi')` bằng các route của module.
- `lib/core/nav/main_shell.dart`: 5 tab Kinh Dịch · Tarot · Tử Vi · Kỳ Môn · Lịch sử
  (Kỳ Môn là trang giữ chỗ cho tới khi module đó làm).
- `lib/core/history/history_provider.dart`: bỏ lọc cứng `phanLoai: 'kinhdich'`,
  thành lọc theo loại do người dùng chọn; `HistoryPage` hiển thị theo loại qua
  một bảng ánh xạ loại → widget (Tử Vi lưu `phanLoai: 'tuvi'`).
- `DataCreditsPage.credits`: thêm 2 mục (Nhat Nguyệt `ziwei-knowledge` CC BY-NC
  4.0; `ziwei_core` + `ephemeris_lite` MPL-2.0); sửa test đang ghim số mục.

## 8. Vector kiểm chứng (bắt buộc)

1. **Lá chuẩn của trang** (tuvivietnam.vn, ảnh chủ nhân cung cấp): 08/08/2008
   10:30, **nam**, năm xem 2026. Các mốc phải trùng:
   - Mệnh Mão, Thân Sửu, Thủy Nhị Cục, Dương Nam; tháng Canh Thân, ngày Canh
     Thìn, giờ Tân Tỵ; đại vận thuận.
   - Chính tinh theo chi — Tỵ: Tử Vi(M) Thất Sát(V); Thìn: Thiên Cơ(M) Thiên
     Lương(M); Dậu: Liêm Trinh(H) Phá Quân(H); Mão: Thiên Tướng(H); Dần: Thái
     Dương(V) Cự Môn(V); Sửu: Vũ Khúc(M) Tham Lang(M); Tý: Thiên Đồng(V) Thái
     Âm(V); Hợi: Thiên Phủ(Đ).
   - Tứ hóa năm Mậu Tí: Tham Lang Lộc (Sửu), Thái Âm Quyền (Tý), Hữu Bật Khoa
     (Thìn), Thiên Cơ Kỵ (Thìn).
   - Tuần/Triệt: theo nhatnguyet = ziwei_core (hai engine độc lập khớp 12/12 ca)
     — lá chuẩn: Tuần ở Thân–Dậu, Triệt ở Tý–Sửu. *(Bản trước duyệt ghi "Dần–Mão"
     là suy đoán theo không-vong ngày của Bát tự — đã bỏ: ảnh cắt cung Dần của
     lá mẫu không in nhãn Tuần/Triệt, xem lại 2026-12-05.)*
   - Lưu ý đọc ảnh: chữ "Đ" (Đắc) ở ảnh đôi khi trông như "D".
2. **12 ca của `nhatnguyet`** (đã chạy trong spike): ảnh mẫu nam **và nữ**; giờ Tý
   23:30 và 00:30; tháng nhuận 6/2025 trước/sau ngày 15; cận Tết và mùng 1 Bính
   Ngọ; trước/sau Lập xuân; 19/02/1985. Dữ liệu đã sao lưu giữ lâu dài tại
   `C:\Users\Admin\Documents\ZCode\tinhque-khao-sat-tuvi-kymon\`: `out/nhatnguyet.json`,
   `out/ziwei_core.json`, `out/dart_iztro*.json`, `out/baocao-sosanh.txt`, ảnh
   mẫu (`fixtures/`), ảnh chụp lá từ trang (`web/`), mã nguồn `nhatnguyet-0.4.0-src/`,
   script `scripts/`, test spike `test/`. Khi làm: copy vector vào
   `test/fixtures/tuvi/` (dữ liệu Nhat Nguyệt CC BY 4.0, ghi credit).
3. **Lá bổ sung lấy từ trang** cho các điểm dị bản (nữ, tuổi Canh, tháng nhuận,
   giờ Tý, Hỏa–Linh Tinh): lấy theo cách đã chạy được (submit form
   `AnSaoTV`) — chỉ khi được chủ nhân đồng ý truy cập; tối thiểu 1 lá **nữ**.

## 9. Thay đổi code (dự kiến)

| File | Thay đổi |
|---|---|
| `pubspec.yaml` | thêm `ziwei_core`, assets `assets/data/tuvi/` |
| `lib/tuvi/**` (mới) | model, logic, data, pages như mục 7.1 |
| `lib/app.dart`, `lib/core/nav/main_shell.dart` | route + tab Tử Vi thật, tab Kỳ Môn giữ chỗ |
| `lib/core/history/history_provider.dart`, `history_page.dart` | lịch sử đa module |
| `lib/core/data_credits/data_credits_page.dart` | +2 mục credit |
| `tools/tuvi_knowledge_import.py` (mới) | chuyển knowledge → JSON assets |
| `test/tuvi/**` (mới), `test/core/**` | test engine (vector), test lịch sử, sửa test credits |

## 10. Kiểm thử

- `tuvi_engine_test`: lá chuẩn của trang trùng 100% mục ở mục 8.1; 12 ca
  nhatnguyet trùng ở các phần đã khớp (ngày âm, 4 trụ, Mệnh/Thân/Cục, 14 chính
  tinh, đại vận, 3 vòng).
- `tuvi_gioi_tinh_test`: cùng ngày giờ, đổi nam ↔ nữ → đại vận đảo chiều và các
  sao phụ thuộc giới tính thay đổi đúng theo vector nhatnguyet.
- `tuvi_gio_ty_test`: 23:30 không đổi ngày; `tuvi_thang_nhuan_test`: tháng nhuận
  = tháng trước.
- Test dữ liệu: JSON diễn giải đủ khóa, không trống, có trường nguồn.
- Widget test: nhập đủ → ra lưới 16 ô; bấm cung → mở chi tiết; chưa chọn giới
  tính → không lập được và có nhắc.
- `flutter analyze` 0 issue; toàn bộ test hiện có (203) vẫn pass.

## 11. Phần để builder quyết định

- Vá ruleset ziwei_core hay lớp phủ (đề xuất lớp phủ — mục 7.2).
- Tên trường, mã hoá enum, cấu trúc JSON diễn giải.
- Chi tiết bố cục ô cung, cỡ chữ, cách thu phóng.
- Cách lấy sao lưu/tứ hóa lưu cho "năm xem" từ ziwei_core (có `flowPlacements`
  trong API nhưng spike chưa dùng).
- Thứ tự task trong plan.

## 12. Rủi ro

| Rủi ro | Xử lý |
|---|---|
| API vá ruleset của ziwei_core khó dùng | dùng lớp phủ; nếu cả hai đều không ổn thì báo chủ nhân, không tự đổi engine |
| Sao lối Việt tự viết sai công thức | ghim từng sao bằng vector; so với ảnh lá chuẩn |
| `ziwei-knowledge` không ghép được | đợt 1 làm nghĩa cung + nghĩa sao tự viết; báo chủ nhân |
| APK tăng (ephemeris ~1.35 MB Dart) | chấp nhận; đo sau khi build |
| Diễn giải CC BY-NC | chỉ dùng bản cá nhân; không phân phối thương mại; nếu phát hành công khai phải thay nguồn |
| Đọc nhầm ảnh chuẩn | cắt + phóng to vùng cần đọc; kiểm chéo bằng dữ kiện độc lập |

## 13. Quyết định tôi tự chốt (chủ nhân sửa được)

1. Giờ Tý 23:00–24:00 không đổi ngày cho Tử Vi (không thêm setting riêng).
2. Nhập được cả lịch âm (có ô tháng nhuận) — trang mẫu chỉ nhập dương lịch.
3. Độ sáng hiển thị 5 chữ M/V/Đ/B/H thay vì chỉ in những chữ trang in.
4. Thứ tự làm: **Tử Vi trước, Kỳ Môn sau** (Tử Vi đã có chỗ trong tab và engine
   đã kiểm; Kỳ Môn là module mới hoàn toàn).
