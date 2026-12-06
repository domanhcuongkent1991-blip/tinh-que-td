# Module Kỳ Môn Độn Giáp (Chuyển Bàn) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Lập bàn Kỳ Môn thời gia theo "Chuyển Bàn – Sách Bổ" đúng như tuvivietnam.vn, hiển thị bàn 9 cung, giải nghĩa thành phần, gợi ý hướng/khung giờ, AI luận sâu theo việc cần hỏi, lưu vào Lịch sử.

**Architecture:** Engine thuần Dart tự viết (không có package Dart làm việc này): bát tự + tiết khí (qua `ephemeris_lite` đã cài ở plan Tử Vi) → định cục → địa bàn → trục/trực phù/trực sử → thiên bàn. Phần "cách lập bàn" tách thành lớp riêng để sau này thêm Phi Bàn. Diễn giải/gợi ý là dữ liệu tự viết, gắn nhãn "tham khảo".

**Tech Stack:** Flutter 3.50.1 / Dart 3.14, `flutter_riverpod` ^3.5, `go_router` ^18, `sqflite`, `vnlunar` ^1.2, `ephemeris_lite` ^1.1.0 (MPL-2.0, đã có sau plan Tử Vi).

**Spec:** `docs/superpowers/specs/2026-12-05-ky-mon-don-giap-design.md` (đã duyệt 2026-12-05) + doc tổng `docs/superpowers/specs/2026-11-29-app-tinh-que-design.md` mục 7.27–31.

**Điều kiện trước:** plan Tử Vi (`2026-12-05-tinhque-tuvi.md`) đã xong Task 1 (đã cài `ephemeris_lite`), Task 11 (`lib/core/ai/luan_giai_json.dart`), Task 12 (lịch sử đa module, 5 tab).

## Global Constraints

