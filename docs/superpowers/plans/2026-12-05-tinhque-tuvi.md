# Module Tử Vi Đẩu Số (lối Việt) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Lập lá số Tử Vi 12 cung theo lối Việt (khớp lá chuẩn của tuvivietnam.vn và nhatnguyet), xem trên lưới 4×4, có diễn giải offline, AI luận sâu và lưu vào Lịch sử.

**Architecture:** `ziwei_core` (thuần Dart) tính phần lõi; một lớp "quy tắc Việt" tự viết hiệu chỉnh các sao lệch trường phái, độ sáng 5 mức và tự an các sao ziwei_core không có; kết quả đổ vào model riêng `TuViChart` của app. Diễn giải là JSON bundle (nền Nhat Nguyệt + phần tự viết). AI chỉ gọi khi người dùng bấm nút.

**Tech Stack:** Flutter 3.50.1 / Dart 3.14, `flutter_riverpod` ^3.5, `go_router` ^18, `sqflite`, `vnlunar` ^1.2 (đã có), `ziwei_core` ^1.1.0 + `ephemeris_lite` ^1.1.0 (MỚI — MPL-2.0).

**Spec:** `docs/superpowers/specs/2026-12-05-tuvi-design.md` (đã duyệt 2026-12-05) + doc tổng `docs/superpowers/specs/2026-11-29-app-tinh-que-design.md` mục 7.24–26, 7.29–30.

## Global Constraints

