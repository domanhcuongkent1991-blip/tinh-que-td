# Tinh Quẻ — Phase 1 (Khung app + Kinh Dịch) Implementation Plan v2

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**v2 — cập nhật sau phản biện thiết kế (2026-11-29).** Thay đổi chính so với v1:
(1) giữ tinix + Wilhelm–Baynes cho bản cá nhân, `data_sources/` ngoài git; (2) hào động
chế độ 2 số = (s1+s2+giờ) mod 6; (3) Tý khuya dùng ngày âm của ngày hiện tại + setting;
(4) mốc năm chi làm setting Tết/Lập Xuân; (5) bảng binary→KingWen sinh từ nhatnguyet
(wilhelm binary là top→bottom); (6) 384 hào (không phải 386); (7) 4 tab + màn home
đúng sketch + tự lưu lịch sử khi gieo; (8) `KetQuaGieo` có field AI output; (9) class
Que chỉ khai ở Task 6; (10) xóa artifact "??", test đủ 8 quái; (11) tách Task dịch text.

**Goal:** App Flutter Android "Tinh Quẻ" chạy được: khung app (4 tab + Cài đặt) hoàn chỉnh, module Kinh Dịch đầy đủ (gieo Mai Hoa theo giờ + số ngẫu nhiên, quẻ gốc + hào động + quẻ biến, diễn giải tiếng Việt, AI luận giải sâu, lưu lịch sử).

**Architecture:** Flutter + Material 3, Riverpod cho state, Theme qua ThemeData (dark identity + light). Thuật toán Mai Hoa tự viết (~20 dòng Dart) dựa trên service âm lịch vnlunar. Data 64 quẻ là asset JSON bundle offline. AI là OpenAI-compatible client nhập key trong Settings, chỉ gọi khi người dùng bấm. Phase 2 (Tarot), Phase 3 (Tử Vi) là plan riêng.

**Tech Stack:** Flutter (stable mới nhất), flutter_riverpod, go_router, vnlunar (BSD-3), sqflite + sqflite_common_ffi (test), shared_preferences, http, python 3 (chỉ chạy script build data).

**Spec:** `D:\app-tinh-que\docs\superpowers\specs\2026-11-29-app-tinh-que-design.md` (đã duyệt + cập nhật mục 7.19-23 sau phản biện).

## Global Constraints

- Ngôn ngữ UI: **tiếng Việt duy nhất**. Tên app hiển thị "Tinh Quẻ" (có dấu); project name `tinhque`; applicationId mặc định `com.tinhque.tinhque` từ `--org com.tinhque` là chấp nhận được (không sửa tay build.gradle).
- Offline-first; AI là lớp tùy chọn, chỉ gọi khi người dùng bấm; **CẤM nhúng API key** — key/base URL/model người dùng nhập trong Settings, default trống.
- Palette (spec mục 11): dark identity — Background `#0F0F23`→`#1E1B4B`, Card `#1B1B30`, chữ `#F8FAFC`, muted `#94A3B8`, accent `#CA8A04`, border `#4338CA`, destructive `#EF4444`; light mode đầy đủ; màu chỉ qua `Theme.of(context)`, cấm hardcode hex trong widget.
- Bottom nav = 4 tab (Kinh Dịch / Tarot / Tử Vi / Lịch sử); touch ≥ 44px; contrast ≥ 4.5:1; icon SVG (Material Icons), cấm emoji làm icon; animation ≤ 300ms, tôn trọng reduced-motion.
- Mai Hoa (spec mục 8): đầu vào âm lịch — năm chi Tý=1...Hợi=12, tháng/ngày số âm lịch, giờ chi Tý(23h–1h)=1...Hợi(21h–23h)=12; quẻ thượng = (năm+tháng+ngày) mod 8, quẻ hạ = (năm+tháng+ngày+giờ) mod 8, hào động = (năm+tháng+ngày+giờ) mod 6 (gieo theo giờ) hoặc **(số1+số2+giờ chi) mod 6** (gieo 2 số); dư 0 → lấy chính số chia; quái Tiên Thiên Càn=1, Đoài=2, Ly=3, Chấn=4, Tốn=5, Khảm=6, Cấn=7, Khôn=8. Giờ địa phương VN (+7).
- Quy ước đã chốt: **Tý khuya 23:00–24:00 dùng ngày âm của ngày hiện tại** (mặc định; setting "Tý mở ngày mới" đảo lại); **mốc năm chi là setting** — Tết âm lịch (default) / Lập Xuân; **tháng nhuận dùng số tháng thường** (tooltip trong app).
- Bảng binary→King Wen sinh từ **nhatnguyet** (cột hao bottom→top); binary wilhelm đọc TOP→BOTTOM — không dùng để map.
- Data hào (384 hào + 2 dụng hào Càn/Khôn) là phase 2 — schema JSON có mảng `hao` rỗng sẵn; UI hiện "Hào N động" và nội dung hào khi data có.
- License: bản cá nhân dùng tinix (không LICENSE) + Wilhelm–Baynes text 1950 là **chấp nhận được theo mục 7.19** với điều kiện `data_sources/` nằm trong `.gitignore` (không commit/push) + Credits ghi nguồn thật. Nghê Hải Hạ không dùng. Dataset CC BY 4.0 ghi credit.
- Tải dataset từ Internet: qua `G:\_KIEMDINH\<ngày>\<gói>\` — marker `#DL` + scan + seal `!VERIFIED.txt`; **mỗi nguồn hỏi chủ nhân trả lời rõ trước khi tải**.
- Mỗi task kết thúc bằng git commit cục bộ (git init ở Task 1; không push).