- Flutter/Dart, offline-first, theme "Đêm huyền bí", tiếng Việt, **không GetX**. **Không gọi mạng tới tuvivietnam.vn lúc chạy.**
- Thuần Dart; không package mới (không tải thêm gì nếu plan Tử Vi đã cài `ephemeris_lite`).
- Múi giờ cố định GMT+7; đầu vào là dương lịch (chưa hỗ trợ âm lịch/múi giờ).
- **Một phương pháp duy nhất: Chuyển Bàn – Sách Bổ (tháo bù, định nguyên theo phù đầu).** Cấm trộn với cách Phi Bàn/Phi Toàn Bàn.
- **Không bịa quy tắc từ 1–2 ví dụ.** Mọi lớp của bàn phải khớp **12 vector** (spec mục 8); quy tắc chưa kiểm trên trang (gửi cung khi trực sử rơi cung 5, giờ 23:xx) phải được ghi chú trong code.
- **Không commit/push khi chủ nhân chưa cho phép.** Bước "Commit" cuối task chỉ chạy khi đã được phép.
- Truy cập trang tuvivietnam.vn để lấy vector mới **phải được chủ nhân đồng ý** (AskUserQuestion); đọc ảnh phải cắt + phóng to vùng bát tự trước khi dùng.
- Màu qua `Theme.of(context)`, cấm hex cứng; icon Material, cấm emoji; touch target ≥ 44px.
- Lịch sử: `phanLoai: 'kymon'`; output AI trong `ket_qua_json` (`luanGiaiAI`, `cauHoi`).
- Sau mỗi task: `flutter analyze` 0 issue; toàn bộ test đã có vẫn pass.
- Chỉ số: can 0 = Giáp…9 = Quý; chi 0 = Tý…11 = Hợi; cung 1…9. Toán tử `%` của Dart luôn trả kết quả không âm.
- Dữ liệu gốc (không commit): `C:\Users\Admin\Documents\ZCode\tinhque-khao-sat-tuvi-kymon\` — `out\kymon-mo-hinh-trang.md` (mô hình + cách sinh vector), `web\kymon-trang-*.png` (ảnh 6 bàn), `fixtures\mau-kymon-2026-12-05-1818.png`.

## Review Focus

1. **Thời điểm sát giờ giao tiết** (trước/sau 1–2 phút): tiết, nguyên, cục phải nhảy đúng. → `kymon_tiet_khi_test` (Task 2), `kymon_engine_test` case ranh giới (Task 5).
2. **Giờ 23:xx (dạ tử)**: trụ ngày/giờ đổi sang hôm sau theo mặc định — **trang chưa kiểm**; bàn vẫn lập được, không crash. → `can_chi_service_test` (Task 1), kiểm trên trang ở Task 6.
3. **Thời điểm ngoài dải 1900–2199**: kỳ vọng lỗi tiếng Việt, không crash. → `kymon_engine_test` (Task 5).
4. **Việc cần hỏi để trống**: vẫn lập được bàn bình thường. → `kymon_home_page_test` (Task 10).
5. **Trực sử rơi đúng cung 5**: gửi cung 2 (giả định — chưa có vector); 8 cửa phải nằm ở 8 cung đôi một khác nhau, 8 thần cũng vậy. → `kymon_engine_test` bất biến (Task 5), kiểm trên trang ở Task 6.

---

### Task 1: `lib/core/lunar/` — dời `LunarService` + `CanChiService`

**Files:**
- Move: `lib/kinhdich/logic/lunar_service.dart` → `lib/core/lunar/lunar_service.dart` (nội dung giữ nguyên)
- Modify: mọi file import `lunar_service.dart` (tìm bằng `grep -rn "lunar_service.dart" lib test`)
- Create: `lib/core/lunar/can_chi_service.dart`, `test/core/can_chi_service_test.dart`
- Move: `test/kinhdich/lunar_service_test.dart` → `test/core/lunar_service_test.dart`

**Interfaces:**
- Produces: `typedef Tru = ({int can, int chi});`
- Produces: `abstract final class CanChiService` — `static const List<String> tenCan, tenChi`; `static int so60(Tru t)` (0 = Giáp Tý…59 = Quý Hợi); `static Tru tuSo60(int so)`; `static List<int> khongVong(Tru t)` (2 chi); `static Tru truNgay(DateTime dt)`; `static Tru truGio(Tru truNgay, int hour)`; `static String ten(Tru t)`.

- [ ] **Step 1: Dời file + sửa import** (chạy `flutter analyze` + `flutter test` để chắc không vỡ gì — chưa có hành vi mới).
- [ ] **Step 2: Viết test fail** — `test/core/can_chi_service_test.dart`:
```dart
test('so60 và tuSo60 là ảnh của nhau', () {
  for (var i = 0; i < 60; i++) { expect(CanChiService.so60(CanChiService.tuSo60(i)), i); }
  expect(CanChiService.ten(CanChiService.tuSo60(49)), 'Quý Sửu');
  expect(CanChiService.ten(CanChiService.tuSo60(57)), 'Tân Dậu');
});
test('trụ ngày: 05/12/2026 = Quý Sửu, 08/08/2008 = Canh Thìn, 25/12/2026 = Quý Dậu', () {
  expect(CanChiService.ten(CanChiService.truNgay(DateTime(2026, 12, 5, 18))), 'Quý Sửu');
  expect(CanChiService.ten(CanChiService.truNgay(DateTime(2008, 8, 8))), 'Canh Thìn');
  expect(CanChiService.ten(CanChiService.truNgay(DateTime(2026, 12, 25))), 'Quý Dậu');
});
test('trụ giờ theo ngũ thử (B1, B4, B6)', () {
  expect(CanChiService.ten(CanChiService.truGio(CanChiService.tuSo60(49), 18)), 'Tân Dậu'); // ngày Quý, giờ Dậu
  expect(CanChiService.ten(CanChiService.truGio(CanChiService.tuSo60(40), 10)), 'Kỷ Tỵ');     // ngày Giáp, giờ Tỵ
  expect(CanChiService.ten(CanChiService.truGio(CanChiService.tuSo60(9), 5)), 'Ất Mão');      // ngày Quý, giờ Mão
});
test('giờ 23:xx dùng trụ ngày của ngày mai (mặc định — chưa kiểm trên trang)', () {
  expect(CanChiService.ten(CanChiService.truNgay(DateTime(2026, 12, 5, 23, 30))), 'Giáp Dần');
  expect(CanChiService.ten(CanChiService.truGio(CanChiService.truNgay(DateTime(2026, 12, 5, 23, 30)), 23)), 'Giáp Tý');
});
test('không vong của thập cú (B1: năm, tháng, ngày, giờ)', () {
  expect(CanChiService.khongVong(CanChiService.tuSo60(42)), [2, 3]);   // Bính Ngọ → Dần Mão
  expect(CanChiService.khongVong(CanChiService.tuSo60(35)), [4, 5]);   // Kỷ Hợi  → Thìn Tỵ
  expect(CanChiService.khongVong(CanChiService.tuSo60(49)), [2, 3]);   // Quý Sửu → Dần Mão
  expect(CanChiService.khongVong(CanChiService.tuSo60(57)), [0, 1]);   // Tân Dậu → Tý Sửu
});
```
- [ ] **Step 3: Chạy** → FAIL. **Step 4: Implement**: `truNgay`: `dt.hour >= 23` → cộng 1 ngày; `(jdFromDate(d, m, y, ) + 49) % 60` (hằng 49 đã kiểm 2 mốc ở test); `truGio`: can giờ Tý theo can ngày = `[0, 2, 4, 6, 8][can % 5]`, `can = (canTy + chiGio) % 10`, `chiGio = (hour + 1) ~/ 2 % 12`; `khongVong`: `cu = so60 ~/ 10 * 10` → `[(cu + 10) % 12, (cu + 11) % 12]`.
- [ ] **Step 5: Chạy** → PASS. **Step 6: Commit** `refactor(core): dời LunarService sang lib/core/lunar + CanChiService (bát tự)`

---

### Task 2: Tiết khí + trụ năm/tháng theo tiết

**Files:**
- Create: `lib/kymon/logic/kymon_tiet_khi.dart`, `test/kymon/kymon_tiet_khi_test.dart`
- Modify: `lib/core/lunar/can_chi_service.dart` (thêm trụ năm/tháng)

**Interfaces:**
- Produces: `enum TietKhi { dongChi, tieuHan, daiHan, lapXuan, vuThuy, kinhTrap, xuanPhan, thanhMinh, cocVu, lapHa, tieuMan, mangChung, haChi, tieuThu, daiThu, lapThu, xuThu, bachLo, thuPhan, hanLo, suongGiang, lapDong, tieuTuyet, daiTuyet }` — `index` = 0…23 tính từ Đông chí.
- Produces: `abstract final class KyMonTietKhi` — `static ({TietKhi tiet, DateTime giao}) hienHanh(DateTime dt)`; `static DateTime gioGiao(TietKhi tiet, int nam)` (Lập xuân… Đại tuyết thuộc năm dương `nam`; Tiểu hàn/Đại hàn của mùa đông năm `nam` lấy qua `hienHanh`).
- Produces (thêm vào `CanChiService`): `static Tru truNam(DateTime dt, {required DateTime lapXuanCuaNam})`; `static Tru truThang(Tru truNam, TietKhi tiet)`.

- [ ] **Step 1: Viết test fail** — `test/kymon/kymon_tiet_khi_test.dart`:
```dart
test('hai mốc đã biết (sai số ≤ 2 phút): Tiểu Tuyết và Đông chí 2026', () {
  expect(KyMonTietKhi.hienHanh(DateTime(2026, 11, 26, 10)).tiet, TietKhi.tieuTuyet);
  expect(KyMonTietKhi.hienHanh(DateTime(2026, 11, 26, 10)).giao.difference(DateTime(2026, 11, 22, 14, 22, 41)).abs(),
      lessThan(const Duration(minutes: 2)));
  expect(KyMonTietKhi.hienHanh(DateTime(2026, 12, 25, 5)).tiet, TietKhi.dongChi);
  expect(KyMonTietKhi.hienHanh(DateTime(2026, 12, 25, 5)).giao.difference(DateTime(2026, 12, 22, 3, 49, 54)).abs(),
      lessThan(const Duration(minutes: 2)));
});
test('ranh giới: 1 phút trước/sau giờ giao tiết cho hai tiết khác nhau', () {
  final g = KyMonTietKhi.hienHanh(DateTime(2026, 11, 26)).giao;
  expect(KyMonTietKhi.hienHanh(g.subtract(const Duration(minutes: 1))).tiet, TietKhi.lapDong);
  expect(KyMonTietKhi.hienHanh(g.add(const Duration(minutes: 1))).tiet, TietKhi.tieuTuyet);
});
test('trụ tháng theo tiết (B1, B5 = Kỷ Hợi; B6 = Canh Tý)', () {
  expect(CanChiService.ten(CanChiService.truThang(CanChiService.tuSo60(42), TietKhi.tieuTuyet)), 'Kỷ Hợi');
  expect(CanChiService.ten(CanChiService.truThang(CanChiService.tuSo60(42), TietKhi.dongChi)), 'Canh Tý');
});
test('trụ năm theo Lập xuân: 25/12/2026 vẫn là Bính Ngọ', () {
  expect(CanChiService.ten(CanChiService.truNam(DateTime(2026, 12, 25), lapXuanCuaNam: KyMonTietKhi.gioGiao(TietKhi.lapXuan, 2026)))), 'Bính Ngọ');
});
```
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement**: `jd = ZonedTime(year:, month:, day:, hour:, minute:, second:, offsetMinutes: 420).toJulianTime().jdUT1`; `getPreviousSolarTerm(jd, options: CalendarOptions(utcOffsetMinutes: 420))` → `indexFromWinterSolstice` → `TietKhi.values[i]`; giờ giao = `ZonedTime.fromJulianTime(term.time, offsetMinutes: 420)` → `DateTime`. `getSpecificSolarTerm(nam, chiSo)` với `chiSo` tính từ Xuân phân: `chiSo = (tiet.index - 6 + 24) % 24` (Đông chí = 18; Tiểu hàn 19, Đại hàn 20, Lập xuân 21, Vũ thủy 22, Kinh trập 23 thuộc tháng 1–3 của năm dương `nam`).
Trụ tháng: chi tháng theo tiết — lấy `j` = `t.index` nếu lẻ, `t.index - 1` nếu chẵn (trung khí giữ tháng của tiết lẻ trước; `j = -1` coi là 23) → `chiThang = ((j + 1) % 24) ~/ 2` (Đại tuyết 23 → Tý 0, Tiểu hàn 1 → Sửu 1, Lập xuân 3 → Dần 2, …, Lập đông 21 → Hợi 11); can tháng theo can năm **theo tiết khí**: `(2 * canNam + 2 + (chiThang - 2) % 12) % 10`.
- [ ] **Step 4: Chạy** → PASS (lệch > 2 phút ở mốc nào → dừng, báo chủ nhân, không nới sai số). **Step 5: Commit** `feat(kymon): tiết khí + trụ năm/tháng theo tiết`

---

### Task 3: Bảng cục 24 tiết + định nguyên

**Files:**
- Create: `lib/kymon/logic/kymon_bang_cuc.dart`, `test/kymon/kymon_bang_cuc_test.dart`

**Interfaces:**
- Produces: `enum Nguyen { thuong, trung, ha }`; `abstract final class KyMonBangCuc` — `static const List<(int, int, int)> bang` (24 mục theo `TietKhi.index`, mỗi mục (thượng, trung, hạ)); `static bool amDan(TietKhi t)`; `static Nguyen nguyen(Tru truNgay)`; `static int cuc(TietKhi t, Nguyen n)`.

- [ ] **Step 1: Viết test fail**:
```dart
test('bảng cục 24 tiết khớp nguyên văn README arc119226/qimen_dunjia (đối chiếu 2026-12-05)', () {
  const kyVong = [[1,7,4],[2,8,5],[3,9,6],[8,5,2],[9,6,3],[1,7,4],[3,9,6],[4,1,7],[5,2,8],[4,1,7],[5,2,8],[6,3,9],
                  [9,3,6],[8,2,5],[7,1,4],[2,5,8],[1,4,7],[9,3,6],[7,1,4],[6,9,3],[5,8,2],[6,9,3],[5,8,2],[4,7,1]];
  expect(KyMonBangCuc.bang, kyVong);
  for (final t in TietKhi.values) { expect(KyMonBangCuc.amDan(t), t.index >= 12, reason: t.name); }
});
test('định nguyên theo phù đầu (6 bàn)', () {
  // B1/B2 05-12-2026 thượng; B3 11-12 hạ; B4 26-11 hạ; B5 23-11 trung; B6 25-12 trung
  expect(KyMonBangCuc.nguyen(CanChiService.truNgay(DateTime(2026, 12, 5))), Nguyen.thuong);
  expect(KyMonBangCuc.nguyen(CanChiService.truNgay(DateTime(2026, 12, 11))), Nguyen.ha);
  expect(KyMonBangCuc.nguyen(CanChiService.truNgay(DateTime(2026, 11, 26))), Nguyen.ha);
  expect(KyMonBangCuc.nguyen(CanChiService.truNgay(DateTime(2026, 11, 23))), Nguyen.trung);
  expect(KyMonBangCuc.nguyen(CanChiService.truNgay(DateTime(2026, 12, 25))), Nguyen.trung);
});
test('cục của 5 giá trị đã xác minh bằng vector', () {
  expect(KyMonBangCuc.cuc(TietKhi.tieuTuyet, Nguyen.thuong), 5);
  expect(KyMonBangCuc.cuc(TietKhi.tieuTuyet, Nguyen.trung), 8);
  expect(KyMonBangCuc.cuc(TietKhi.tieuTuyet, Nguyen.ha), 2);
  expect(KyMonBangCuc.cuc(TietKhi.daiTuyet, Nguyen.ha), 1);
  expect(KyMonBangCuc.cuc(TietKhi.dongChi, Nguyen.trung), 7);
});
```
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement**: phù đầu = ngày Giáp/Kỷ gần nhất không sau ngày sinh: `phu = so60 - so60 % 5`; chi `phu % 12` ∈ {0 Tý, 6 Ngọ, 3 Mão, 9 Dậu} → thượng; ∈ {2 Dần, 8 Thân, 5 Tỵ, 11 Hợi} → trung; còn lại → hạ. **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): bảng cục 24 tiết + định nguyên theo phù đầu`