- Flutter/Dart, offline-first, theme "Đêm huyền bí", tiếng Việt, **không GetX**, **không dart_iztro**.
- `ziwei_core` 1.1.0 (sha256 `9ada56c42bf6b097274258a94f7907ffaf2fb1bd1c6f1b79dd0953ca5969fde4`) + `ephemeris_lite` 1.1.0 (sha256 `e2f548e002f5c25fcc766c7db63dec24c89de1f9f93de71269a6f04461bd805f`), dùng nguyên bản không sửa — chỉ ghi license MPL-2.0.
- **Cài package và tải dữ liệu Internet phải được chủ nhân duyệt ở PHIÊN CHÍNH** (lệnh có marker `"#DL: src=..; purpose=.."`; file tải về đặt `G:\_KIEMDINH\<ngày>\<gói>\`, scan + seal `!VERIFIED.txt` trước khi dùng; Python đọc file tải chạy bằng `python -I`). Im lặng KHÔNG phải cho phép.
- **Không commit/push khi chủ nhân chưa cho phép.** Bước "Commit" cuối task chỉ chạy khi đã được phép; nếu chưa, bỏ qua và hỏi chủ nhân MỘT lần ở đầu plan.
- Cấu hình ziwei_core bắt buộc (đã kiểm 12/12 ca): `ratHourMode: RatHourMode.currentDay`, `leapMonthStrategy: LeapMonthStrategy.asPrevious`, `CalendarOptions(mode: CalendarMode.localAstronomical, utcOffsetMinutes: 420)`, `ZiweiRuleSelection(sihua: {'geng': 'option2'})`, `gender` truyền đúng từ form. Múi giờ cố định GMT+7.
- Giới tính là dữ liệu **bắt buộc**; nam và nữ phải cho lá khác nhau.
- Model của `ziwei_core` KHÔNG được lộ ra UI (pages chỉ nhận `TuViChart`).
- Diễn giải Nhat Nguyệt là **CC BY-NC 4.0**: credit "Data: Nhat Nguyet (nhatnguyet.org) — CC BY-NC 4.0" bắt buộc ở màn Credits và trong JSON; không dùng thương mại.
- Màu qua `Theme.of(context)`, cấm hex cứng trong widget; icon Material, cấm emoji; touch target ≥ 44px.
- Lịch sử: bảng `lich_su` sẵn có; Tử Vi lưu `phanLoai: 'tuvi'`; output AI nằm trong `ket_qua_json` (`luanGiaiAI`, `cauHoi`).
- Sau mỗi task: `flutter analyze` 0 issue; toàn bộ test đã có vẫn pass (203 test trước plan này).
- Chỉ số dùng chung: can 0 = Giáp…9 = Quý; chi 0 = Tý…11 = Hợi. Toán tử `%` của Dart luôn trả kết quả không âm.
- Dữ liệu gốc (không commit): `C:\Users\Admin\Documents\ZCode\tinhque-khao-sat-tuvi-kymon\` — `fixtures\tuvi_nhatnguyet_12ca.json` (vector 12 ca; test vectors CC BY 4.0), `fixtures\mau-tuvi-2008-08-08-1030.png` (ảnh mẫu), `nhatnguyet-0.4.0-src\` (mã nguồn công thức, MIT).

## Review Focus

1. **Nhập lịch âm ngày không tồn tại** (vd 30 của tháng âm thiếu): đổi âm→dương sẽ trôi sang tháng khác mà người dùng không biết. Kỳ vọng: báo "Ngày âm lịch không hợp lệ", không lập lá sai. → `tuvi_input_test` (Task 2), `nhập âm lịch ngày không có` (Task 8).
2. **Năm sinh ngoài 1900–2199**: engine không đảm bảo. Kỳ vọng: thông báo tiếng Việt, không crash. → `tuvi_input_test` (Task 2).
3. **23:59 và 00:01 của cùng một đêm**: phải cho hai ngày âm khác nhau (không đổi ngày lúc 23h). Trụ ngày/giờ in ra lúc 23:xx theo ziwei_core — **trang mẫu chưa kiểm**. → `tuvi_gio_ty_test` (Task 4).
4. **Năm xem nhỏ hơn năm sinh / bằng năm sinh**: kỳ vọng lỗi rõ ràng khi nhỏ hơn; khi bằng thì tuổi = 1 và không có tứ hóa lưu. → `tuvi_nam_xem_test` (Task 4).
5. **Bản ghi lịch sử Tử Vi hỏng JSON**: kỳ vọng thẻ báo "không đọc được", app không crash. → `history_page_test` (Task 11).

---

### Task 1: Cài `ziwei_core` + kiểm cấu hình lối Việt trong app

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/tuvi/logic/tuvi_engine.dart`, `test/tuvi/tuvi_engine_test.dart`, `test/tuvi/tuvi_gioi_tinh_test.dart`
- Create (copy): `test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json`

**Interfaces:**
- Produces: `ZiweiChart lapZiweiCore(DateTime duong, {required bool nam})` — hàm top-level trong `lib/tuvi/logic/tuvi_engine.dart` (tạm public tới Task 3, sau đó là private).

- [ ] **Step 0: Cổng — xin chủ nhân duyệt cài package (bắt buộc, phiên chính).** Hỏi qua AskUserQuestion: thêm `ziwei_core: ^1.1.0` (kéo `ephemeris_lite` ^1.1.0) từ `https://pub.dev/packages/ziwei_core` và `https://pub.dev/packages/ephemeris_lite`, cả hai MPL-2.0. Bị từ chối → DỪNG plan ở đây và báo.

- [ ] **Step 1: Thêm dependency, chạy pub get** — thêm vào `pubspec.yaml` sau `path_provider: ^2.1.6`:
```yaml
  # Engine Tử Vi — thuần Dart, MPL-2.0 (kéo ephemeris_lite); lý do chọn: spec 2026-12-05-tuvi-design.md
  ziwei_core: ^1.1.0
```
Chạy (sau khi được duyệt): `flutter pub get  #DL: src=https://pub.dev/packages/ziwei_core; purpose=engine tu vi`. Mở `pubspec.lock`: 2 dòng `sha256` của `ziwei_core`, `ephemeris_lite` phải trùng Global Constraints. Lệch hash → dừng, báo.

- [ ] **Step 2: Copy fixture** `…\tinhque-khao-sat-tuvi-kymon\fixtures\tuvi_nhatnguyet_12ca.json` → `test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json`. Cấu trúc: `{_credit, _ghiChu, cases: [{id, input: {y, m, d, h, min, gender: 'male'|'female'}, thongTin: {cuc, tenCuc, cungMenh, cungThan, amDuongMenh, canChiNam, …}, cung: [12 × {viTri, tenCung, canChi, laThan, tuanTrung, trietLo, sao: [{ten, loai, mieuVuong?, tuHoa?}]}], daiVan: [{chi (tên chi), tu, den}]}]}`.

- [ ] **Step 3: Viết test fail** — `test/tuvi/tuvi_engine_test.dart` (nhóm `lapZiweiCore`):
```dart
// Helper dùng chung cho mọi test Tử Vi: đọc fixture.
List<Map<String, dynamic>> docCases() => (jsonDecode(
    File('test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json').readAsStringSync())
    as Map<String, dynamic>)['cases'] as List<Map<String, dynamic>>;

test('lapZiweiCore khớp nhatnguyet: Mệnh, Thân, Cục, Tuần, Triệt (12 ca)', () {
  for (final c in docCases()) {
    final i = c['input']!, t = c['thongTin']!;
    final zc = lapZiweiCore(DateTime(i['y'], i['m'], i['d'], i['h'], i['min']), nam: i['gender'] == 'male');
    expect(zc.anchors.palacePositions[0], t['cungMenh'], reason: 'Mệnh ${c['id']}');
    expect(zc.bodyPalace, t['cungThan'], reason: 'Thân ${c['id']}');
    expect([2, 3, 4, 5, 6][zc.anchors.bureau.index], t['cuc'], reason: 'Cục ${c['id']}');
    Set<int> chiCo(String k1, String k2) => {
          for (final p in zc.palaces)
            if (zc.getStarsAtBranch(p.branch).any((s) => s.key == k1 || s.key == k2)) p.branch,
        };
    Set<int> fixture(String khoa) => {
          for (final k in c['cung'] as List)
            if (k[khoa] == true) k['viTri'] as int,
        };
    expect(chiCo('xunkong', 'fuxun'), fixture('tuanTrung'), reason: 'Tuần ${c['id']}');
    expect(chiCo('jiekong', 'fujie'), fixture('trietLo'), reason: 'Triệt ${c['id']}');
  }
});
```

Riêng `test/tuvi/tuvi_gioi_tinh_test.dart` (tên file theo spec §10):
```dart
test('nam và nữ cùng ngày giờ: đại vận ngược chiều', () {
  final nam = lapZiweiCore(DateTime(2008, 8, 8, 10, 30), nam: true).timeline().getDecades();
  final nu = lapZiweiCore(DateTime(2008, 8, 8, 10, 30), nam: false).timeline().getDecades();
  expect(nam.first.branch, nu.first.branch);   // cùng khởi từ cung Mệnh (Mão = 3)
  expect(nam.first.branch, 3);
  expect(nam[1].branch, nu[11].branch);        // chặng 2 của nam là chặng cuối của nữ
});
```

- [ ] **Step 4: Chạy** `flutter test test/tuvi/tuvi_engine_test.dart` → FAIL (`lapZiweiCore` chưa định nghĩa).

- [ ] **Step 5: Implement `lapZiweiCore`**: `ZiweiChart.fromZonedTime(ZonedTime(year:, month:, day:, hour:, minute:, second: 0, offsetMinutes: 420), ZiweiOptions(...))` với đúng cấu hình ở Global Constraints; `ZiweiGender.male` khi `nam`.

- [ ] **Step 6: Chạy lại** → PASS. **Step 7: Commit** `feat(tuvi): cài ziwei_core + kiểm cấu hình lối Việt trên 12 ca`

---

### Task 2: `TuViInput`, model `TuViChart`, tên tiếng Việt

**Files:**
- Create: `lib/tuvi/model/tuvi_input.dart`, `lib/tuvi/model/tuvi_chart.dart`, `lib/tuvi/model/ten_tieng_viet.dart`
- Test: `test/tuvi/tuvi_input_test.dart`, `test/tuvi/tuvi_chart_json_test.dart`, `test/tuvi/ten_tieng_viet_test.dart`

**Interfaces:**
- Produces:
  - `enum GioiTinh { nam, nu }`
  - `class TuViInput` — `TuViInput({required int ngay, required int thang, required int nam, required int gio, required int phut, required GioiTinh gioiTinh, bool laAmLich = false, bool thangNhuan = false, String hoTen = '', int? namXem})`; `final int namXem` (null → năm hiện tại); `DateTime get thoiDiemDuong`; `Map<String, dynamic> toJson()`; `factory TuViInput.fromJson(Map<String, dynamic>)`.
  - `typedef CanChi = ({int can, int chi});`
  - `enum DoSong { mieu, vuong, dac, binh, ham }` · `enum TuHoa { loc, quyen, khoa, ky }` · `enum LoaiSao { chinhTinh, phuTinh, tapDieu, vong }`
  - `class TuViSao { final String ten; final LoaiSao loai; final DoSong? doSong; final Set<TuHoa> tuHoa; }`
  - `class TuViCung { final int chi, chiCung, can; final bool laThan, tuanTrung, trietLo; final int? tuoiBatDauDaiVan; final List<TuViSao> sao; }` — `chiCung`: 0 Mệnh, 1 Huynh Đệ, 2 Phu Thê, 3 Tử Tức, 4 Tài Bạch, 5 Tật Ách, 6 Thiên Di, 7 Nô Bộc, 8 Quan Lộc, 9 Điền Trạch, 10 Phúc Đức, 11 Phụ Mẫu.
  - `class DaiVan { final int chi, tuoiBatDau, tuoiKetThuc; }`
  - `class TuViChart` — `final TuViInput input; final int ngayAm, thangAm, namAm; final bool thangNhuanAm, duongNam; final int cuc; final String tenCuc, napAmBanMenh, chuMenh, chuThan; final int cungMenh, cungThan, namXem, tuoi; final CanChi truNam, truThang, truNgay, truGio; final List<TuViCung> cung; (12, index = chi) final List<DaiVan> daiVan; (12) final DaiVan? daiVanHienTai; final Map<String, TuHoa> tuHoaLuu;` + `toJson()` / `fromJson()`.
  - `ten_tieng_viet.dart`: `const List<String> tenCan, tenChi, tenCung`; `String chuDoSong(DoSong)` → 'M','V','Đ','B','H'; `String tenCuc(int cuc)` → 'Thủy Nhị Cục','Mộc Tam Cục','Kim Tứ Cục','Thổ Ngũ Cục','Hỏa Lục Cục'; `String vietTatCan(String can)` → 'G','Ấ','B','Đ','M','K','C','T','N','Q'; `const Map<String, String> tenSao` (key pinyin của ziwei_core → tên tiếng Việt, đủ **115 sao natal** của `chart.starCatalog` kể cả vòng `*_boshi12`, `*_suijian12`, `*_jiangqian12`); `const List<String> tenTuHoa = ['Hóa Lộc', 'Hóa Quyền', 'Hóa Khoa', 'Hóa Kỵ']`.
    > **ĐÍNH CHÍNH 2026-12-06 (đã đếm bằng `chart.starCatalog` thật):** `starCatalog`
    > của `ziwei_core` 1.1.0 có **159 mục** = **115 natal** + **44 `flow_*`**
    > (sao lưu hành, không an trên lá số). Bản plan cũ ghi "115 mục của
    > `chart.starCatalog`" — con số 115 là **số sao natal**, không phải tổng
    > catalog. App map 123 key trong `tenSao` (115 natal + 8 `flow_*` có tên
    > tiếng Việt sẵn) + 12 key trong `tenSaoTuAn` (12 sao tự an, không có
    > trong catalog). 36 `flow_*` còn lại không cần tên — không an trên lá.

- [ ] **Step 1: Viết test fail** — `test/tuvi/tuvi_input_test.dart`:
  - `dương lịch` — `TuViInput(ngay: 8, thang: 8, nam: 2008, gio: 10, phut: 30, gioiTinh: GioiTinh.nam, namXem: 2026).thoiDiemDuong == DateTime(2008, 8, 8, 10, 30)`.
  - `âm lịch 8/7/2008` — `laAmLich: true` → `thoiDiemDuong == DateTime(2008, 8, 8)`.
  - `ngày âm không có: 30/2/2026` → `throwsA(isA<ArgumentError>())` có message chứa 'Ngày âm lịch không hợp lệ'.
  - `ngoài dải 1900–2199` — năm 1899 và 2200 → `throwsA(isA<ArgumentError>())`.
  - `năm xem nhỏ hơn năm sinh` → `throwsA(isA<ArgumentError>())`.
  - `giờ 23:30 giữ nguyên ngày dương đã nhập` → `thoiDiemDuong.hour == 23`.
  - `giờ/phút không hợp lệ: giờ 25, phút 60` → `throwsA(isA<ArgumentError>())`.
  - `toJson/fromJson vòng tròn` — bằng nhau, `namXem` được ghi rõ.

- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement `TuViInput`**: dương → `DateTime(ngay, thang, nam, gio, phut)`; âm → `convertLunar2Solar(ngay, thang, nam, thangNhuan, 7)` rồi kiểm lại bằng `convertSolar2Lunar(d, m, y, 7)` (khớp ngày, tháng, năm, cờ nhuận) — không khớp ném `ArgumentError('Ngày âm lịch không hợp lệ')`; ngoài dải ném `ArgumentError('Ngoài dải năm hỗ trợ 1900–2199')`; `namXem < nam` ném `ArgumentError('Năm xem phải từ năm sinh trở đi')`.

- [ ] **Step 4: Chạy** → PASS.

- [ ] **Step 5: Viết test fail** — `tuvi_chart_json_test.dart`: dựng `TuViChart` tay cho lá chuẩn (spec mục 8.1) → `TuViChart.fromJson(chart.toJson())` cho 12 cung, đủ sao, độ sáng, tứ hóa, 4 trụ, 12 đại vận bằng bản gốc. `ten_tieng_viet_test.dart`: `tenCan.length == 10`, `tenChi.length == 12`, `tenCung.first == 'Mệnh'`, `tenCung.last == 'Phụ Mẫu'`, `vietTatCan('Giáp') == 'G'`, `vietTatCan('Quý') == 'Q'`, `chuDoSong(DoSong.dac) == 'Đ'`.
  > **ĐÍNH CHÍNH 2026-12-06 (đã xác minh bằng fixture):** fixture `tuvi_nhatnguyet_12ca.json` **CÓ** trường `tuHoa` cho 4 sao mỗi ca (ví dụ `anh-mau-nu`: Thái Âm → Hóa Quyền, Tham Lang → Hóa Lộc, Thiên Cơ → Hóa Kỵ, Hữu Bật → Hóa Khoa). Bản plan cũ ghi "rỗng nếu fixture không có tuHoa" — câu này SAI và khiến test bỏ qua đúng thứ cần kiểm. Phải so `tuHoa` với fixture **luôn**, không có nhánh "bỏ qua".

- [ ] **Step 6: Implement** `tuvi_chart.dart` + `ten_tieng_viet.dart`. Tên sao/cung lấy đúng chính tả của nhatnguyet: `nhatnguyet-0.4.0-src\tu_vi_du_lieu.py` (`TEN_CUNG_THEO_OFFSET`, `TEN_CHINH_TINH` + `_NAME_ZH`, `TEN_PHU_TINH`, `TEN_SAO_PHU_MOI_BA_THU`, 3 bảng `TEN_VONG_*`) và `tu_vi_sao_phu_them.py` (`SAO_PHU_THEM`).

- [ ] **Step 7: Chạy** → PASS. **Step 8: Commit** `feat(tuvi): model TuViInput/TuViChart + tên tiếng Việt`

---

### Task 3: Quy tắc Việt — sao, độ sáng, tứ hóa (lớp phủ)

**Files:**
- Create: `lib/tuvi/logic/quy_tac_viet.dart`, `test/tuvi/tuvi_quy_tac_viet_test.dart`
- Modify: `lib/tuvi/logic/tuvi_engine.dart`

**Interfaces:**
- Consumes: `lapZiweiCore` (Task 1), model + tên (Task 2).
- Produces:
  - `class TuViEngine` — `static TuViChart lap(TuViInput input)` (ném `ArgumentError` của `TuViInput`).
  - `class QuyTacViet` (toàn static): `static const List<List<DoSong>> doSongChinhTinh` (14 dòng, thứ tự `['ziwei','tianji','taiyang','wuqu','tiantong','lianzhen','tianfu','taiyin','tanlang','jumen','tianxiang','tianliang','qisha','pojun']`, mỗi dòng 12 giá trị theo chi Tý→Hợi); `static const List<(String, String, String, String)> tuHoaTheoCan` (Lộc, Quyền, Khoa, Kỵ theo can năm — tên tiếng Việt); `static const Set<String> keyKhongDung`; `static CanChi tru(int giaTri)` (tách `can << 4 | chi`); `static String napAmBanMenh(int can, int chi)`.
  - Tứ hóa của sao và tứ hóa lưu năm đều tra từ `tuHoaTheoCan[can]`.
  - `lapZiweiCore` (Task 1) thành hàm private `_lapZiweiCore`.

- [ ] **Step 1: Viết test fail** — `test/tuvi/tuvi_quy_tac_viet_test.dart`:
Helper top-level của file test: `TuViInput _input(Map<String, dynamic> c)` — dựng `TuViInput` từ `c['input']` (`gender == 'male'` → `GioiTinh.nam`, ngược lại `GioiTinh.nu`; `namXem: 2026`).

```dart
test('TuViEngine.lap trùng nhatnguyet: Mệnh/Thân/Cục, mọi sao, độ sáng chính tinh, tứ hóa, đại vận (12 ca)', () {
  for (final c in docCases()) {
    final chart = TuViEngine.lap(_input(c));
    // Mệnh/Thân/Cục
    // Vòng lặp c['cung']: với mỗi sao fixture {ten, loai, mieuVuong?, tuHoa?}:
    //   - tìm trong chart.cung[viTri].sao đúng `ten` → phải có (trừ vòng Tướng Tinh không có trong fixture)
    //   - nếu fixture có mieuVuong → chuDoSong(doSong) bằng nhau
    //   - tập tên Hóa (tenTuHoa[tuHoa.index]) bằng fixture (rỗng nếu fixture không có tuHoa)
    // Chiều ngược: mỗi sao của chart (trừ 3 vong) phải có trong fixture cùng chi
    // tuanTrung/trietLo == fixture; daiVan: 12 chặng, chi + tuổi khớp c['daiVan']
  }
});
test('lá chuẩn: Tử Vi(M) và Thất Sát(V) ở Tỵ; Hữu Bật Hóa Khoa và Thiên Cơ Hóa Kỵ ở Thìn', () {
  final chart = TuViEngine.lap(TuViInput(ngay: 8, thang: 8, nam: 2008, gio: 10, phut: 30, gioiTinh: GioiTinh.nam, namXem: 2026));
  final ty = chart.cung[5].sao.map((s) => '${s.ten}(${s.doSong == null ? '-' : chuDoSong(s.doSong!)})');
  expect(ty, containsAll(['Tử Vi(M)', 'Thất Sát(V)']));
  final thin = chart.cung[4].sao.where((s) => s.tuHoa.isNotEmpty).map((s) => '${s.ten}:${s.tuHoa.single.name}');
  expect(thin, unorderedEquals(['Hữu Bật:khoa', 'Thiên Cơ:ky']));
  expect(chart.truThang.can, 6); expect(chart.truThang.chi, 8); // Canh Thân
  expect(chart.truNgay.can, 6); expect(chart.truNgay.chi, 4);   // Canh Thìn
  expect(chart.truGio.can, 7); expect(chart.truGio.chi, 5);     // Tân Tỵ
});
test('app an Lưu Hà (Tỵ) và Lưu Niên Văn Tinh (Thân)', () {
  final chart = TuViEngine.lap(TuViInput(ngay: 8, thang: 8, nam: 2008, gio: 10, phut: 30, gioiTinh: GioiTinh.nam, namXem: 2026));
  expect(chart.cung[5].sao.map((s) => s.ten), contains('Lưu Hà')); // năm Mậu (can 4) → Tỵ
  expect(chart.cung[8].sao.map((s) => s.ten), contains('Lưu Niên Văn Tinh')); // năm Mậu Tý → Thân
});
```
> **ĐÍNH CHÍNH 2026-12-06:** bản gốc của test này ghi "app **KHÔNG** an Lưu Hà …
> (trang mẫu không tick tùy chọn)" — **SAI**, do đọc nhầm ô trong ảnh mẫu.
> Ảnh `web/crop3-ty.png` in rõ dòng "Lưu Hà" ở cung **Tỵ** (cùng ô Lộc Tồn),
> và nhatnguyet có Lưu Hà ở 12/12 ca fixture (bảng `LUU_HA_VI_TRI` theo can
> năm). ⇒ App **có** an Lưu Hà.
Fixture không ghi `mieuVuong` cho phụ tinh → chỉ so khi fixture có.

- [ ] **Step 2: Chạy** → FAIL.

- [ ] **Step 3: Implement `QuyTacViet` + `TuViEngine.lap`.** Công thức lấy từ nhatnguyet (ghi nguồn "nhatnguyet — MIT" ở đầu file); biến: `gio` = chỉ số chi giờ (`placementInput.hourZhiIndex`), `ngay` = ngày âm dùng an sao, `thang` = tháng âm dùng an sao, `can`/`chi` = can/chi năm âm, `locTon` = chi của sao Lộc Tồn trên lá.

*Độ sáng 14 chính tinh*: bảng `CHINH_TINH_DIGNITY` (`tu_vi_du_lieu.py` dòng 113–129).

*Tứ hóa*: bảng `TU_HOA_THEO_CAN` (`tu_vi_du_lieu.py` dòng 88–100; can Canh = Thái Dương, Vũ Khúc, Thiên Đồng, Thái Âm). Dùng bảng này cho `tuHoa` của sao; test chéo ngầm với fixture.

*Tự an 9 sao ziwei_core không có*:
- Thiên Quý: `(4 + gio - (ngay - 1) + 1) % 12`
- Đẩu Quân: `(chi - (thang - 1) + gio) % 12`
- Quốc Ấn: `(locTon + 8) % 12` · Đường Phù: `(locTon - 7) % 12`
- Thiên Giải: `(8 + thang - 1) % 12` · Địa Giải: `(7 + thang - 1) % 12` · Thiên Y: `(1 + thang - 1) % 12`
- Thiên La: luôn ở Thìn (chi 4)
- Lưu Niên Văn Tinh: bảng theo can `(5, 6, 8, 9, 8, 9, 11, 0, 2, 3)`

> **BỔ SUNG 2026-12-06 (đã kiểm 144/144 ô khớp fixture):** 4 sao tự an thêm,
> theo `tu_vi_sao_phu_them.py` (nhatnguyet):
> - Lưu Hà: bảng theo can `(9, 10, 7, 4, 5, 6, 8, 3, 11, 2)`
> - Hoa Cái: `(4, 1, 10, 7)[chi % 4]`
> - Kiếp Sát: `(5, 2, 11, 8)[chi % 4]`
> - Địa Võng: luôn ở Tuất (chi 10)
>
> 12 sao này **không có** trong catalog `ziwei_core` ⇒ tên tiếng Việt đặt ở
> bảng riêng `tenSaoTuAn` (`ten_tieng_viet.dart`), KHÔNG nhét vào `tenSao`
> (đó là map theo key catalog).

*Ghi đè vị trí các sao ziwei_core đặt theo lối Trung*:
- Hỏa Tinh / Linh Tinh: `r = chi % 4`; (khởi Hỏa, khởi Linh) = `r == 2 ? (1, 3) : r == 0 ? (2, 10) : r == 1 ? (3, 10) : (9, 10)`; `s = (nam và can dương) hoặc (nữ và can âm) ? +1 : -1`; Hỏa = `(khoiHoa + s * gio) % 12`; Linh = `(khoiLinh - s * gio) % 12`.
- Giải Thần: `(10 - chi) % 12`
- Thiên Khôi: bảng theo can `(1, 0, 11, 11, 1, 0, 6, 6, 3, 3)`; Thiên Việt = `(8 - khoi) % 12`

*Bỏ* (`keyKhongDung`, không đưa vào lá): `yinsha`, `tianyue_minor`, `feilian`, `nianjie`, `tianwu`, `dahao`, mọi key kết thúc bằng `_jiangqian12` (vòng Tướng Tinh). `xunkong`/`fuxun` → cờ `tuanTrung`; `jiekong`/`fujie` → cờ `trietLo`.
> **`dahao` bị bỏ vì nguồn SAI:** nhatnguyet đặt Đại Hao ở **vòng Bác Sỹ**
> (`dahao_boshi12`) — đúng vị trí fixture; `dahao` đứng riêng của `ziwei_core`
> là sao khác, không có trên lá số.
>
> **ĐÍNH CHÍNH 2026-12-06:** bản gốc của plan ghi "**Không an Lưu Hà** (trang mẫu
> không an khi không tick tùy chọn — đã đọc ảnh cung Thìn)" — **SAI**, do đọc
> nhầm ô trong ảnh mẫu. Ảnh `web/crop3-ty.png` in rõ dòng "Lưu Hà" ở cung
> **Tỵ** (cùng ô Lộc Tồn), và nhatnguyet có Lưu Hà ở 12/12 ca fixture ⇒
> **app an Lưu Hà**.