## Review Focus

Các đầu vào spec ngầm hiểu nhưng test phải ghim vào task sở hữu:

1. **Cặp (ngày âm, giờ Tý khuya 23:00–24:00)**: ngày âm phải là của ngày hiện tại khi setting mặc định — test Task 3 ghim cặp (giờ chi 1 + ngày âm D), kèm test setting đảo.
2. **Dư 0 của mod**: tổng chia hết cho 8 → quái 8 (Khôn); chia hết cho 6 → hào 6 — test Task 4.
3. **Hào động chế độ 2 số** phải phụ thuộc CẢ 2 số nhập: đổi s1 hoặc s2 → hào động đổi — test Task 5.
4. **8 quái binary đủ từng dòng** (một dòng sai thì 8/64 quẻ sai ngụỵệt): test Task 4 assert đủ 8 dòng bảng quái.
5. **Data schema lệch** (thiếu trường, binary không khớp bảng quái, sai King Wen): fail nhanh lúc load — test Task 6.

---

### Task 1: Scaffold Flutter + Theme + Khung app (4 tab, home đúng sketch)

**Files:**
- Create: `pubspec.yaml`, `lib/main.dart`, `lib/app.dart`, `lib/core/theme/app_theme.dart`, `lib/core/nav/main_shell.dart`
- Modify: `android/app/src/main/AndroidManifest.xml` (label "Tinh Quẻ")
- Test: `test/core/theme_test.dart`

**Interfaces:**
- Produces: `AppTheme.dark()`/`AppTheme.light()` → `ThemeData`; `MainShell` widget — GoRouter `StatefulShellRoute.indexedStack` với **4 tab**: Kinh Dịch / Tarot (placeholder) / Tử Vi (placeholder) / Lịch sử (placeholder "Chưa có dữ liệu") + Settings route riêng qua appbar; `App` widget.

- [ ] **Step 1: Preflight** — Run: `flutter --version` + `flutter doctor -v` + `python --version`
  Expected: Flutter stable in được; `flutter doctor` hiện Android toolchain OK; python 3 in được. Thiếu bất kỳ → DỪNG, báo chủ nhân (KHÔNG tự cài — xin phép trước). Ghi "stable mới nhất" — không pin số version cụ thể.

- [ ] **Step 2: Tạo project** — Run (trong `D:\app-tinh-que`): `flutter create --org com.tinhque --project-name tinhque --platforms android .`
  Expected: sinh `pubspec.yaml`, `lib/main.dart`, `android/`.

- [ ] **Step 3: git init + .gitignore + identity local** — thêm dòng `data_sources/` vào `.gitignore`; `git config user.name "Tinh Que"` + `git config user.email "tinhque@local"` (scope LOCAL của repo này — chủ nhân đã duyệt, không đụng global). Commit scaffold.

- [ ] **Step 4: Thêm dependencies** — `flutter_riverpod`, `go_router`, `vnlunar`, `sqflite`, `path`, `shared_preferences`, `http`; dev: `sqflite_common_ffi`, `flutter_lints`.

- [ ] **Step 5: Write failing theme test**