---

### Task 4: Model + fixture 12 bàn

**Files:**
- Create: `lib/kymon/model/kymon_model.dart`, `lib/kymon/model/kymon_ten.dart`, `test/kymon/kymon_model_json_test.dart`, `test/fixtures/kymon/ban_trang_12.json`

**Interfaces:**
- Produces:
  - `enum BatThan { trucPhu, dangXa, thaiAm, lucHop, bachHo, huyenVu, cuuDia, cuuThien }`
  - `enum BatMon { huu, sinh, thuong, do, canh, tu, kinh, khai }`
  - `enum CuuTinh { thienBong, thienNham, thienXung, thienPhu, thienAnh, thienNhue, thienTru, thienTam, thienCam }`
  - `enum ThienCan { giap, at, binh, dinh, mau, ky, canh, tan, nham, quy }` (dùng chung `CanChiService.tenCan` để hiển thị)
  - `class KyMonInput { final DateTime thoiDiem; final String nhomViec; final String moTaViec; toJson(); fromJson(); }`
  - `class CungKyMon { final int soCung; final BatThan? than; final BatMon? monThienBan; final ThienCan? canThienBan; final CuuTinh? tinhThienBan; final bool coThienCam; final ThienCan? canDiaBan; final CuuTinh? tinhDiaBan; final BatMon? monDiaBan; }`
  - `class KyMonBan { final KyMonInput input; final Tru truNam, truThang, truNgay, truGio; final List<List<int>> khongVong; final TietKhi tiet; final DateTime gioGiaoTiet; final bool amDan; final Nguyen nguyen; final int cuc; final ThienCan truc; final int cungTrucPhu, cungGio, cungTrucSu; final CuuTinh trucPhuTinh; final BatMon trucSuMon; final bool trucSuGui; final ThienCan canGiua; final List<CungKyMon> cung; (9, index = soCung − 1) toJson(); fromJson(); }` — ngày âm KHÔNG nằm trong model; UI tính bằng `LunarService.toLunar(input.thoiDiem)` lúc hiển thị.
  - `kymon_ten.dart`: `String tenViet(BatThan)`, `tenViet(BatMon)` ('Hưu', 'Sinh', 'Thương', 'Đỗ', 'Cảnh', 'Tử', 'Kinh', 'Khai'), `tenViet(CuuTinh)`, `tenViet(TietKhi)` ('Đông Chí', 'Tiểu Hàn', …), `tenCung(int so)` ('Khảm','Khôn','Chấn','Tốn','(Trung cung)','Càn','Đoài','Cấn','Ly' theo số 1…9), `tenHuong(int so)` ('Bắc','Tây Nam','Đông','Đông Nam','—','Tây Bắc','Tây','Đông Bắc','Nam'), `const creditThuatToan = 'Thuật toán: tái tạo theo Chuyển Bàn – Sách Bổ, đối chiếu tuvivietnam.vn; bảng cục đối chiếu arc119226/qimen_dunjia (MIT).'`.