*Đổ vào `TuViChart`*: `ngayAm/thangAm/namAm/thangNhuanAm` từ `chart.facts.lunarDate`; `duongNam = can % 2 == 0`; trụ từ `chart.anchors.lunar` (`ganzhiStem`, `ganzhiBranch`); `cuc = [2,3,4,5,6][anchors.bureau.index]`; `chuMenh/chuThan` = `tenSao[starCatalog[lifeMaster].key]` (tương tự `bodyMaster`); `cungMenh = anchors.palacePositions[0]`; `cung[chi].chiCung = palaces[chi].palaceId`; `cung[chi].can = palaceStems[chi]`; `tuoiBatDauDaiVan` từ `timeline().getDecades()` (node có `branch == chi` → `startAge`); `tuoi = namXem - namAm + 1`; `daiVanHienTai` = chặng có `tuoiBatDau <= tuoi <= tuoiKetThuc`; `tuHoaLuu` = `{}` khi `namXem == namAm`, ngược lại map 4 sao của `tuHoaTheoCan[(namXem + 6) % 10]`.

> **CHỐT RÕ (2026-12-06) — trường hợp `namXem == namAm` (tuổi 1):**
> - `tuHoaLuu` = `{}` (rỗng) — không có tứ hóa lưu năm vì chưa qua năm nào.
> - `daiVanHienTai` = **null** chỉ khi tuổi KHÔNG nằm trong chặng nào; ở tuổi 1 thì
>   đúng là không chặng nào (chặng đầu của fixture bắt đầu từ tuổi 2) ⇒ null.
>   Không suy ra "namXem == namAm ⇒ không có đại vận".
> - `daiVan` (danh sách 12 chặng) vẫn đầy đủ 12 phần tử, không rỗng.