```dart
test('AppTheme palette Đêm huyền bí', () {
  final t = AppTheme.dark();
  expect(t.colorScheme.surface, const Color(0xFF0F0F23));
  expect(t.colorScheme.primary, const Color(0xFFCA8A04));
  final l = AppTheme.light();
  expect(l.colorScheme.surface, const Color(0xFFFAF5FF));
  expect(l.colorScheme.primary, const Color(0xFF7C3AED));
});
```

- [ ] **Step 6: Run FAIL** — `flutter test test/core/theme_test.dart` → FAIL (chưa có AppTheme).

- [ ] **Step 7: Implement `app_theme.dart`** — Dark: surface `#0F0F23`, surfaceContainer `#1B1B30`, onSurface `#F8FAFC`, onSurfaceVariant `#94A3B8`, primary `#CA8A04`, outline `#4338CA`, error `#EF4444`, scaffold gradient `#0F0F23`→`#1E1B4B`. Light: surface `#FAF5FF`, primary `#7C3AED`, accent `#A16207`, chữ `#1E1B4B`. Material 3. Font: display **Cormorant** (đủ dấu VI — đã xác minh cmap, phản biện vòng 2), body **Inter** (fallback nếu thiếu: Cormorant Garamond). **CẤM Outfit/Marcellus** (thiếu glyph tổ hợp tiếng Việt).

- [ ] **Step 8: Run PASS** → PASS.

- [ ] **Step 9: Font verify (trước khi bundle)** — pump widget text tiếng Việt có dấu đầy đủ ("Thiện Sơn Độn — hào động năm — Tử Vi Đẩu Số") bằng CẢ Cormorant (đã xác minh đủ) VÀ Inter body: render screenshot/manual kiểm glyph tổ hợp (ạ ệ ộ ỹ). Inter thiếu → fallback Cormorant Garamond cho body, ghi quyết định vào doc mục 11.

- [ ] **Step 10: Implement `main.dart` + `app.dart` + `main_shell.dart`** — 4 tab: "Kinh Dịch" (icon `filter_6`), "Tarot" (`style`), "Tử Vi" (`auto_awesome`), "Lịch sử" (`history`); Settings route riêng; tab Tarot/Tử Vi placeholder "Đang phát triển". Màn tab Kinh Dịch ở Task 8 sẽ đúng sketch (hộp GIEO QUẺ + 2 card + quẻ gần nhất).

- [ ] **Step 11: Manual verify emulator** — 4 tab mở được, không crash. Commit: `feat: scaffold + theme + 4-tab shell`.

### Task 2: Tải dataset nguồn + kiểm định

**Files:**
- Create (ngoài git): `G:\_KIEMDINH\2026-11-29\tinhque-data\<gói>\...`
- Create: `data_sources/` (ngoài git theo .gitignore) — `nhatnguyet_64que.csv`, `nhatnguyet_lich_am_duong.*`, `tinix_interpretations.js`, `wilhelm_iching.json`, `opencosmos_zhouyi/*.md`, `CREDITS.md`

**Interfaces:**
- Produces: raw data cho Task 6; ≥5 cặp ngày dương↔âm chuẩn cho test Task 3; khung binary→KingWen 64 dòng từ nhatnguyet; ghi chú binary wilhelm top→bottom vào CREDITS.md.

- [ ] **Step 1: Liệt kê URL + hỏi chủ nhân duyệt tải (CHỜ TRẢ LỜI RÕ, im lặng = dừng)** — (1) HF `nhatnguyet/64-que-kinh-dich` + `lich-am-duong-1900-2100` + `moc-tiet-khi-1900-2100` + `gio-hoang-dao-60-ngay` (kiểm card license TỪNG dataset khi tải — phản biện 4e; `lich-am-duong` là ORACLE chính: 73.414 dòng, can chi năm khớp 73414/73414 — phản biện vòng 2 đã xác minh); (2) GitHub `sadboid4/tinix-bazi-pro` `backendjs/src/bazi/que_data/*` (ghi rõ "không có LICENSE — bản cá nhân"); (3) `adamblvck/iching-wilhelm-dataset` — **CHỈ file `data/iching_wilhelm_translation.js`** (CSV cùng repo bị hỏng: 32/64 dòng thiếu ký tự binary — phản biện vòng 2 đã đếm; ghi rõ "Baynes 1950 — bản cá nhân"); (4) `opencosmos-ai/iching` `sources/zhouyi/*.md` (CC0 — có 2 dụng hào 用九/用六 ở 01-02.md).