- [ ] **Step 1: Viết test fail** — `kymon_model_json_test.dart`: dựng `KyMonBan` tay từ B1 (dưới) → `KyMonBan.fromJson(b.toJson())` cho 9 cung, 4 trụ, nhãn.
- [ ] **Step 2: Gõ fixture** `test/fixtures/kymon/ban_trang_12.json` — chép **nguyên văn 6 bàn ở spec mục 8**, schema (một cung):
```json
{"_credit": "12 bàn do tuvivietnam.vn/kymon sinh (Chuyển Bàn, GMT+7), đọc từ ảnh 2026-12-05 — vector kiểm thử.",
 "bang": [{"id": "B1", "thoiDiem": "2026-12-05T18:18:09",
   "batTu": ["Bính Ngọ", "Kỷ Hợi", "Quý Sửu", "Tân Dậu"],
   "khongVong": [["Dần","Mão"], ["Thìn","Tỵ"], ["Dần","Mão"], ["Tý","Sửu"]],
   "tiet": "tieuTuyet", "nguyen": "thuong", "amDan": true, "cuc": 5, "canGiua": "mau",
   "cungTrucPhu": 9, "cungGio": 2, "cungTrucSu": 2, "trucSuMon": "canh", "trucPhuTinh": null,
   "cung": [
     {"soCung": 1, "than": "huyenVu", "monThienBan": "khai",  "canThienBan": "at",   "tinhThienBan": "thienTam",  "canDiaBan": "nham", "tinhDiaBan": "thienBong", "monDiaBan": "huu",   "canGiuaGui": null},
     {"soCung": 2, "than": "trucPhu", "monThienBan": "canh",  "canThienBan": "quy",  "tinhThienBan": "thienAnh",  "canDiaBan": "tan",  "tinhDiaBan": "thienNhue",  "monDiaBan": "tu",    "canGiuaGui": null},
     {"soCung": 4, "than": "thaiAm",  "monThienBan": "thuong","canThienBan": "canh", "tinhThienBan": "thienXung", "canDiaBan": "ky",   "tinhDiaBan": "thienPhu",   "monDiaBan": "do",    "canGiuaGui": null},
     {"soCung": 6, "than": "cuuDia",  "monThienBan": "kinh",  "canThienBan": "binh", "tinhThienBan": "thienTru",  "canDiaBan": "at",   "tinhDiaBan": "thienTam",  "monDiaBan": "khai",  "canGiuaGui": null}
   ]}]}
```
Cần đủ 8 cung/bàn (thêm 3, 7, 8, 9 cho B1). Tên trong spec viết tắt → mở rộng: Phụ→`thienPhu`, Anh→`thienAnh`, Nhue/Nhuế→`thienNhue`, Xung→`thienXung`, Nhậm→`thienNham`, Trụ→`thienTru`, Bồng→`thienBong`, Tâm→`thienTam`; `(+ Cầm X)` → `canGiuaGui`; `Kinhh` → `kinh`. Ngoại lệ ghi đúng: B1 `trucPhuTinh: null` (trang ghi "Thiên Ấn" — không so nhãn); B3 `batTu: [null, null, "Kỷ Mùi", "Ất Sửu"]`, `trucPhuTinh: null`; B4 cung 6 `canThienBan: null` (ảnh không in).
- [ ] **Step 3: Implement model + tên. Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): model KyMonBan + fixture 12 bàn lấy từ trang`

---

### Task 5: Engine Chuyển Bàn (trực phù, trực sử, thiên bàn)

**Files:**
- Create: `lib/kymon/logic/kymon_truc_su.dart`, `lib/kymon/logic/kymon_engine.dart`, `test/kymon/kymon_engine_test.dart`, `test/kymon/kymon_truc_su_test.dart`

**Interfaces:**
- Consumes: `CanChiService`, `KyMonTietKhi`, `KyMonBangCuc` (Task 1–3); model (Task 4).
- Produces:
  - `abstract final class KyMonTrucSu` — `static int cuCua(Tru truGio)` (0…5: Giáp Tý, Giáp Tuất, Giáp Thân, Giáp Ngọ, Giáp Thìn, Giáp Dần); `static ThienCan truc(Tru truGio)` (`[mau, ky, canh, tan, nham, quy][cu]`); `static int gioTrongCuc(Tru truGio)` (`so60 % 10`); `static int viTri({required int cungGoc, required int buoc, required bool amDan})` (đi `buoc` bước qua cung số 1→…→9→1, dương thuận/âm nghịch; kết quả 5 giữ nguyên 5); `static int gui(int cung)` (5 → 2, khác → giữ nguyên).
  - `abstract class CachLapBan { const CachLapBan(); KyMonBan lap(KyMonInput input, DuLieuCoDinh coDinh); }`
  - `class DuLieuCoDinh { final KyMonInput input; final Tru truNam, truThang, truNgay, truGio; final List<List<int>> khongVong; final TietKhi tiet; final DateTime gioGiaoTiet; final bool amDan; final Nguyen nguyen; final int cuc; }`
  - `class ChuyenBanSachBo extends CachLapBan`
  - `abstract final class KyMonEngine { static KyMonBan lap(KyMonInput input, {CachLapBan cach = const ChuyenBanSachBo()}); }` — ném `ArgumentError('Ngoài dải năm hỗ trợ 1900–2199')`.

- [ ] **Step 1: Viết test fail** — `test/kymon/kymon_truc_su_test.dart` (tên file theo spec §10): `KyMonTrucSu.viTri(cungGoc:, buoc:, amDan:)` khớp 6 điểm đọc từ trang — (9, 7, âm) → 2; (1, 8, âm) → 2; (1, 1, âm) → 9; (2, 5, âm) → 6; (6, 9, âm) → 6; (3, 1, dương) → 4; `KyMonTrucSu.truc` của giờ Tân Dậu = `ThienCan.quy`; `gioTrongCuc` của giờ Tân Dậu = 7; `viTri(9, 4, âm)` = 5 và `gui(5)` = 2.
- [ ] **Step 1b: Viết test fail** — `test/kymon/kymon_engine_test.dart`:
  - `KyMonEngine.lap khớp 12 bàn của trang ở 9 cung × 8 lớp + 2 nhãn` — với mỗi bàn fixture: 4 trụ (`batTu` khác null), `khongVong`, `amDan`, `nguyen`, `cuc`, `canGiua`, `cungTrucPhu`, `cungGio`, `cungTrucSu`, `trucSuMon`; mỗi cung: `than`, `monThienBan`, `canThienBan`, `tinhThienBan`, `canDiaBan`, `tinhDiaBan`, `monDiaBan`, `canGiuaGui` (bỏ qua trường `null` của fixture); `trucPhuTinh` chỉ so khi fixture khác null.
  - `bất biến: 8 thần ở 8 cung đôi một khác nhau, 8 cửa ở 8 cung đôi một khác nhau` — chạy trên 12 bàn + 200 thời điểm ngẫu nhiên cố định (mốc `DateTime(2026,1,1)` + i × 7 giờ).
  - `trực sử rơi cung 5 thì gửi cung 2` — bàn **V2 26/11/2026 12:00** (Z nguyên = 5, gửi = 2, **âm cục**).
    > **ĐÍNH CHÍNH 2026-12-06 (đã đọc ảnh thật + bản dự đoán):** bản plan cũ liệt kê thêm
    > "**V4 18/01/2027 02:00** (dương cục, Z nguyên = 5, gửi = 2)" — **SAI**.
    > V4 là bàn **dương cục 2** (Tiểu Hàn, Thượng nguyên), Z = **3** (không phải 5);
    > ảnh thật `web/kymon-trang-v4-2027-01-18-0200.png` ghi **"TRỰC SỬ: Trung Môn Lạc Cung 3"**,
    > và bản dự đoán in trước (21:04) cũng ghi "Trung Môn Lạc Cung 3" ⇒ V4 **KHÔNG** kiểm
    > chứng quy tắc "Z = 5 → gửi cung 2". Ca kiểm chứng hợp lệ cho quy tắc này ở **dương cục**
    > **CHƯA có** — cần lấy thêm vector (xem Task 6, phần "còn thiếu").
    > V5 (15/12/2026 21:00, âm cục 1) mới là ca có Z = 5 → gửi 2: ảnh thật ghi
    > "Trung Môn Lạc Cung 2" ✓ (xem `out/v5-2026-12-15-2100.png`).
  - `nhãn trực phù lấy cung NGUYÊN, nhãn trực sử lấy cung ĐÃ GỬI` — bàn V3 (F nguyên = 5, nhãn ghi 5) và
    bàn V2 (Z nguyên = 5, nhãn ghi 2). Đây là điểm dễ sai nhất — test riêng..
  - `ngoài dải 1900–2199` → `throwsA(isA<ArgumentError>())`.
  - `giờ ≥ 23:00 đổi trụ ngày sang hôm sau` — bàn **K1 05/12/2026 23:30** (→ ngày Giáp Dần, giờ Giáp Tý).
  - `ranh giới tiết cho hai cục khác nhau` — ngày 22/11/2026 (phù đầu Kỷ Hợi → trung nguyên): 1 phút trước giờ giao Tiểu Tuyết 2026 ra `(lapDong, trung)` cục 9 dương; 1 phút sau ra `(tieuTuyet, trung)` cục 8 âm.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement theo 9 bước** (hằng: vòng Lộ thư thuận `loThu = [1, 8, 3, 4, 9, 2, 7, 6]` (idx 0…7); bản vị tinh/cửa theo cung: 1 Bồng/Hưu, 8 Nhậm/Sinh, 3 Xung/Thương, 4 Phụ/Đỗ, 9 Anh/Cảnh, 2 Nhuế/Tử, 7 Trụ/Kinh, 6 Tâm/Khai; bát thần theo thứ tự Trực Phù, Đằng Xá, Thái Âm, Lục Hợp, Bạch Hổ, Huyền Vũ, Cửu Địa, Cửu Thiên):
  1. Bát tự + không vong (Task 1–2). **Giờ ≥ 23:00 → trụ NGÀY lấy của hôm sau**
     (đã kiểm ở bàn K1: 05/12/2026 23:30 → ngày Giáp Dần, giờ Giáp Tý).
  2. Tiết hiện hành, nguyên, cục; `amDan = KyMonBangCuc.amDan(tiet)`.
  3. Địa bàn can: Mậu ở cung = cục; chuỗi Mậu, Kỷ, Canh, Tân, Nhâm, Quý, Đinh, Bính, Ất đi qua CUNG SỐ 1→…→9→1 (dương thuận/âm nghịch); can rơi vào 5 = `canGiua`, gửi cung 2 (cả dương lẫn âm — khớp B6).
  4. Địa bàn sao + cửa = bản vị.
  5. `truc = KyMonTrucSu.truc(truGio)`; `cungTrucPhu` = cung có `truc` trên địa bàn; `trucPhuTinh` = sao bản vị cung đó; `trucSuMon` = cửa bản vị cung đó.
     **Nếu `cungTrucPhu == 5`**: thiên bàn tính như ký cung 2 (`cungTrucPhuKy = 2`); nhãn dùng tên
     "Thiên Cầm" / "Trung Môn" thay cho "Thiên <sao>" / "<cửa> Môn".
  6. `cungGio` = cung có CAN GIỜ trên địa bàn (can giờ Giáp → coi là `truc`). Thần Trực Phù ở
     `cungGio`, 7 thần kia đi vòng Lộ thư dương thuận/âm nghịch.
     **Nếu `cungGio == 5`**: thần Trực Phù đặt ở **cung 2** (`cungGioKy = 2`), nhưng **nhãn trực
     phù vẫn ghi cung NGUYÊN (5)** — đã kiểm ở bàn V3 (nhãn "Thiên Tâm Lạc Cung 5").
  7. `cungTrucSu = KyMonTrucSu.viTri(cungGoc: cungTrucPhu, buoc: gioTrongCuc(truGio), amDan: amDan)`;
     **nếu = 5 → `trucSuGui = true`, chuyển 2** (đã kiểm ở **V2 âm cục** 26/11/2026 12:00 và
     **V5 âm cục** 15/12/2026 21:00 — cả hai đều ghi "Trung Môn Lạc Cung 2").
     > **ĐÍNH CHÍNH 2026-12-06:** bản plan cũ ghi "đã kiểm ở V2 âm cục và **V4 dương cục**" —
     > V4 **KHÔNG** phải ca Z=5 (Z của V4 = 3) và V4 là dương cục 2, nhãn ghi "Lạc Cung 3".
     > ⇒ Quy tắc "Z = 5 → gửi 2" hiện **chỉ được chứng minh ở ÂM CỤC**; ở DƯƠNG CỤC chưa có
     > vector — xem Task 6 "còn thiếu".
     Gốc là **cung trục** (không phải số cục) — đó là quy tắc cổ "trực phù tùy thời can,
     trực sử tùy giờ giáp". `buoc` = vị trí giờ trong cú lục giáp của trụ giờ (Giáp X = 0 … 9).
  8. Thiên bàn can + sao (kể cả can giữa + Thiên Cầm gửi 2): dịch thuận vòng Lộ thư
     `(idx(cungGioKy) − idx(cungTrucPhuKy)) % 8` bước — dùng bản **đã gửi** (cung 5 → 2).
  9. Thiên bàn cửa: bản vị dịch thuận `(idx(cungTrucSuKy) − idx(cungTrucPhuKy)) % 8` bước — dùng
     bản **đã gửi** (cung 5 → 2).
  10. **Nhãn** (điểm dễ sai nhất — viết test riêng):
      - `"Trực phù: <trucPhuTinh> Lạc Cung <cungGio **NGUYÊN**>"` — dùng cung NGUYÊN, không dùng cung đã gửi.
      - `"Trực sử: <trucSuMon> Lạc Cung <cungTrucSu **ĐÃ GỬI**>"` — dùng cung ĐÃ GỬI (Z = 5 → ghi 2).
- [ ] **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): engine Chuyển Bàn – Sách Bổ khớp 12 bàn của trang`