- [ ] **Step 4: Chạy** → PASS. Nếu lệch ngoài danh sách trên → DỪNG, ghi lại mục lệch + ca, báo chủ nhân (không "sửa cho khớp" từng ca).
- [ ] **Step 4b: Thêm test giới tính** vào `test/tuvi/tuvi_gioi_tinh_test.dart`: cùng ngày giờ 08/08/2008 10:30 — nam (Dương Nam) có Hỏa Tinh ở **Mùi (chi 7)**, Linh Tinh ở Tỵ (chi 5); nữ (Dương Nữ) có Hỏa Tinh ở Dậu (chi 9), Linh Tinh ở Mão (chi 3). FAIL → sửa công thức Hỏa–Linh.
  > **ĐÍNH CHÍNH 2026-12-06 (đã xác minh bằng fixture 12 ca):** giá trị kỳ vọng cũ ghi "nam có Hỏa Tinh ở **Ngọ** (chi 6)" — SAI. Fixture `anh-mau-nam`: Hỏa Tinh = **Mùi (chi 7)**, Linh Tinh = Tỵ (chi 5). Nhánh nữ (Dậu 9 / Mão 3) ĐÚNG nguyên. Công thức ở Step 3 là ĐÚNG (đã chạy 12/12 ca khớp fixture với `am_duong_nam_nu = gioi_sign * am_duong_can_sign`); chỉ giá trị viết tay bị lệch.
