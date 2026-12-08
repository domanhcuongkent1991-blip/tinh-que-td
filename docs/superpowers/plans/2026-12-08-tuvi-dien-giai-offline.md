# PLAN — Mục 2: Diễn giải offline đợt 1 (module Tử Vi)

> Nguồn: spec `docs/superpowers/specs/2026-12-05-tuvi-design.md` §7.5;
> handoff `C:\tmp\upstreamScratch\handoff-tuvi-2026-12-08\handoff-v2.md`;
> dữ liệu đã kiểm định: `G:\_KIEMDINH\2026-12-08\ziwei-knowledge\` (CC BY-NC
> 4.0, phương án A — NC làm nền, credits đã có trong DataCreditsPage).

## Thiết kế tổng thể

- **Nền dữ liệu**: dataset ziwei-knowledge (jsonl ×9, đã !VERIFIED).
  Đợt 1 chỉ nhúng phần **tiếng Việt hiện đại** (`texts[].text_vi`,
  kind=interpretation); KHÔNG nhúng cổ tịch Hán (`classical`) — giữ asset nhỏ,
  phát hành sau nếu cần.
- **Bảng dùng**: `star.jsonl` (nghĩa nền từng sao), `major-star-in-palace.jsonl`
  (2016 dòng: sao×chi, kèm độ sáng), `minor-star-in-palace.jsonl` (sao phụ×chi),
  `four-transformations.jsonl` (nghĩa tứ hóa L/Q/K/Kỵ). `passages`, `pattern`,
  `rules` — bỏ qua đợt 1.
- **Key tra cứu**: `star|branch` (key bảng chữ dataset, ví dụ
  `zi-wei|ty`); build script tự map branch→chi index. Text brightness chỉ
  tham khảo — độ sáng hiển thị vẫn lấy từ engine app (nguồn chân lý duy nhất).
- **Asset sinh ra**: `assets/data/tuvi/dien_giai.json` (ước 1.5–2.5MB) —
  NHÚNG vào git (dữ liệu NC làm nền đã được chủ nhân duyệt; repo private).
- **Loader**: `lib/tuvi/data/tuvi_dien_giai_loader.dart` — rootBundle → map
  unit theo key; expose `noiDungSao(sao, chi, doSong, hoa)` ghép:
  nghĩa nền + nghĩa tại cung + ghi chú tứ hóa nếu có.
- **UI**: bottom sheet chi tiết cung (`_hienChiTietCung` — la_so_page.dart):
  mỗi sao thành `ExpansionTile` — tiêu đề giữ nguyên như ListTile hiện tại,
  mở ra hiện nghĩa (Loader). Sao không có dữ liệu → hiện "Chưa có diễn giải
  cho sao này (đợt 1)."
- **Credits**: mục `nhatnguyet/ziwei-knowledge (Hugging Face)` đã có sẵn trong
  DataCreditsPage — không sửa thêm.

## Tasks (mỗi task: test trước → code → kiểm)

### Task 1 — Build script `tools/build_tuvi_dien_giai.py`
- TDD: pytest-style test thuần python `tools/test_build_tuvi_dien_giai.py`
  (chạy `python -I tools/test_build_tuvi_dien_giai.py`):
  - sinh được JSON từ fixture 2 dòng giả lập (không đọc dataset thật trong test);
  - key đúng format `star|branch`; branch Hán/Anglais → chi index đúng;
  - chỉ giữ text_vi kind=interpretation; merge major+minor+star+4-transformation
    theo 4 nhóm key `m:/n:/s:/t:`.
- Code: đọc 4 jsonl từ `G:\_KIEMDINH\2026-12-08\ziwei-knowledge` (tham số
  `--src`, mặc định đúng vùng KIEMDINH; đích ghi qua gate `_khoa_dich`-style
  như build_kinh_dich_data.py). In tổng kích thước + số unit.
- Chạy thật → kiểm `assets/data/tuvi/dien_giai.json` < 3MB, spot-check 3 sao
  (Tử Vi tại Tý; Lộc Tồn; Thiên Đồng Hóa Lộc).
- Checkpoint: `git add assets/data/tuvi/dien_giai.json tools/build_tuvi_dien_giai.py`
  + commit.

### Task 2 — Loader + test
- Test `test/tuvi/tuvi_dien_giai_loader_test.dart`: load asset thật (pubspec
  đã khai `assets/data/`? kiểm — thêm dòng nếu chưa); assert Tử Vi tại Tý có
  text chứa "đế vương" (hoặc chuỗi ghim từ spot-check Task 1); key lạ → null.
- Code `lib/tuvi/data/tuvi_dien_giai_loader.dart` (FutureProvider
  `dienGiaiProvider` — theo kiểu Riverpod 3 Notifier/FutureProvider, không
  StateProvider legacy).
- Checkpoint: `flutter test test/tuvi/` pass.

### Task 3 — UI bottom sheet + test
- Test `test/tuvi/la_so_dien_giai_test.dart`: mở LaSoPage → tap cung →
  ExpansionTile tên sao → text nghĩa hiện.
- Code: sửa `_hienChiTietCung` (la_so_page.dart) — ListTile → ExpansionTile,
  subtitle giữ độ sáng/tứ hóa, children = text nghĩa từ loader.
- Checkpoint: full `flutter test` + `flutter analyze` sạch.

### Task 4 — Commit + đóng phiên
- Commit từng checkpoint (mở nhánh? không — master như thường lệ).
- Cập nhật README (mục Tử Vi: "diễn giải offline đợt 1"), handoff-v3, memory.

## Rủi ro / ghi chú
- Asset 2.5MB nhúng git — repo private, đã duyệt; nếu phình hơn 3MB thì chỉ
  nhúng major + minor (bỏ star nền, fallback null).
- `branch` trong dataset là Hán tự hoặc mã Latin? (build script phải kiểm
  thực tế: peek dòng cho thấy `branch_vi: "Tý"`; key gốc `branch=zi` — dùng
  `unit_id` hoặc `lookup_keys` để parse mã Latin ổn định hơn cột riêng).
- Đừng dùng StateProvider (Riverpod 3 legacy) — dùng FutureProvider.
- Text dataset có thể lẫn ký tự Hán trong text_vi — giữ nguyên (đúng gốc).