---

### Task 6: Kiểm mô hình trên bàn mới (cổng) — **ĐÃ XONG 2026-12-05**

Trạng thái: **đã hoàn tất** — lấy **6 bàn mới** từ `https://tuvivietnam.vn/kymon/`
(V1 01/12/2026 12:00, V2 26/11/2026 12:00, V3 23/11/2026 06:00, K1 05/12/2026 23:30,
K3 15/01/2027 09:00, V5 15/12/2026 21:00), **DỰ ĐOÁN TRƯỚC** rồi mới đối chiếu.
Kết quả: mô hình khớp **12/12 bàn** ở 9 cung × 8 lớp + 2 nhãn.

Đã chốt được từ 6 bàn mới (ghi vào spec mục 7.2 bước 10–11 và mục 8):
- **Quy tắc cung 5**: P = 5 → ký cung 2; F = 5 → thần Trực Phù ở cung 2 (nhưng nhãn ghi
  cung NGUYÊN 5); Z = 5 → cửa trực sử gửi cung 2 (nhưng nhãn ghi cung ĐÃ GỬI 2).
- **Giờ ≥ 23:00** → đổi trụ ngày sang hôm sau.
- Can rơi cung 5 (can giữa) → gửi cung 2 Ở CẢ dương cục lẫn âm cục.