- Ghi chú về Tuần/Triệt: spec §8.1 ghi "Tuần, Triệt ở Dần–Mão" là suy đoán đã bị bác — ảnh cắt cung Dần của lá mẫu không in nhãn Tuần/Triệt (xem lại 2026-12-05). App dùng theo nhatnguyet = ziwei_core (lá chuẩn: Tuần Thân–Dậu, Triệt Tý–Sửu) và ghim bằng fixture; UI chỉ vẽ viền mảnh, không in chữ "Tuần"/"Triệt" to.
- [ ] **Step 5: Commit** `feat(tuvi): quy tắc Việt — sao, độ sáng, tứ hóa khớp nhatnguyet 12 ca`

---

### Task 4: Ghim giờ Tý, tháng nhuận, năm xem

**Files:**
- Create: `test/tuvi/tuvi_gio_ty_test.dart`, `test/tuvi/tuvi_thang_nhuan_test.dart`, `test/tuvi/tuvi_nam_xem_test.dart`

- [ ] **Step 1: Viết test** (ghi chú đầu file: "Trang mẫu chưa kiểm giờ Tý muộn — chuẩn theo nhatnguyet"):
  - `tuvi_gio_ty_test.dart`: `23:30 05/12/2026` → `ngayAm == 27`, `thangAm == 10`, `cungMenh == 11` (Hợi — theo fixture `ty-khuya-2330`); `00:30 06/12/2026` → `ngayAm == 28`, `thangAm == 10`, `cungMenh` bằng fixture `ty-som-0030` (tra file, không đoán).
  - `tuvi_thang_nhuan_test.dart`: `28/07/2025 06:00 nữ` và `16/08/2025 06:00 nữ` → `thangAm == 6`, `thangNhuanAm == true`, `cungMenh`/vị trí Tử Vi khớp fixture.
  - `tuvi_nam_xem_test.dart`: lá chuẩn `namXem: 2026` → `tuoi == 19`, `daiVanHienTai!.tuoiBatDau == 12`, `daiVanHienTai!.chi == 4` (Thìn, 12–21); `namXem: 2008` → `tuoi == 1`, `tuHoaLuu` rỗng, `daiVanHienTai == null`; `tuHoaLuu` của 2026 (can Bính) = {Thiên Đồng: loc, Thiên Cơ: quyen, Văn Xương: khoa, Liêm Trinh: ky}.
    > **GHI CHÚ (2026-12-06):** kỳ vọng "Thìn 12–21" ở đây là của lá chuẩn **NAM** (fixture `anh-mau-nam`: chặng 2 = Thìn 12–21 ✓). Lá chuẩn **NỮ** (`anh-mau-nu`, cùng cung Mệnh Mão) có chặng 2 = **Dần 12–21** ⇒ đại vận đi ngược chiều theo giới tính. Kỳ vọng này KHÔNG áp dụng cho nữ.
- [ ] **Step 2: Chạy** `flutter test test/tuvi` → có thể PASS ngay (Task 3 đã đúng) — khi đó các test này là kiểm chứng; FAIL → sửa `TuViEngine.lap` rồi chạy lại.
- [ ] **Step 3: Commit** `test(tuvi): ghim giờ Tý, tháng nhuận, năm xem`

---

### Task 5: Vector bổ sung từ trang (cổng)

**Files:**
- Create (chỉ khi được phép): `test/fixtures/tuvi/tuvi_trang_<ngày>.json`, `test/tuvi/tuvi_trang_test.dart`