- [ ] **Step 2: Tải kèm `#DL: src=..; purpose=..`** vào `G:\_KIEMDINH\2026-11-29\tinhque-data\<tên-gói>\` — từng nguồn một lệnh.

- [ ] **Step 3: Scan theo loại file + tạo `!VERIFIED.txt`** theo `G:\_KIEMDINH\_README.md`.

- [ ] **Step 4: Copy data thuần vào `data_sources/` + viết `CREDITS.md`** — nguồn/URL/license-thực-tế/ngày tải từng file + 2 ghi chú: "wilhelm binary top→bottom — chỉ tra text", "tinix không LICENSE — bản cá nhân".

- [ ] **Step 5: Verify parse** — JSON/JS parse được; đủ 64 quẻ; từ nhatnguyet lấy bảng binary(bottom→top)↔KingWen 64 dòng; **oracle âm lịch = `lich-am-duong` toàn bộ 73.414 dòng** (test Task 3 so khớp nhiều mẫu ngẫu nhiên + các ngày biên thay vì chỉ 5 cặp); chốt bộ fixtures biên: mùng 1 Tết (chi năm mới), 29 Tết trước (chi năm cũ), 1-3/2 dương (Lập Xuân ranh giới), 1 ngày tháng nhuận. Ghi thành `data_sources/test_fixtures.md`.

- [ ] **Step 6: Commit** — `git commit -m "chore: data sources (ngoài git) + credits + fixtures"` — xác nhận `git status` KHÔNG thấy `data_sources/`.

### Task 3: LunarService — âm lịch VN + giờ chi + năm chi + setting Tý

**Files:**
- Create: `lib/kinhdich/logic/lunar_service.dart`
- Test: `test/kinhdich/lunar_service_test.dart`

**Interfaces:**
- Consumes: package `vnlunar` (`convertSolar2Lunar`), fixtures Task 2.
- Produces: `class LunarInfo { final int yearChiIndex; final int month; final int day; final int leapMonth; }` + `class LunarService { static LunarInfo toLunar(DateTime dt, {bool tyMoNgayMoi = false, String namChiMoc = 'tet'}); static int hourChiIndex(DateTime dt); }`. `tyMoNgayMoi = true` → khi 23:00–24:00 tăng 1 ngày trước khi convert (trường phái "Tý mở ngày mới"); default false → ngày âm của ngày hiện tại (đã chốt). `namChiMoc = 'lapXuan'` → nếu ngày dương trước Lập Xuân (~4/2) thì năm chi = năm âm trước (setting Task 10 nối vào).

- [ ] **Step 1: Write failing tests** —
  - Giờ chi: 23:15→1, 00:45→1, 14:00→8, 21:00→12.
  - Cặp ghim (ngày âm, giờ Tý khuya): từ fixtures chọn ngày dương D có ngày âm A → `toLunar(DateTime D at 23:30).day == A.day` (default — phản biện 1c).
  - Setting đảo: cùng D với `tyMoNgayMoi: true` → ngày âm tăng 1 ngày (so sánh fixtures ngày D+1; nếu D+1 qua mốc tháng thì assert month/day theo fixtures ngày kế).
  - Năm chi + tháng nhuận + mùng 1 Tết (chi năm mới) + 29 Tết trước (chi năm cũ) theo fixtures.
  - `namChiMoc: 'lapXuan'` với ngày dương trước Lập Xuân → yearChiIndex = năm âm trước (fixtures có cặp ngày 1-3/2 dương để test).

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement** — `toLunar` gọi vnlunar `timeZone=7`; năm chi từ năm âm lịch (test là bằng chứng); `hourChiIndex` bảng Tý(23–1)=1...Hợi=12.

- [ ] **Step 4: Run PASS** → PASS.

- [ ] **Step 5: Commit** — `feat(kd): LunarService + setting Tý mở ngày mới`.

### Task 4: Thuật toán Mai Hoa Dịch Số

**Files:**
- Create: `lib/kinhdich/logic/mai_hoa.dart`, `lib/kinhdich/data/king_wen_map.dart`
- Test: `test/kinhdich/mai_hoa_test.dart`

**Interfaces:**
- Produces:
```dart
class MaiHoaInput { final int yearChiIndex; final int month; final int day; final int hourChiIndex; }
class GieoKetQua { final int quaiThuong; final int quaiHa; final int haoDong; final int kingWenGoc; final int kingWenBien; final List<int> binaryGoc; final List<int> binaryBien; }
class MaiHoa { static GieoKetQua calc(MaiHoaInput input); }
```
- `king_wen_map.dart`: `const Map<String,int> kingWenByBinary` — key 6 ký tự '0'/'1' bottom→top, sinh từ nhatnguyet (Task 6 script xuất; Task 4 hardcode 64 dòng theo fixture, Task 6 test chéo lại).

- [ ] **Step 1: Write failing tests** —
  - **8 dòng bảng quái đủ** (phản biện 5b): Càn `[1,1,1]`, Đoài `[1,1,0]`, Ly `[1,0,1]`, Chấn `[1,0,0]`, Tốn `[0,1,1]`, Khảm `[0,1,0]`, Cấn `[0,0,1]`, Khôn `[0,0,0]` — assert từng dòng (KHÔNG còn artifact "??").
  - **Ví dụ chuẩn**: input (6, 8, 3, 6) → quaiThuong 1, quaiHa 7, haoDong 5, kingWenGoc 33 (Độn), binaryGoc `[0,0,1,1,1,1]`, kingWenBien 56 (Lữ — flip index 4).
  - **Dư 0**: (8,8,8,8) → 24%8=0 → quaiThuong 8; (8,8,8,12) → 36%6=0 → haoDong 6.
  - kingWenByBinary: '111111'→1, '000000'→2, '101010'→63 (bottom→top: hạ Ly [1,0,1] + thượng Khảm [0,1,0]).

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement** — công thức spec mục 8; bảng quái số→3-bit bottom→top; flip bit hào; lookup king_wen_map.

- [ ] **Step 4: Run PASS** → PASS.

- [ ] **Step 5: Commit** — `feat(kd): Mai Hoa + king wen map từ nhatnguyet`.

### Task 5: Chế độ số ngẫu nhiên (công thức đã chốt sau phản biện)

**Files:**
- Create: `lib/kinhdich/logic/so_ngau_nhien.dart`
- Test: `test/kinhdich/so_ngau_nhien_test.dart`

**Interfaces:**
- Produces: `class SoNgauNhien { static GieoKetQua calc({required int so1, required int so2, required MaiHoaInput now}); }` — quái thượng = so1 mod 8 (0→8), quái hạ = so2 mod 8 (0→8), **hào động = (so1 + so2 + hourChiIndex(now)) mod 6** (0→6) — phản biện 1a đã chốt.

- [ ] **Step 1: Write failing tests** — so1=17, so2=8, now=(6,8,3,6): quaiThuong 1, quaiHa 8, haoDong = (17+8+6)%6 = 1; **đổi so2 8→9 → haoDong đổi thành 2** (ghim "2 số chi phối hào động"); so1=1_000_000_007 → quaiThuong 7; so1=0 → ArgumentError.

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement** — `%` Dart trả dư không âm; assert số ≥ 1.

- [ ] **Step 4: Run PASS** → PASS.

- [ ] **Step 5: Commit** — `feat(kd): gieo 2 số — hào động (s1+s2+giờ) mod 6`.

### Task 6: Model Que + script build asset khung + loader

**Files:**
- Create: `lib/kinhdich/model/que.dart` (ownership duy nhất — phản biện 5a), `tools/build_kinh_dich_data.py`, `assets/data/kinh_dich/que_64_vi.json`, `lib/kinhdich/data/que_data_loader.dart`
- Modify: `pubspec.yaml` (assets)
- Test: `test/kinhdich/que_data_test.dart`

**Interfaces:**
- Produces: `class Que { final int kingWen; final String ten, tenHan, giaiThuong, giaiImage, luanGiai; final List<Hao> hao; final String binary; }` + `class Hao { final int n; final String? text; }`; `QueDataLoader.loadAll() → Future<List<Que>>`. JSON schema: mảng 64 object `{kingWen, ten, tenHan, binary /*bottom→top*/, quaiThuong, quaiHa, giaiThuong, giaiImage, luanGiai, hao:[]}`.
- Phase 1 content: `ten`/`binary`/`tuong→giaiImage tạm` từ nhatnguyet (VI có sẵn — phản biện 4f); `giaiThuong` giữ nguyên bản tiếng Anh Baynes làm placeholder; `luanGiai` giữ nguyên tinix (VI có sẵn); `tenHan` từ nhatnguyet. Dịch tiếng Việt là Task 11.

- [ ] **Step 1: Write failing test** — load asset: đúng 64 quẻ; kingWen 1..64 duy nhất; binary 6 ký tự khớp (quaiThuong, quaiHa) qua bảng quái Task 4 (cho TẤT CẢ 64 — khép kín với bảng đã được test riêng); chéo kingWenByBinary khớp từng bản ghi; `hao.length == 0`.

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Viết script `tools/build_kinh_dich_data.py`** — đọc `data_sources/` (nhatnguyet: tên/binary/quái/tuong; wilhelm: judgment/image theo King Wen — KHÔNG dùng binary của nó; tinix: luanGiai theo tên quẻ), ghi JSON. Chỉ đọc file cục bộ đã seal, không network. Script cũng xuất `lib/kinhdich/data/king_wen_map.dart` từ nhatnguyet để chéo với hardcode Task 4.

- [ ] **Step 4: Chạy + đăng ký asset** — Run: `python -I tools/build_kinh_dich_data.py --out assets/data/kinh_dich/que_64_vi.json` — Expected: 64 bản ghi.

- [ ] **Step 5: Run PASS** → PASS.

- [ ] **Step 6: Commit** — `feat(kd): Que model + asset khung 64 quẻ + loader`.

### Task 7: KetQuaGieo + quẻ biến + serialize (có field AI output)

**Files:**
- Create: `lib/kinhdich/logic/que_bien.dart`, `lib/kinhdich/model/ket_qua_gieo.dart`
- Test: `test/kinhdich/que_bien_test.dart`

**Interfaces:**
- Consumes: `Que` + loader (Task 6), `LunarService`/`MaiHoa`/`SoNgauNhien` (Task 3-5).
- Produces: `class KetQuaGieo { final Que queGoc; final Que queBien; final int haoDong; final DateTime thoiDiem; final String cheDo; final String? luanGiaiAI; }` + `toJson()` (cheDo, haoDong, thoiDiem ISO8601, kingWenGoc, kingWenBien, luanGiaiAI — không lưu text quẻ, tra lại từ all64) + `static KetQuaGieo fromJson(Map json, List<Que> all64)` (rehydrate lịch sử Task 9); `class QueBienResolver { static Que resolve(Que goc, int haoDong, List<Que> all64); }`.

- [ ] **Step 1: Write failing test** — resolve(Độn, 5, all64) → kingWen 56; haoDong ngoài 1..6 → ArgumentError; roundtrip toJson→fromJson với all64 → bằng bản gốc (kể cả luanGiaiAI null và non-null).

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement** — flip bit hào, tra map, rehydrate từ kingWen.

- [ ] **Step 4: Run PASS** → PASS.

- [ ] **Step 5: Commit** — `feat(kd): KetQuaGieo serialize + field AI output`.

### Task 8: UI Kinh Dịch — home sketch + gieo + kết quả + chi tiết + tự lưu

**Files:**
- Create: `lib/kinhdich/pages/home_page.dart`, `lib/kinhdich/pages/gieo_page.dart`, `lib/kinhdich/pages/ket_qua_page.dart`, `lib/kinhdich/pages/que_chi_tiet_page.dart`, `lib/kinhdich/kinhdich_controller.dart`
- Test: `test/kinhdich/gieo_flow_test.dart`

**Interfaces:**
- Consumes: Task 3-7. Việc LƯU lịch sử nằm ở Task 9 (sau khi repository có) — Task 8 chỉ render + controller, widget test không đụng DB.
- Produces: `KinhdichController` (Riverpod Notifier): `gieoMaiHoa()`, `gieoSố(int so1, int so2)`, state `AsyncValue<KetQuaGieo?>`; HomePage đúng sketch doc mục 11 (hộp GIEO QUẺ nổi + 2 card Tarot/Tử Vi + quẻ gần nhất — quẻ gần nhất nối ở Task 9).

- [ ] **Step 1: Write failing widget test** — pump HomePage: thấy hộp "GIEO QUẺ" + 2 card; tap hộp → GieoPage có 2 nút ≥44px "Gieo theo giờ hiện tại"/"Gieo theo số"; nhập "17"/"8" gieo số → kết quả hiện tên quẻ gốc + "Hào N động" + quẻ biến; validation "0"/"-1"/"abc"/"3.5" → Snackbar lỗi, KHÔNG navigate (phản biện 3b).

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement** — GieoPage: khu Mai Hoa giờ hiện tại (hiện ngày âm + giờ chi trước khi gieo) + khu 2 số (TextField number + nút random điền); KetQuePage: tên quẻ serif accent vàng, vẽ 6 hào SVG (hào động highlight vàng), quẻ biến cạnh, tooltip quy ước (Tết/nhuận/Tý khuya — đọc setting sau Task 10), nút "Xem chi tiết" + "Luận giải sâu (cần key)" disable khi chưa có key; QueChiTietPage: giaiThuong/giaiImage/luanGiai + 6 hào nếu có.

- [ ] **Step 4: Run PASS** → PASS.

- [ ] **Step 5: Manual verify** — gieo Mai Hoa giờ thật, đối chiếu công thức bằng tay 1 lần. Commit: `feat(kd): UI home + gieo + kết quả + chi tiết`.

### Task 9: Lịch sử (SQLite) + nối tự lưu khi gieo

**Files:**
- Create: `lib/core/history/history_repository.dart`
- Modify: `lib/core/nav/main_shell.dart` (tab Lịch sử thật), `lib/kinhdich/kinhdich_controller.dart` (tự lưu), `lib/kinhdich/pages/home_page.dart` (quẻ gần nhất đọc từ repo)
- Test: `test/core/history_repository_test.dart`

**Interfaces:**
- Produces: `class HistoryRepository { Future<int> add({required String phanLoai, required DateTime ngayGio, required Map<String,dynamic> inputJson, required Map<String,dynamic> ketQuaJson, String? ghiChu}); Future<List<HistoryEntry>> getAll({String? phanLoai, int? limit}); Future<void> updateKetQuaJson(int id, Map<String,dynamic> ketQuaJson); Future<void> deleteAll(); }` — table `lich_su(id INTEGER PK AUTOINCREMENT, phan_loai TEXT, ngay_gio TEXT ISO8601, input_json TEXT, ket_qua_json TEXT, ghi_chu TEXT)`; **controller gieo xong gọi `add` ngay** (phản biện 3b — không cần nút lưu riêng); Task 10 dùng `updateKetQuaJson` ghi output AI.

- [ ] **Step 1: Write failing test** — ffi in-memory: add 2 bản ghi phân loại khác nhau → getAll length 2, getAll('kinhdich') length 1, getAll(limit:1) length 1; updateKetQuaJson lưu AI output → getAll thấy luanGiaiAI; deleteAll → 0; roundtrip JSON không mất trường.

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement repository** + nối controller (gieo xong tự add) + tab Lịch sử hiển thị danh sách mới nhất, tap mở KetQuaPage qua `KetQuaGieo.fromJson(ketQuaJson, all64)`.

- [ ] **Step 4: Run PASS** → PASS (sqflite_common_ffi trên Windows: README ghi "Windows: nothing to copy" — phản biện vòng 2 đã xác minh, không cần thao tác thêm; nếu vẫn lỗi môi trường → báo chủ nhân, KHÔNG tự cài thêm gì).

- [ ] **Step 5: Manual verify emulator** — gieo → tự hiện trong tab Lịch sử → mở lại → xóa toàn bộ. Commit: `feat(core): lịch sử + tự lưu khi gieo`.

### Task 10: Settings + AI service + Luận giải sâu

**Files:**
- Create: `lib/core/settings/settings_repository.dart`, `lib/core/settings/settings_page.dart`, `lib/core/ai/ai_service.dart`, `lib/core/ai/prompts.dart`
- Modify: KetQuaPage (nối nút AI), SettingsRepository đọc setting Tý/mốc năm/nhuận → controller dùng (mốc năm: Tết default / Lập Xuân; Tý khuya default ngày hiện tại — phản biện 1b/1c)
- Test: `test/core/ai_service_test.dart`, `test/core/settings_repository_test.dart`

**Interfaces:**
- Produces: `SettingsRepository` (shared_preferences: aiApiKey/aiBaseUrl/aiModel — default `''`; namChiMoc: 'tet'|'lapXuan' default 'tet'; tyMoNgayMoi: bool default false) + `AiService(this.baseUrl, this.apiKey, this.model).chat(List<Map<String,String>> messages) → Future<String>` — POST `{baseUrl}/chat/completions`, `Authorization: Bearer`, body `{model, messages, stream: false}` (deviation có chủ ý khỏi "hiển thị stream" của doc mục 10 — load-then-show phase 1), parse `choices[0].message.content`; lỗi → `AiException` message tiếng Việt. `KdPrompts.build(KetQuaGieo, cauHoi)` — prompt VI + JSON {tenQue, haoDong, tenQueBien, giaiThuong, cauHoi}.
- **Hành vi dialog AI định nghĩa (phản biện 3d)**: đang load có spinner + nút đóng (đóng = hủy bỏ kết quả, KHÔNG lưu); lỗi mạng/401 → dialog hiện message VI + nút thử lại/đóng; response rỗng → "Không nhận được nội dung — thử lại".

- [ ] **Step 1: Write failing tests** — settings roundtrip + default key `''`; ai_service với fake HttpServer 127.0.0.1: 200 content "OK" → "OK"; 401 → AiException "key không đúng"; timeout; body rỗng choices → exception "không nhận được nội dung".

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement** — Settings page: key (obscureText, KHÔNG log/in key), base URL, model, 2 dropdown setting mốc năm + Tý; nút Lưu. KetQuaPage: dialog AI theo hành vi trên, xong thì `updateKetQuaJson` ghi `luanGiaiAI` vào bản ghi lịch sử hiện có.

- [ ] **Step 4: Run PASS** → PASS.

- [ ] **Step 5: Manual verify** — với key thật nếu chủ nhân cung cấp; nếu không, ghi "chưa verify provider thật". Commit: `feat(core): settings + AI + lưu output AI`.

### Task 11: Dịch tiếng Việt 64 quẻ (dịch tay AI, 4 đợt — phản biện 5c)

**Files:**
- Modify: `assets/data/kinh_dich/que_64_vi.json` (giaiThuong, giaiImage → tiếng Việt), `data_sources/dich_xu_dien.md` (ghi nguồn từng entry)

**Interfaces:**
- Consumes: nền Baynes EN từ `data_sources/wilhelm_iching_translation.js` (Task 2 — file `.js`, có `wilhelm_judgment`) + Hán văn CC0 (opencosmos) đối chiếu; tinix luanGiai đã là VI — chỉ soát.

- [ ] **Step 1-4: Dịch theo 4 đợt × 16 quẻ** (quẻ 1-16, 17-32, 33-48, 49-64) — mỗi đợt: dịch giaiThuong + giaiImage (nguồn Baynes EN, đối chiếu Hán văn), ghi entry vào `dich_xu_dien.md` (quẻ nào lấy từ đâu), chạy lại `que_data_test` (thêm assert: text VI không rỗng, không còn bản Anh sót trong giaiThuong/giaiImage).

- [ ] **Step 5: Commit** — `feat(kd): dịch tiếng Việt 64 quẻ (4 đợt)` — trình chủ nhân duyệt gom cuối theo checklist (spec 7.12) kèm `dich_xu_dien.md`.

### Task 12: Data credits + Disclaimer

**Files:**
- Create: `lib/core/data_credits/data_credits_page.dart`
- Modify: Settings page (link "Nguồn dữ liệu"), banner disclaimer

- [ ] **Step 1: Implement** — credits liệt kê CHÍNH XÁC 6 mục: nhatnguyet (CC BY 4.0), tinix-bazi-pro (không LICENSE — bản cá nhân), iching-wilhelm-dataset (MIT đóng gói; text Baynes — bản cá nhân), opencosmos-ai/iching (CC0), vnlunar (BSD-3), fonts Cormorant/Outfit; disclaimer "Chỉ mang tính tham khảo tinh thần — không phải lời khuyên y tế/tài chính" hiện lần đầu mở app + ở mọi trang kết quả.

- [ ] **Step 2: Manual verify** — đúng 6 mục, banner hiện đúng lúc.

- [ ] **Step 3: Commit** — `feat(core): credits + disclaimer`.

### Task 13: Build APK + smoke test emulator

- [ ] **Step 1:** `flutter build apk --debug` → thành công.
- [ ] **Step 2:** Cài + mở trên emulator: gieo Mai Hoa → kết quả → tự lưu → tab Lịch sử xem lại → gieo 2 số → AI dialog không key → settings lưu key/mốc → credits → xóa lịch sử → không crash.
- [ ] **Step 3:** `flutter test` toàn bộ → PASS.
- [ ] **Step 4:** Commit: `chore: phase 1 smoke test pass`.

## Phần để người thực hiện tự quyết (không hỏi lại)

- Tên class/test phụ cụ thể hơn; tổ chức provider Riverpod; chi tiết bố cục widget trong khung UX đã chốt.
- Vị trí `king_wen_map.dart` hardcode (Task 4) vs sinh từ script (Task 6) — miễn 2 nguồn chéo nhau qua test.
- minSdk mặc định Flutter.
- Thiết kế prompt AI chi tiết (khung chỉ chốt phải gửi JSON có cấu trúc + tiếng Việt).