Còn thiếu (KHÔNG chặn, làm khi tiện): bảng "thập can khắc ứng" dưới ảnh; bàn giờ can
Giáp; bàn âm cục có can giờ rơi cung 5; bàn quanh ranh giới tiết khí.

> **BỔ SUNG 2026-12-06 (đã đọc lại ảnh thật + bản dự đoán):**
> - **V4 KHÔNG phải ca kiểm chứng "Z = 5 → gửi cung 2".** V4 (18/01/2027 02:00) là **dương cục 2**
>   (Tiểu Hàn, Thượng nguyên), **Z = 3**; ảnh thật ghi "TRỰC SỬ: Trung Môn Lạc Cung 3" và bản
>   dự đoán (21:04) cũng ghi cung 3 ⇒ V4 chỉ kiểm chứng quy tắc **P = 5 → ký cung 2** và
>   **F = 5 → nhãn ghi cung nguyên 5**, không kiểm chứng quy tắc gửi cung của trực sử.
>   (Bản plan/spec cũ ghi "đã kiểm ở V4 dương cục" — SAI, đã sửa.)
> - **Ca Z = 5 → gửi 2 đã kiểm chứng ở ÂM CỤC**: V2 (26/11/2026 12:00) và **V5**
>   (15/12/2026 21:00, ảnh `out/v5-2026-12-15-2100.png` ghi "Trung Môn Lạc Cung 2").
> - ⇒ **THÊM VÀO DANH SÁCH CÒN THIẾU: một bàn DƯƠNG CỤC có Z = 5** để chứng minh quy tắc
>   gửi cung 2 của trực sử ở dương cục. Cần xin chủ nhân cho phép truy cập trang khi lấy.
> - V4a (17/01/2027 06:00) là ca **dương cục có can giờ rơi cung 5** — đã có ảnh
>   `web/kymon-trang-v4a-2027-01-17-0600.png`.

- [x] **Step 1:** script mô hình ở `C:\tmp\ZCodeScratch\tinhque-spike-engine\scripts\kymon_mohinh2.py`
- [x] **Step 2:** được chủ nhân cho phép truy cập trang (đã chốt trong phiên 2026-12-05).
- [x] **Step 3:** lập 6 bàn, chụp, cắt + phóng to vùng bát tự và nhãn, đọc, ghi vector
  vào `C:\Users\Admin\Documents\ZCode\tinhque-khao-sat-tuvi-kymon\out\kymon-mo-hinh-trang.md`
  và spec mục 8.
- [x] **Step 4:** thêm 6 bàn vào fixture Task 4 (12 bàn) + test Task 5.

---

### Task 7: Diễn giải + repository

**Files:**
- Create: `assets/data/kymon/dien_giai.json`, `lib/kymon/data/kymon_dien_giai_repository.dart`, `test/kymon/kymon_dien_giai_data_test.dart`
- Modify: `pubspec.yaml` (assets `assets/data/kymon/`)

**Interfaces:**
- Produces: `class MucDienGiai { final String nguon; final String tomTat; final List<String> doan; }` (`nguon` = 'tu-viet')
- Produces: `class KyMonDienGiai` — `final Map<String, MucDienGiai> than, mon, tinh, can, thuatToan;` + `List<MucDienGiai> docCho(CungKyMon c)` (thần → cửa thiên bàn → tinh thiên bàn → can địa bàn). Thập can khắc ứng (bảng dưới ảnh của trang) **không làm** đợt này — spec §3.
- Produces: `final kyMonDienGiaiProvider = FutureProvider<KyMonDienGiai>((ref) => KyMonDienGiaiRepository.load());`
- Schema JSON: `{"_credit": "Tự viết (Tinh Quẻ) — tham khảo, chưa đối chiếu sách", "nhan": "tham khảo", "than": {"trucPhu": {"nguon": "tu-viet", "tomTat": "…", "doan": ["…"]}, …}, "mon": {…8 khóa…}, "tinh": {…9 khóa…}, "can": {…10 khóa…}, "thuatToan": {"trucPhu": {…}, "trucSu": {…}, "cuc": {…}, "nguyen": {…}, "khongVong": {…}}}`.