- [ ] **Step 1: Hỏi chủ nhân** (AskUserQuestion) có cho phép truy cập `https://tuvivietnam.vn/lasotuvi/ansaotuvi/` để lấy 3 lá: **nữ** 08/08/2008 10:30; **23:30** 05/12/2026 nam; **tuổi Canh** 15/08/1990 10:30 nam. Mục đích: kiểm Hỏa–Linh nữ, giờ Tý muộn, Khôi–Việt tuổi Canh. Im lặng không phải cho phép.
- [ ] **Step 2:** script tạm ở `C:\tmp\ZCodeScratch\tinhque-tuvi\` (không commit) in dự đoán của `TuViEngine.lap` cho 3 lá (12 cung × chính tinh + độ sáng + phụ tinh + tạp diệu, tứ hóa, Tuần/Triệt, đại vận, 4 trụ) — in **trước** khi mở trang.
- [ ] **Step 3:** mở trang, lập từng lá (form `AnSaoTV`, để trống tab "Tùy chọn an sao"), chụp; **cắt + phóng to từng cung** rồi đọc; ghi ngay vào `test/fixtures/tuvi/tuvi_trang_<ngày>.json` (cùng cấu trúc `cung`/`sao` như fixture 12 ca).
- [ ] **Step 4:** `tuvi_trang_test.dart` so app với vector vừa đọc. Lệch → DỪNG, báo chủ nhân kèm ảnh + giá trị app; khớp → Commit `test(tuvi): vector bổ sung từ trang (nữ, 23:30, tuổi Canh)`.
- [ ] **Không được phép:** bỏ qua task; ghi "chưa kiểm với trang: lá nữ, 23:30, tuổi Canh" vào báo cáo cuối.

---

### Task 6: Diễn giải offline — repository + nghĩa 12 cung + tứ hóa (tự viết)

**Files:**
- Create: `lib/tuvi/data/tuvi_data_repository.dart`, `assets/data/tuvi/dien_giai_cung.json`, `assets/data/tuvi/dien_giai_tu_hoa.json`
- Modify: `pubspec.yaml` (assets)
- Test: `test/tuvi/tuvi_data_repository_test.dart`, `test/tuvi/tuvi_dien_giai_data_test.dart`

**Interfaces:**
- Produces:
  - `class ChuDe { final String nguon; final String tomTat; final List<String> doan; }` (`nguon` ∈ {'tu-viet', 'nhatnguyet'})
  - `class ChuDeSao extends ChuDe { final Map<String, String> theoDoSong; }` (khóa 'M','V','Đ','B','H')
  - `class TuViDienGiai` — `final Map<String, ChuDe> cung; final Map<String, ChuDeSao> sao; final Map<String, ChuDe> saoTaiCung; final Map<String, ChuDe> tuHoa;` + `static String khoaSaoTaiCung(String tenSao, String tenCung, String tenChi) => '$tenSao|$tenCung|$tenChi';` + `List<ChuDe> docCho(TuViCung cung, TuViSao sao)` (nghĩa cung + nghĩa sao + các đoạn "sao tại cung" khớp (sao, tên cung, tên chi)).
  - `abstract final class TuViDataRepository { static Future<TuViDienGiai> load(); }` — `rootBundle`, nạp một lần rồi cache.
  - `final tuViDienGiaiProvider = FutureProvider<TuViDienGiai>((ref) => TuViDataRepository.load());` (cùng file).
- Schema JSON (đầu mỗi file): `{"_credit": "…", …}`; `dien_giai_cung.json`: `{"cung": {"Mệnh": {"nguon": "tu-viet", "tomTat": "…", "doan": ["…"]}, …}}`; `dien_giai_tu_hoa.json`: `{"tuHoa": {"Hóa Lộc": {"nguon": "tu-viet", "tomTat": "…", "doan": ["…"]}, …}}`.

- [ ] **Step 1: Viết test fail** — `tuvi_dien_giai_data_test.dart` (đọc 2 file qua `rootBundle.loadString`, gọi `rootBundle.clear()` trong `setUp`): đủ đúng 12 cung đúng tên `tenCung`; đủ 4 khóa `tenTuHoa`; mọi mục có `nguon`, `tomTat` không rỗng, `doan` không rỗng; file chứa `_credit`. `tuvi_data_repository_test.dart`: `load()` trả `TuViDienGiai` có 12 cung; `khoaSaoTaiCung('Tử Vi','Mệnh','Tỵ') == 'Tử Vi|Mệnh|Tỵ'`; `docCho` với map rỗng trả rỗng.
- [ ] **Step 2: Chạy** → FAIL.
- [ ] **Step 3: Viết 2 JSON** (tự viết, 12 cung × 3–5 câu; 4 hóa × 3–4 câu; nhãn "tham khảo") + khai báo asset trong `pubspec.yaml`: `- assets/data/tuvi/`.
- [ ] **Step 4: Implement repository.** **Step 5: Chạy** → PASS. **Step 6: Commit** `feat(tuvi): diễn giải offline — nghĩa 12 cung, tứ hóa, repository`

---

### Task 7: Import diễn giải Nhat Nguyệt (cổng tải)

**Files:**
- Create: `tools/tuvi_knowledge_import.py`, `assets/data/tuvi/dien_giai_sao.json`, `assets/data/tuvi/dien_giai_sao_tai_cung.json`
- Test: thêm case vào `test/tuvi/tuvi_dien_giai_data_test.dart`

**Interfaces:**
- Consumes: schema `ChuDe`/`ChuDeSao` (Task 6). `TuViDienGiai.sao`, `.saoTaiCung` được nạp từ 2 file mới (sửa `load()`).
- Produces: `python -I tools/tuvi_knowledge_import.py tai <thư mục đích>` (gọi `https://datasets-server.huggingface.co/rows?dataset=nhatnguyet/ziwei-knowledge&config=<config>&split=train&offset=<n>&length=100` cho 4 config `star`, `major-star-in-palace`, `minor-star-in-palace`, `four-transformations`; ghi `<config>-<offset>.json`); `python -I tools/tuvi_knowledge_import.py nhap <thư mục> assets/data/tuvi` (chỉ giữ trường `_vi`; bỏ `classical`, `*_en`, `*_zh`).

- [ ] **Step 1: Cổng — hỏi chủ nhân** cho phép gọi API của Hugging Face (URL trên, nguồn `https://huggingface.co/datasets/nhatnguyet/ziwei-knowledge`, CC BY-NC 4.0, ~37 request). Bị từ chối → chuyển sang nhánh "không tải" ở cuối task.
- [ ] **Step 2:** viết test fail: `dien_giai_sao.json` có mục cho 14 chính tinh + 12 phụ tinh chính (`Lộc Tồn, Kình Dương, Đà La, Thiên Khôi, Thiên Việt, Tả Phù, Hữu Bật, Văn Xương, Văn Khúc, Địa Không, Địa Kiếp, Thiên Mã`), mỗi mục `nguon == 'nhatnguyet'`; `dien_giai_sao_tai_cung.json` có khóa `'Tử Vi|Mệnh|Tỵ'` và `'Thiên Tướng|Mệnh|Mão'`; `_credit` của cả hai chứa "CC BY-NC 4.0".
- [ ] **Step 3: Tải** (sau khi được duyệt; lệnh có marker `#DL: src=https://huggingface.co/datasets/nhatnguyet/ziwei-knowledge; purpose=dien giai tu vi`) vào `G:\_KIEMDINH\<ngày>\ziwei-knowledge\`; scan theo `G:\_KIEMDINH\_README.md`, tạo `!VERIFIED.txt`.
- [ ] **Step 4: Khảo sát + import** — in cấu trúc thật của một đơn vị mỗi config (tên cột có thể lệch chút với mô tả trên trang); `nhap` xuất 2 JSON: `dien_giai_sao.json` `{"_credit": "Data: Nhat Nguyet (nhatnguyet.org) — CC BY-NC 4.0", "sao": {"<star_vi>": {"nguon": "nhatnguyet", "tomTat": <text_vi đầu>, "theoDoSong": {…}, "doan": [mọi text_vi]}}}`; `dien_giai_sao_tai_cung.json` `{"_credit": …, "muc": {"<star_vi>|<palace_vi>|<branch_vi>": {"nguon": "nhatnguyet", "doan": [mọi text_vi]}}}`. In số mục + kích thước từng file vào báo cáo; `dien_giai_sao_tai_cung.json` > 4 MB → mỗi đơn vị chỉ giữ đoạn `text_vi` đầu rồi ghi chú.
- [ ] **Step 5:** cập nhật `load()` đọc 2 file mới; chạy test → PASS; Commit `feat(tuvi): import diễn giải Nhat Nguyệt (CC BY-NC 4.0)`.
- [ ] **Nhánh không tải:** `dien_giai_sao.json` tự viết cho 14 chính tinh + 12 phụ tinh chính (`nguon: "tu-viet"`), `saoTaiCung` rỗng; test ở Step 2 đổi thành `nguon == 'tu-viet'`; báo chủ nhân. Nhóm `pattern` (37 đơn vị — spec §7.5: "cách cục chỉ hiện khi lá số khớp cách cục có sẵn"): in cấu trúc của 3 đơn vị. Nếu điều kiện khớp là tra được trực tiếp từ `TuViChart` (tên sao + tên cung/chi) → BÁO chủ nhân và mở task riêng, không tự gộp vào task này; nếu không → ghi "cách cục: đợt sau" vào báo cáo.

---

### Task 8: Controller + lưu lịch sử

**Files:**
- Create: `lib/tuvi/logic/tuvi_controller.dart`, `test/tuvi/tuvi_controller_test.dart`

**Interfaces:**
- Consumes: `TuViEngine.lap` (Task 3), `historyRepositoryProvider`, `historyListProvider` (core).
- Produces: `class TuViController extends AsyncNotifier<TuViChart?>` — `Future<TuViChart> lapSo(TuViInput input)`; `void xemLai(TuViChart chart, {int? historyId})`; `Future<void> ghiLuanGiaiAI(String noiDung, String cauHoi)`; `void don()`; `int? get lastHistoryId`; `final tuViControllerProvider = AsyncNotifierProvider<TuViController, TuViChart?>(TuViController.new);`

- [ ] **Step 1: Viết test fail** (override `historyRepositoryProvider` bằng DB in-memory — xem `test/helpers/history_test_helper.dart`): `lapSo` → `state` có chart Mệnh Mão; DB có đúng 1 bản ghi với `phanLoai == 'tuvi'`, `inputJson['ngay'] == 8`, `ketQuaJson['cungMenh'] == 3`; `xemLai` → state = chart truyền vào, `lastHistoryId == 7`; `ghiLuanGiaiAI` → `ketQuaJson` của bản ghi có `luanGiaiAI`, `cauHoi`; `don()` → state null.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement** (lưu: `phanLoai: 'tuvi'`, `ngayGio: input.thoiDiemDuong`, `inputJson: input.toJson()`, `ketQuaJson: chart.toJson()`; lỗi ghi DB không chặn — `debugPrint` như `KinhdichController._luuLichSu`; sau khi lưu `ref.invalidate(historyListProvider)`). **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(tuvi): controller + tự lưu lịch sử`

---

### Task 9: Form nhập

**Files:**
- Create: `lib/tuvi/pages/tuvi_home_page.dart`, `test/tuvi/tuvi_home_page_test.dart`

**Interfaces:**
- Consumes: `tuViControllerProvider` (Task 8). Produces: `class TuViHomePage extends ConsumerStatefulWidget` (route `/tuvi`).
- Key: `tuvi-ho-ten`, `tuvi-lich` (SegmentedButton 'Dương lịch' | 'Âm lịch'), `tuvi-thang-nhuan` (Checkbox), `tuvi-ngay`, `tuvi-thang`, `tuvi-nam`, `tuvi-gio`, `tuvi-phut` (TextField số), `tuvi-gioi-tinh-nam`, `tuvi-gioi-tinh-nu` (ChoiceChip), `tuvi-nam-xem`, `tuvi-ngay-bay-gio`, `tuvi-lap`, `tuvi-loi`.

- [ ] **Step 1: Viết test fail** (kích thước test 360×800 dp: `tester.view.physicalSize = const Size(1080, 2400)`, `devicePixelRatio = 3`, `addTearDown(tester.view.reset)`; `pumpWidget(ProviderScope(overrides: [lichSuOverride(db)], child: const MaterialApp(home: TuViHomePage())))`):
  - `nhập đủ + nam → bấm Lập lá số → gọi controller` (override `tuViControllerProvider` bằng controller giả ghi lại `TuViInput`: nam 2008, giờ 10:30, `gioiTinh == GioiTinh.nam`, `namXem == 2026`).
  - `chưa chọn giới tính → không lập, hiện 'Vui lòng chọn giới tính'`, controller giả không được gọi.
  - `Ngay bây giờ → 5 ô ngày/tháng/năm/giờ/phút đều khác rỗng`.
  - `âm lịch 30/2 → hiện 'Ngày âm lịch không hợp lệ'`.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement**: sau `lapSo` thành công → `context.push('/tuvi/la-so')`; `ArgumentError` → hiện `tuvi-loi`. **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(tuvi): form nhập`

---

### Task 10: Lưới lá số 4×4 + chi tiết cung

**Files:**
- Create: `lib/tuvi/pages/la_so_page.dart`, `lib/tuvi/pages/cung_chi_tiet_page.dart`, `lib/tuvi/pages/widgets/o_cung.dart`, `test/tuvi/la_so_page_test.dart`, `test/tuvi/cung_chi_tiet_page_test.dart`

**Interfaces:**
- Consumes: `TuViChart`, `TuViDienGiai` (`tuViDienGiaiProvider` — `FutureProvider<TuViDienGiai>` đặt trong `tuvi_data_repository.dart`).
- Produces: `class LaSoPage extends ConsumerWidget` — `const LaSoPage({super.key, this.chart})`: có `chart` thì dùng nó, không thì đọc `tuViControllerProvider` (route `/tuvi/la-so`); `class CungChiTietPage extends StatelessWidget { const CungChiTietPage({required this.chart, required this.chi}); static Route<void> route(TuViChart chart, int chi); }`.
- Bố cục 4×4 theo chi (hàng 1 → hàng 4): `[5, 6, 7, 8]` (Tỵ Ngọ Mùi Thân) / `[4, g1, g2, 9]` (Thìn … Dậu) / `[3, g3, g4, 10]` (Mão … Tuất) / `[2, 1, 0, 11]` (Dần Sửu Tý Hợi); `g1…g4` = 4 ô giữa. Key: `tuvi-la-so`, `tuvi-cung-<chi>` (0…11), `tuvi-giua-1…4`. Bọc `InteractiveViewer` (thu phóng, cuộn 2 chiều).

- [ ] **Step 1: Viết test fail** — `la_so_page_test.dart` (chart = `TuViEngine.lap(lá chuẩn)`; pump `MaterialApp(home: LaSoPage(chart: chart))`): có đủ `tuvi-cung-0` … `tuvi-cung-11` và 4 `tuvi-giua-*`; `tuvi-giua-1` chứa '08/08/2008' và '10:30'; `tuvi-giua-2` chứa '2026', '19', 'Dương Nam'; `tuvi-giua-3` chứa 'Thủy Nhị Cục'; `tuvi-cung-5` chứa 'Tử Vi(M)', 'Thất Sát(V)'; `tuvi-cung-3` chứa 'Mệnh' và 'Thiên Tướng(H)'; bấm `tuvi-cung-3` → mở trang có 'Mệnh' và 'Thiên Tướng'. `cung_chi_tiet_page_test.dart`: mỗi sao có dòng `<tên> <chữ độ sáng hoặc rỗng>`; có nhãn nguồn ('Nhat Nguyệt' hoặc 'Tự viết'); sao có tứ hóa hiện đúng 'Hóa Khoa' (Hữu Bật ở Thìn).
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement**: ô cung (`o_cung.dart`) in theo thứ tự: `vietTatCan` + tên chi + tên cung + tuổi đại vận; chính tinh (đậm) kèm `(M)`; phụ tinh + tạp diệu; dòng cuối = vòng Trường sinh · `Tháng N` với `N = (chi - 2) % 12`, quy ước 0 → 12 (suy từ 2 điểm trên ảnh mẫu: Thìn = "Tháng 2", Thân = "Tháng 6" — **chưa xác minh**, ghi chú trong code). 4 ô giữa: (1) họ tên + ngày giờ dương/âm + 4 trụ; (2) năm xem + tuổi + Dương Nam/…; (3) Mệnh + nạp âm + Cục + Chủ Mệnh/Chủ Thân; (4) dòng tóm tắt nhanh (chính tinh cung Mệnh, Cục, đại vận hiện tại) + nút "Luận giải sâu (cần key)" (Task 11 nối vào) + credit "Data: Nhat Nguyet (nhatnguyet.org) — CC BY-NC 4.0". Các sao lưu "L." của trang (Lưu Thiên Mã, Lưu Đà La…) **để đợt sau** — đợt 1 chỉ hiển thị tuổi + tứ hóa lưu ở trang chi tiết cung (nhãn "(lưu)"). **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(tuvi): lưới lá số 4x4 + chi tiết cung`

---

### Task 11: AI luận giải