- [ ] **Step 1: Viết test fail** — đọc JSON qua `rootBundle.loadString` (`rootBundle.clear()` trong `setUp`): đủ 8 thần, 8 cửa, 9 tinh, 10 can, 5 thuật ngữ; mỗi mục có `nguon == 'tu-viet'`, `tomTat` và `doan` không rỗng; `nhan == 'tham khảo'`.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Viết JSON + repository + khai báo asset. Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): từ điển diễn giải thành phần (tự viết — tham khảo)`

---

### Task 8: Gợi ý hướng + khung giờ

**Files:**
- Create: `lib/kymon/logic/kymon_goi_y.dart`, `test/kymon/kymon_goi_y_test.dart`

**Interfaces:**
- Produces: `abstract final class KyMonGoiY` — `static String docNhanh(CungKyMon c, KyMonDienGiai dg)` (1–2 câu "đọc nhanh một cung": cửa thiên bàn tốt/xấu + thần + tinh + quan hệ can thiên bàn/địa bàn sinh hay khắc; ghép từ `tomTat` — spec §7.5); `static int diemCung(CungKyMon c)`; `static List<({int soCung, String huong, int diem, List<String> lyDo})> goiYPhuongHuong(KyMonBan ban)` (8 cung, sắp theo điểm giảm); `static List<({DateTime tu, DateTime den, int diem})> goiYKhungGio(KyMonInput input)` (12 khung giờ chi của ngày lập, sắp theo điểm giảm).

- [ ] **Step 1: Viết test fail**: `diemCung` ∈ [-5, 5] trên **12 bàn** fixture; `goiYPhuongHuong` trả đủ 8 cung, sắp giảm, `huong` đúng `tenHuong`; `goiYKhungGio` trả 12 khung nối nhau không giãn cách, tổng 24 giờ; `docNhanh` của 8 cung B1 không rỗng, chứa tên cửa thiên bàn và tên thần (cung 2: 'Cảnh' và 'Trực Phù'), dài ≤ 320 ký tự.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement** thang điểm (ghi ở đầu file: "thang điểm tự đề xuất, không phải phép cổ truyền"): cửa Hưu/Sinh/Khai +2, Cảnh +1, Đỗ 0, Thương/Kinh/Tử −2; thần Trực Phù/Thái Âm/Lục Hợp/Cửu Thiên +2, Đằng Xá/Cửu Địa 0, Bạch Hổ/Huyền Vũ −2; tinh Thiên Tâm/Thiên Nhậm/Thiên Phụ/Thiên Bồng +1, Thiên Nhuế/Thiên Trụ −1, còn lại 0; can thiên bàn sinh can địa bàn +1, khắc −1 (ngũ hành của can). **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): gợi ý phương hướng + khung giờ (thang điểm tự đề xuất)`

---

### Task 9: Controller + lưu lịch sử

**Files:**
- Create: `lib/kymon/logic/kymon_controller.dart`, `test/kymon/kymon_controller_test.dart`

**Interfaces:**
- Produces: `class KyMonController extends AsyncNotifier<KyMonBan?>` — `Future<KyMonBan> lapBan(KyMonInput input)`; `void xemLai(KyMonBan ban, {int? historyId})`; `Future<void> ghiLuanGiaiAI(String noiDung, String cauHoi)`; `void don()`; `int? get lastHistoryId`; `final kyMonControllerProvider = AsyncNotifierProvider<KyMonController, KyMonBan?>(KyMonController.new);`

- [ ] **Step 1: Viết test fail** (DB in-memory): `lapBan` → state có bàn, DB có 1 bản ghi `phanLoai == 'kymon'`, `inputJson['nhomViec']`, `ketQuaJson['cuc'] == 5` (B1); `xemLai` → state + `lastHistoryId == 7`; `ghiLuanGiaiAI` → `luanGiaiAI`, `cauHoi`; `don()` → null.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement** (như `TuViController` Task 8 plan Tử Vi: lỗi DB không chặn, `ref.invalidate(historyListProvider)`). **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): controller + tự lưu lịch sử`

---

### Task 10: Form nhập

**Files:**
- Create: `lib/kymon/pages/kymon_home_page.dart`, `test/kymon/kymon_home_page_test.dart`

**Interfaces:**
- Consumes: `kyMonControllerProvider`. Produces: `class KyMonHomePage extends ConsumerStatefulWidget` (route `/kymon`).
- Key: `kymon-ngay`, `kymon-thang`, `kymon-nam`, `kymon-gio`, `kymon-phut` (TextField số), `kymon-nhom-viec` (DropdownButtonFormField: 'Công việc', 'Tình cảm', 'Tài chính', 'Đi lại', 'Sức khỏe', 'Khác'), `kymon-mo-ta` (TextField nhiều dòng, `maxLength: 500`), `kymon-ngay-bay-gio`, `kymon-lap`, `kymon-loi`. Mặc định: thời điểm = ngay bây giờ.

- [ ] **Step 1: Viết test fail** (360×800 dp): `mặc định đã điền sẵn thời điểm hiện tại` (5 ô khác rỗng); `việc cần hỏi để trống vẫn lập được` (controller giả nhận `moTaViec == ''`); `mô tả giới hạn 500 ký tự` (`maxLength == 500`); `giờ 25 → hiện 'Giờ không hợp lệ'` (text `kymon-loi`).
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement**: sau `lapBan` → `context.push('/kymon/ban')`. **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): form nhập thời điểm + việc cần hỏi`

---

### Task 11: Bàn 3×3 + chi tiết cung

**Files:**
- Create: `lib/kymon/pages/ban_page.dart`, `lib/kymon/pages/cung_chi_tiet_page.dart`, `lib/kymon/pages/widgets/o_cung_kymon.dart`, `test/kymon/ban_page_test.dart`, `test/kymon/cung_chi_tiet_page_test.dart`