**Files:**
- Create: `lib/tuvi/logic/tuvi_prompts.dart`, `lib/core/ai/luan_giai_json.dart`, `test/tuvi/tuvi_prompts_test.dart`, `test/core/luan_giai_json_test.dart`
- Modify: `lib/core/ai/ai_luan_giai.dart` (đổi `_catJson` thành `static String? catJson(String raw)` public, thân giữ nguyên), `lib/tuvi/pages/la_so_page.dart`

**Interfaces:**
- Produces: `abstract final class TuViPrompts { static const String system; static List<Map<String, String>> messages(TuViChart chart, String cauHoi); }` — user content = JSON rút gọn (4 trụ, Mệnh/Thân/Cục, 12 cung: chính tinh + độ sáng + tứ hóa, đại vận hiện tại) + câu hỏi; output schema `{"tongQuan", "cauHoi", "loiKhuyen"}`.
- Produces: `class LuanGiaiJson { final String? tongQuan, cauHoi, loiKhuyen; static LuanGiaiJson? tryParse(String raw); List<({String nhan, String noiDung})> get mucHienThi; }` trong `lib/core/ai/luan_giai_json.dart` — schema 3 trường dùng chung cho Tử Vi và Kỳ Môn (plan Kỳ Môn Task 12 dùng lại).

- [ ] **Step 1: Viết test fail** — `tuvi_prompts_test.dart`: `messages` có 2 phần; `system` chứa 'JSON' và 'không bịa'; user chứa 'Thiên Tướng' (chính tinh Mệnh lá chuẩn), chứa câu hỏi, **không chứa** chuỗi pinyin ('tianxiang'). `test/core/luan_giai_json_test.dart`: JSON thường → 3 trường; JSON trong fence ```json → parse được; chữ thừa trước/sau → parse được; chuỗi rác → null; `mucHienThi` bỏ trường rỗng. `test/core/ai_luan_giai_test.dart` vẫn pass (đổi tên hàm).
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement** + nút "Luận giải sâu (cần key)" + ô câu hỏi trong `LaSoPage`: `!settings.hasApiKey` → dialog 'Chưa cấu hình AI' (làm theo `KetQuaPage._goiAI` trong `lib/kinhdich/pages/ket_qua_page.dart`); gọi `AiService.chat(TuViPrompts.messages(...))`; parse được (`LuanGiaiJson.tryParse`) → card các mục, không → text thô; `controller.ghiLuanGiaiAI(raw, cauHoi)`; `ketQuaJson['luanGiaiAI']` có sẵn (mở từ lịch sử) → hiện ngay. **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(tuvi): AI luận giải`

---

### Task 12: Nav 5 tab, route, lịch sử đa module, credits

**Files:**
- Modify: `lib/app.dart`, `lib/core/nav/main_shell.dart`, `lib/core/history/history_provider.dart`, `lib/core/history/history_page.dart`, `lib/core/data_credits/data_credits_page.dart`
- Create: `lib/tuvi/pages/widgets/tu_vi_history_card.dart`
- Test: `test/widget_test.dart`, `test/core/history_page_test.dart`, `test/core/data_credits_test.dart`

**Interfaces:**
- Produces: `class HistoryFilter extends Notifier<String?>` (null = tất cả) + `final historyFilterProvider = NotifierProvider<HistoryFilter, String?>(HistoryFilter.new)`; `historyListProvider` → `repo.getAll(phanLoai: ref.watch(historyFilterProvider))`; `const List<({String? loai, String nhan})> HistoryPage.boLoc = [(loai: null, nhan: 'Tất cả'), (loai: 'kinhdich', nhan: 'Kinh Dịch'), (loai: 'tuvi', nhan: 'Tử Vi')];` (plan Kỳ Môn sẽ thêm 1 dòng).
- Produces: `class TuViHistoryCard extends StatelessWidget { const TuViHistoryCard({super.key, required this.entry}); }`.

- [ ] **Step 1: Viết test fail**:
  - `test/widget_test.dart`: đổi tên thành 'App boot — 5 tab + tab Kinh Dịch mặc định'; thêm `expect(find.text('Kỳ Môn'), findsWidgets)`; bấm tab 'Tử Vi' → `find.byKey(const Key('tuvi-lap'))` thấy.
  - `history_page_test.dart`: thông điệp rỗng mới `'Chưa có bản ghi nào.\nKết quả sẽ tự lưu ở đây.'`; thêm bản ghi `phanLoai: 'tuvi'` (JSON = `TuViEngine.lap(lá chuẩn).toJson()`) → hiện text chứa 'Lá số Tử Vi' và 'Mệnh Mão'; bấm → mở `LaSoPage`; thêm `'bản ghi tuvi hỏng JSON → không đọc được'` (text 'Bản ghi không đọc được (thiếu dữ liệu quẻ).'); `'lọc Kinh Dịch → ẩn bản ghi Tử Vi'`.
  - `data_credits_test.dart`: 'ĐÚNG 9 mục'; `expect(credit.length, 9)`; thêm `firstWhere((c) => c.ten.contains('ziwei_core')).license` chứa 'MPL-2.0'; `firstWhere((c) => c.ten.contains('ziwei-knowledge')).license` chứa 'CC BY-NC 4.0'.
- [ ] **Step 2: Chạy 3 file test** → FAIL. **Step 3: Implement**: `app.dart` — branch Tử Vi: `GoRoute(path: '/tuvi', builder: TuViHomePage, routes: [GoRoute(path: 'la-so', builder: LaSoPage)])`, branch thứ 4 `PlaceholderPage(tieuDe: 'Kỳ Môn')`, Lịch sử xuống cuối; `main_shell.dart` `_tabs` thêm `('Kỳ Môn', Icons.grid_view)` sau Tử Vi (sửa comment '4 tab' → '5 tab'); `HistoryPage` — hàng `SegmentedButton<String>` từ `boLoc`, `entry.phanLoai == 'kinhdich'` → thẻ hiện có, `'tuvi'` → `TuViHistoryCard`, khác → thẻ 'Bản ghi không đọc được (thiếu dữ liệu quẻ).'; `TuViHistoryCard` — tiêu đề 'Lá số Tử Vi — <họ tên hoặc "Không tên">', dòng phụ 'dd/mm/yyyy hh:mm • Mệnh <chi> • <Dương Nam/…>'; `ketQuaJson` thiếu khóa → trả thẻ không đọc được; `DataCreditsPage.credits` thêm 2 mục: `('ziwei_core + ephemeris_lite (pub.dev)', 'MPL-2.0', 'Engine lập lá số Tử Vi Đẩu Số.', 'https://pub.dev/packages/ziwei_core')`, `('Nhat Nguyệt — ziwei-knowledge (Hugging Face)', 'CC BY-NC 4.0', 'Diễn giải tiếng Việt Tử Vi: nghĩa sao, sao tại cung, tứ hóa.', 'https://huggingface.co/datasets/nhatnguyet/ziwei-knowledge')` (sửa comment 'Đúng 7 mục' → 9). **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(tuvi): tab Tử Vi, route, lịch sử đa module, credits`

---

### Task 13: Kiểm cuối

- [ ] `flutter analyze` → 0 issue. `flutter test` → tất cả pass (ghi số test mới).
- [ ] Đo trên emulator (360dp): lưới lá số đọc được, cuộn/thu phóng 2 ngón chạy, xoay ngang ổn; chụp 2 ảnh (dọc/ngang) lưu `C:\tmp\ZCodeScratch\tinhque-tuvi\`.
- [ ] Báo chủ nhân: số test, kích thước APK so với trước (nếu đo được), các điểm "chưa kiểm với trang" (Task 4, Task 5), danh sách text tự viết cần duyệt gom.