**Interfaces:**
- Produces: `class BanPage extends ConsumerWidget` — `const BanPage({super.key, this.ban})`: có `ban` thì dùng nó, không thì đọc `kyMonControllerProvider` (route `/kymon/ban`); `class CungChiTietPage extends StatelessWidget { const CungChiTietPage({super.key, required this.ban, required this.soCung}); static Route<void> route(KyMonBan ban, int soCung); }`
- Bố cục 3×3 (hàng 1 → 3): `[4, 9, 2]` (Tốn Ly Khôn) / `[3, 5, 7]` (Chấn, giữa, Đoài) / `[8, 1, 6]` (Cấn Khảm Càn). Key: `kymon-ban`, `kymon-cung-1` … `kymon-cung-9`, `kymon-goi-y`, `kymon-phieu-dau`. Bọc `InteractiveViewer`.

- [ ] **Step 1: Viết test fail** — `ban_page_test.dart` (ban = `KyMonEngine.lap(B1)`): đủ 9 key `kymon-cung-*`; `kymon-phieu-dau` chứa 'Bính Ngọ', 'Quý Sửu', 'Tân Dậu', 'Tiểu Tuyết', 'Âm 5'… (ghi đúng chuỗi app in: 'Âm độn 5 cục', 'Trực phù: Thiên Anh Lạc Cung 2', 'Trực sử: Cảnh Môn Lạc Cung 2'); `kymon-cung-2` chứa 'Trực Phù', 'Cảnh', 'Quý', 'Thiên Anh', 'Tân', 'Thiên Nhuế', 'Tử'; `kymon-cung-7` chứa 'Cầm Mậu'; bấm `kymon-cung-2` → trang chi tiết có 'Cảnh' và 'Trực Phù'. `cung_chi_tiet_page_test.dart`: mỗi lớp có 1 mục nghĩa + nhãn nguồn 'Tự viết — tham khảo'.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement**: ô cung in: thần (đậm); cửa thiên bàn + can thiên bàn; tinh thiên bàn + can địa bàn; sao địa bàn; dòng cuối "cung + số + cửa địa bàn"; dòng "Cầm <can>" nếu nhận gửi. Phần đầu: thời điểm (dương + âm qua `LunarService.toLunar`), bát tự, không vong, tiết + giờ giao, nguyên, cục, trực phù, trực sử. Dưới bàn: `kymon-goi-y` (3 hướng + 3 khung giờ, kèm câu "Gợi ý theo thang điểm tự đề xuất — chỉ mang tính tham khảo.") và nút "Luận giải sâu (cần key)" (Task 12). **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): bàn 9 cung + chi tiết cung + gợi ý`

---

### Task 12: AI luận giải

**Files:**
- Create: `lib/kymon/logic/kymon_prompts.dart`, `test/kymon/kymon_prompts_test.dart`
- Modify: `lib/kymon/pages/ban_page.dart`

**Interfaces:**
- Consumes: `AiService`, `LuanGiaiJson` (`lib/core/ai/luan_giai_json.dart` — plan Tử Vi Task 11).
- Produces: `abstract final class KyMonPrompts { static const String system; static List<Map<String, String>> messages(KyMonBan ban, String viecCanHoi); }` — user content = JSON rút gọn (thời điểm, bát tự, tiết/nguyên/cục, trực phù + cung, trực sử + cung, 9 cung × {thần, cửa, can thiên, tinh thiên, can địa, tinh địa, cửa địa}, 3 gợi ý hướng) + việc cần hỏi; output schema `{"tongQuan", "cauHoi", "loiKhuyen"}`.

- [ ] **Step 1: Viết test fail** — `messages` có 2 phần; `system` chứa 'JSON', 'không bịa'; user chứa 'Trực Phù', tên nhóm việc, mô tả; không chứa tên enum pinyin (`'trucPhu'`, `'thienAnh'`).
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement** + nút/ô câu hỏi trong `BanPage` (luồng như plan Tử Vi Task 11: `!settings.hasApiKey` → dialog 'Chưa cấu hình AI'; parse bằng `LuanGiaiJson.tryParse`; `controller.ghiLuanGiaiAI`; có `luanGiaiAI` sẵn thì hiện ngay). **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): AI luận giải theo việc cần hỏi`

---

### Task 13: Route, tab, lịch sử, credits

**Files:**
- Modify: `lib/app.dart`, `lib/core/history/history_page.dart`, `lib/core/data_credits/data_credits_page.dart`
- Create: `lib/kymon/pages/widgets/ky_mon_history_card.dart`
- Test: `test/widget_test.dart`, `test/core/history_page_test.dart`, `test/core/data_credits_test.dart`

- [ ] **Step 1: Viết test fail**: `widget_test.dart` — bấm tab 'Kỳ Môn' → `find.byKey(const Key('kymon-lap'))`; `history_page_test.dart` — `HistoryPage.boLoc` có mục 'Kỳ Môn'; bản ghi `phanLoai: 'kymon'` (JSON = `KyMonEngine.lap(B1).toJson()`) hiện 'Bàn Kỳ Môn' và 'Âm độn 5 cục', bấm → `BanPage`; `data_credits_test.dart` — 'ĐÚNG 10 mục', `credit.length == 10`, mục `ten` chứa 'Kỳ Môn' có `license` chứa 'Tự viết'.
- [ ] **Step 2: Chạy** → FAIL. **Step 3: Implement**: `app.dart` — branch Kỳ Môn: `GoRoute(path: '/kymon', builder: KyMonHomePage, routes: [GoRoute(path: 'ban', builder: BanPage)])`; `HistoryPage.boLoc` thêm `(loai: 'kymon', nhan: 'Kỳ Môn')`; `entry.phanLoai == 'kymon'` → `KyMonHistoryCard` (tiêu đề 'Bàn Kỳ Môn — <nhóm việc>', dòng phụ 'dd/mm/yyyy hh:mm • <tiết> • <Âm/Dương> độn <n> cục'); `DataCreditsPage.credits` thêm `('Kỳ Môn Độn Giáp — thuật toán Chuyển Bàn – Sách Bổ', 'Tự viết; đối chiếu bảng cục với arc119226/qimen_dunjia (MIT)', 'Lập bàn Kỳ Môn thời gia; đối chiếu 12 bàn lấy từ tuvivietnam.vn.', 'https://github.com/arc119226/qimen_dunjia')`. **Step 4: Chạy** → PASS. **Step 5: Commit** `feat(kymon): tab Kỳ Môn, route, lịch sử, credits`

---

### Task 14: Kiểm cuối

- [ ] `flutter analyze` → 0 issue. `flutter test` → tất cả pass (ghi số test mới).
- [ ] Đo trên emulator (360dp): bàn 9 cung đọc được, cuộn/thu phóng 2 ngón, xoay ngang; chụp 2 ảnh lưu `C:\tmp\ZCodeScratch\tinhque-kymon\`.
- [ ] Báo chủ nhân: các điểm "chưa kiểm với trang" còn lại (nếu Task 6 bị bỏ), danh sách text tự viết cần duyệt gom.
