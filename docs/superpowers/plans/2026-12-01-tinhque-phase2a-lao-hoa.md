# Tinh Quẻ — Phase 2A (Lời hào 386 dòng) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**v1 — 2026-12-01.** Plan đầu tiên của Phase 2. Chỉ phủ **1 phần**: lời hào
Kinh Dịch (386 dòng). Tarot và Tử Vi là 2 plan RIÊNG (3 hệ thống độc lập,
mỗi hệ thống có bộ dữ liệu + UI + license riêng).

**Goal:** Màn chi tiết quẻ hiện được **lời hào tiếng Việt** cho cả 384 hào
chính + 2 dụng hào Càn/Khôn — dịch từ **Hán văn CC0**, không dùng Baynes.

**Architecture:** Script Python đọc `data_sources/opencosmos_zhouyi/NN.md`
(CC0, đã seal) → trích mục `## 爻辭` → ghép với bản dịch VI (file translation
tracked trong git) → ghi vào `hao[]` của `assets/data/kinh_dich/que_64_vi.json`.
Bản dịch VI nằm ở `translations/hao_386_vi.json` (tracked — bản dịch của chính
chủ nhân, không phải bản quyền ngoài).

**Tech Stack:** Python 3.12 (chỉ đọc file cục bộ, KHÔNG network) + Dart/Flutter
(hiện có). Không thêm package mới.

**Spec:** `D:\app-tinh-que\docs\superpowers\specs\2026-11-29-app-tinh-que-design.md`
(mục 9 nguồn dữ liệu, mục 7.12 khối text VI, mục 11 visual) — plan này thực thi
phần "phase 2 đủ 384 hào + 2 dụng hào" của mục 7.12.

## Global Constraints

- **Nguồn duy nhất cho lời hào: Hán văn CC0** (`opencosmos-ai/iching`,
  `data_sources/opencosmos_zhouyi/NN.md`). **KHÔNG dùng** `wilhelm_lines`
  (Baynes 1950 còn bản quyền) cho phần commit vào git — xem "Quy trình pháp lý" ở
  Task 1. Baynes chỉ dùng làm **đối chiếu nghĩa** khi dịch (đọc tại máy, không
  commit, không ghi vào file tracked).
- Ngôn ngữ UI: **tiếng Việt duy nhất**. Ngôn ngữ dịch: tiếng Việt có thuật ngữ
  Hán (quân tử, đại nhân, v.v.) khi cần.
- **Cấu trúc `Hao`**: `n` 1..6 = hào chính (bottom→top). Dụng hào Càn = `n=7`,
  dụng hào Khôn = `n=8` (đã ghi chú sẵn trong `lib/kinhdich/model/que.dart:7`).
- Mỗi lời hào giữ **1–2 câu**, không dài dòng; phải có nghĩa cụ thể, không
  chung chung ("có lẽ", "may mắn" là mệt).
- Palette/UI: theo spec mục 11 — màu chỉ qua `Theme.of(context)`, cấm hardcode
  hex trong widget. Touch ≥ 44px.
- Test mới **phải** gọi `moLichSuInMemory()` (đã `rootBundle.clear()`) nếu pump
  `App` — bẫy test-isolation đã ghi ở `app-tinh-que-rootbundle-test-isolation`.
- Mỗi task kết thúc bằng `git commit` cục bộ (không push).
- Repo **chưa có remote**. Không tạo remote, không push.
- **File tracked mới phải SẠCH pháp lý**: `translations/hao_386_vi.json` +
  `translations/hao_dich_xu_dien.md` được commit; **KHÔNG** ghi bản tiếng Anh
  Baynes hay text tinix vào chúng. `translations/dich_xu_dien.md` và
  `assets/data/kinh_dich/que_64_vi.json` đã .gitignore — không sửa chúng để
  commit (nếu cần ghi nhật ký hào thì dùng file MỚI `hao_dich_xu_dien.md`).

## Review Focus

Các lỗi có xác suất cao nhất mà test chưa ghim — mỗi dòng gắn với task sở hữu:

1. **Sai thứ tự hào**: `n=1` phải là hào DƯỚI cùng (bottom→top), khớp với
   `binary` (cột `hao` nhatnguyet là bottom→top). Lệch 1 hào = đọc sai nghĩa
   toàn bộ quẻ. → Task 2.
2. **Dụng hào Càn/Khôn gắn nhầm quẻ**: 用九 thuộc quẻ 1 (Càn), 用六 thuộc quẻ 2
   (Khôn). Gắn sai = hiển thị "hào 7" của quẻ khác. → Task 2.
3. **Bỏ sót hào**: 63 quẻ × 6 hào + 2 dụng = 386. Thiếu 1 hào = quẻ đó hiển thị
   thiếu dòng mà không báo lỗi. → Task 2 (đếm đúng 386).
4. **Dịch sai nghĩa hào** (đặc biệt hào âm vs dương, và hào động): đây là lỗi
   ngữ nghĩa không tự động bắt được — cần **duyệt gom của chủ nhân** theo
   checklist (mục 7.12). → Task 4 (bước duyệt).
5. **Trích nhầm `## 彖傳`/`## 大象傳` thay vì `## 爻辭`**: các mục khác cũng có
   câu tiếng Hán → dịch ra sai nghĩa, không ai phát hiện được bằng test. →
   Task 1 (script phải trích ĐÚNG mục `## 爻辭`).

---

### Task 1: Script trích lời hào Hán văn CC0 → file trung gian

**Files:**
- Create: `tools/build_hao_data.py`
- Create (chạy, không commit): `data_sources/hao_386_han.csv` — output trung gian, nằm trong `data_sources/` (đã .gitignore)

**Interfaces:**
- Consumes: `data_sources/opencosmos_zhouyi/01.md` .. `64.md` (CC0, đã seal tại `G:\_KIEMDINH\2026-11-29\tinhque-data\opencosmos-zhouyi`).
- Produces: file CSV trung gian, cột `kingWen,line_no,label_han,text_han` — `line_no` là 1..6 cho hào chính, `7` = 用九 (chỉ quẻ 1), `8` = 用六 (chỉ quẻ 2).

- [ ] **Step 1: Viết script `tools/build_hao_data.py`** — chỉ đọc file cục bộ, KHÔNG network, KHÔNG dùng `open` kiểu cho phép chạy code lạ (dùng `io.open` với `encoding='utf-8'`). Logic:
  - Với mỗi file `NN.md` (NN = 01..64): `kingWen = int(NN)`.
  - Trích mục `## 爻辭` bằng regex `^## 爻辭\s*$` tới mục `## ` kế tiếp. **KHÔNG** lấy `## 彖傳`, `## 大象傳`, `## 小象傳`, `## 文言傳`.
  - Trong mục đó, giữ dòng bắt đầu bằng một trong: `初九|九二|九三|九四|九五|上九|初六|六二|六三|六四|六五|上六|用九|用六` theo sau là `：`.
  - `label_han` = phần trước `：` (ví dụ `初九`), `text_han` = phần sau `：` (bỏ khoảng trắng thừa, giữ nguyên dấu câu Hán).
  - Gán `line_no`: `初X` → 1, `X二` → 2, `X三` → 3, `X四` → 4, `X五` → 5, `上X` → 6, `用九` → 7, `用六` → 8.
  - Ghi CSV ra `data_sources/hao_386_han.csv` với header `kingWen,line_no,label_han,text_han`.

- [ ] **Step 2: Chạy + tự kiểm bằng script** — Run: `python -I tools/build_hao_data.py`
  Expected in ra dòng tổng kết:
  ```
  OK: 386 dong (384 hao chinh + 2 dung hao Can/Khon)
  ```
  Script phải **tự assert** và fail (non-zero exit) nếu:
  - tổng số dòng ≠ 386;
  - có quẻ nào (khác 1 và 2) không đủ 6 hào;
  - quẻ 1 không có `line_no=7` hoặc quẻ 2 không có `line_no=8`;
  - quẻ nào ngoài 1 và 2 có `line_no` 7 hoặc 8.

- [ ] **Step 3: Kiểm chứng bằng lệnh độc lập** — Run:
  ```
  python -I -c "import csv,io;rows=list(csv.DictReader(io.open('data_sources/hao_386_han.csv',encoding='utf-8')));print(len(rows));print(rows[0]);print(rows[-1])"
  ```
  Expected: `386`, và dòng đầu là quẻ 1 hào 1 (`初九`), dòng cuối là quẻ 64 hào 6.

- [ ] **Step 4: Commit** — `chore(kd): script trich 386 lời hào từ Hán văn CC0` (chỉ commit `tools/build_hao_data.py`; file CSV trong `data_sources/` đã .gitignore).

### Task 2: Bản dịch VI 386 lời hào (dịch tay, có duyệt gom)

**Files:**
- Create: `translations/hao_386_vi.json` — **TRACKED trong git** (bản dịch của chính chủ nhân, không phải bản quyền ngoài)
- Create: `translations/hao_dich_xu_dien.md` — nhật ký nguồn từng đợt dịch, **TRACKED**. (KHÔNG dùng `translations/dich_xu_dien.md` — file đó đã .gitignore từ 2026-12-01 vì chứa trích nguyên văn Baynes EN.)

**Interfaces:**
- Consumes: `data_sources/hao_386_han.csv` (Task 1) — nền dịch là **Hán văn CC0**. Dùng `data_sources/iching_wilhelm_translation.js` (`wilhelm_lines[...].text`) CHỈ LÀM ĐỐI CHIẾU NGHĨA khi dịch (đọc tại máy; **KHÔNG** ghi bản EN vào file tracked).
- Produces: `translations/hao_386_vi.json` — JSON object, key = `"<kingWen>-<line_no>"` (ví dụ `"1-1"`, `"1-7"`, `"2-8"`), value = object `{"text": "<lời hào tiếng Việt>"}`. **ĐÚNG 386 key**, mỗi value có `text` không rỗng.

- [ ] **Step 1: Tạo khung file dịch** — Run:
  ```
  python -I -c "import csv,io,json;rows=list(csv.DictReader(io.open('data_sources/hao_386_han.csv',encoding='utf-8')));json.dump({'_comment':'Ban dich VI cua chu nhan — nguon: Han van CC0 opencosmos','_source':'opencosmos-ai/iching (CC0)','_format':'key = <kingWen>-<line_no> (7=dung hao Can, 8=dung hao Khon)','_text':'%s'},{r['kingWen']+'-'+r['line_no']:{'text':''} for r in rows},io.open('translations/hao_386_vi.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)"
  ```
  Expected: file JSON có 389 key (386 + `_comment` + `_source` + `_format` + `_text` — thực tế 386 key dữ liệu + 4 key metadata).

- [ ] **Step 2: Dịch 386 dòng, chia 4 đợt × ~96-97 dòng** (mỗi đợt 1 lượt ghi):
  - Đợt 1: quẻ 1–16, Đợt 2: 17–32, Đợt 3: 33–48, Đợt 4: 49–64 (kèm 2 dụng hào).
  - Với mỗi dòng: dịch `text_han` sang tiếng Việt, **giữ thuật ngữ chuẩn** (quân tử, đại nhân, đạo, đức, tài, địa vị…), **giữ câu ngắn gọn** (1–2 câu), **không** thêm lời khuyên tâm linh không có trong Hán văn.
  - Ghi vào `translations/hao_386_vi.json` (`text` của key tương ứng).
  - Sau mỗi đợt: chạy bước Step 3 để bắt lỗi ngay.

- [ ] **Step 3: Tự kiểm sau mỗi đợt** — Run:
  ```
  python -I -c "import json,io,csv;d=json.load(io.open('translations/hao_386_vi.json',encoding='utf-8'));rows=list(csv.DictReader(io.open('data_sources/hao_386_han.csv',encoding='utf-8')));ks=[r['kingWen']+'-'+r['line_no'] for r in rows];print('keys thieu:',[k for k in ks if not d.get(k,{}).get('text','').strip()]);print('thua:',[k for k in d if k not in ks and not k.startswith('_')])"
  ```
  Expected: `keys thieu: []` và `thua: []` khi xong đợt cuối.

- [ ] **Step 4: Ghi nhật ký nguồn** — Tạo `translations/hao_dich_xu_dien.md`: nguồn Hán văn CC0 (`data_sources/opencosmos_zhouyi/NN.md`, mục `## 爻辭`), cách đánh số `line_no` (7 = 用九 Càn, 8 = 用六 Khôn), bảng 4 đợt dịch, và ghi rõ **Baynes chỉ dùng để đối chiếu nghĩa, không sao chép vào file tracked**.

- [ ] **Step 5: Trình chủ nhân duyệt gom theo checklist (spec mục 7.12)** — Trình **TỪNG ĐỢT** kèm: số entry đã dịch / nguồn mỗi entry / điểm cần mắt chủ nhân nhất (hào động, hào âm dương dễ nhầm, hào có nghĩa kép). Chủ nhân phê duyệt → mới sang đợt kế.

- [ ] **Step 6: Commit** — `feat(kd): dịch tiếng Việt 386 lời hào (4 đợt)` — kèm `translations/hao_386_vi.json` + `translations/hao_dich_xu_dien.md`.

### Task 3: Ghép `hao[]` vào asset + loader đọc được

**Files:**
- Modify: `tools/build_kinh_dich_data.py` — ghép `hao[]` từ `translations/hao_386_vi.json` (overlay, giống cách overlay `giaiThuong`)
- Modify: `assets/data/kinh_dich/que_64_vi.json` — **KHÔNG commit** (đã .gitignore từ 2026-12-01)
- Test: `test/kinhdich/que_data_hao_test.dart`

**Interfaces:**
- Consumes: `translations/hao_386_vi.json` (Task 2), `data_sources/hao_386_han.csv` (Task 1, để script kiểm tra đủ 386).
- Produces: `assets/data/kinh_dich/que_64_vi.json` với mỗi entry có `hao: [{n: 1..6, text: "..."}, ..., {n: 7|8, text: "..."}]` — **quẻ 1 có 7 hào (thêm n=7), quẻ 2 có 7 hào (thêm n=8), 62 quẻ còn lại có 6 hào**.

- [ ] **Step 1: Write failing test** — `test/kinhdich/que_data_hao_test.dart`:
  - Load `QueDataLoader.loadAll()`.
  - Assert: tổng số hào trên 64 quẻ = **386**.
  - Assert: mỗi quẻ khác 1 và 2 có đúng 6 hào, `n` = 1..6 tăng dần.
  - Assert: quẻ 1 có 7 hào với `n` = 1..7; quẻ 2 có 7 hào với `n` = 1..6 **và 8** (dụng hào Khôn là `n=8`, không phải 7).
  - Assert: mọi `text` không rỗng.
  - Assert: **thứ tự hào khớp `binary`** — hào `n` là hào thứ `n` từ dưới lên: với `binary` lưu bottom→top, hào `n` dương ⟺ `binary[n-1] == '1'`. (Kiểm tra bằng cách dựng lại binary từ 6 hào đầu của mỗi quẻ và so với `q.binary`.)
  - Assert: `q.hao` không rỗng cho **TẤT CẢ** 64 quẻ (thay thế assert `hao rỗng (phase 1)` đang có ở `que_data_test.dart:47` — sửa file đó, đừng để 2 assert mâu thuẫn).

- [ ] **Step 2: Run FAIL** → FAIL (asset hiện `hao: []` rỗng cả 64 quẻ).

- [ ] **Step 3: Sửa `tools/build_kinh_dich_data.py`** — thêm overlay tương tự `giaiThuong`:
  - Đọc `translations/hao_386_vi.json` nếu có; thiếu key → **in cảnh báo + để `text` rỗng** cho entry đó, KHÔNG fail script (giữ nguyên hành vi của overlay `giaiThuong`).
  - Với mỗi quẻ `kw`: `hao = [{'n': 1..6, 'text': trans[f'{kw}-{n}']['text']}]`; nếu `kw == 1` thêm `{'n': 7, ...}`; nếu `kw == 2` thêm `{'n': 8, ...}`.
  - Script tự assert: sau khi ghép, tổng số hào = 386 (nếu bản dịch thiếu key thì assert **fail** — vì lúc này bản dịch đã hoàn chỉnh).

- [ ] **Step 4: Chạy script** — Run: `python -I tools/build_kinh_dich_data.py`
  Expected: `OK assets/data/kinh_dich/que_64_vi.json: 64 quẻ` + `OK: 386 hao` + không có dòng `CANH BAO` về thiếu bản dịch.

- [ ] **Step 5: Run PASS** → PASS.

- [ ] **Step 6: Commit** — `feat(kd): ghép 386 lời hào vào asset` (chỉ commit `tools/build_kinh_dich_data.py` + file test; **KHÔNG** commit `assets/data/kinh_dich/que_64_vi.json` — đã .gitignore).

### Task 4: UI hiển thị lời hào (màn chi tiết + màn kết quả)

**Files:**
- Modify: `lib/kinhdich/pages/que_chi_tiet_page.dart` — hiện `Lời hào` đã có sẵn ở dòng 71–80 nhưng nhánh `if (que.hao.isNotEmpty)` chưa bao giờ chạy; sửa để hiện đúng **nhãn hào** + **đánh dấu hào động**.
- Modify: `lib/kinhdich/pages/ket_qua_page.dart` — hiện nội dung hào **ngay dưới sơ đồ hào** ở trang kết quả (hào động là trọng tâm — spec mục 4: "diễn giải GỐC + ĐỘNG + BIẾN").
- Test: `test/kinhdich/hao_hien_thi_test.dart`

**Interfaces:**
- Consumes: `Que.hao` (`List<Hao>` với `n` 1..6 / 7 / 8) từ Task 3.
- Produces: widget `LoiHaoList` tại `lib/kinhdich/pages/widgets/loi_hao_list.dart` — signature `LoiHaoList({required Que que, required int? haoDong})`. Dùng chung cho cả 2 màn (DRY).

- [ ] **Step 1: Write failing test** — `test/kinhdich/hao_hien_thi_test.dart`:
  - Load `QueDataLoader.loadAll()`, lấy quẻ 33 (Độn).
  - Widget test: dựng `LoiHaoList(que: q33, haoDong: 5)` → assert hiện **6** dòng lời hào, mỗi dòng có nhãn `Hào 1`..`Hào 6` và text khác rỗng.
  - Assert dòng `Hào 5` được **đánh dấu là hào động** (dùng `HaoGlyph(yang:..., dong: true)` hoặc `Key` riêng — chọn 1 cách rồi ghim test vào đúng cách đó).
  - Assert quẻ 1 hiện 7 dòng, trong đó dòng `Hào 7` có nhãn **"Dụng hào"** (KHÔNG phải "Hào 7").
  - Assert quẻ 2 hiện dòng `Hào 8` với nhãn **"Dụng hào"**.
  - Widget test màn chi tiết: pump `QueChiTietPage.route(q33)` → assert thấy chữ "Lời hào" và ít nhất 6 nhãn hào (dùng `cuonDen` helper đã có trong `test/core/data_credits_test.dart` vì ListView lazy).

- [ ] **Step 2: Run FAIL** → FAIL (nhánh `if (que.hao.isNotEmpty)` không chạy; widget `LoiHaoList` chưa tồn tại).

- [ ] **Step 3: Implement `lib/kinhdich/pages/widgets/loi_hao_list.dart`** — `StatelessWidget`, nhận `Que` + `int? haoDong`:
  - Với mỗi `h` trong `que.hao` (đã sort tăng `n`): một `Row` gồm cột trái cố định (`Hào 1`..`Hào 6`, hoặc `Dụng hào` cho `n` 7/8) + `HaoGlyph(yang: que.binary[h.n - 1] == '1', dong: h.n == haoDong)` + text `h.text`.
  - **Chỉ** dùng màu qua `Theme.of(context)` (accent cho hào động = `theme.colorScheme.primary`).
  - Với `n` = 7/8: KHÔNG vẽ `HaoGlyph` (dụng hào không thuộc 6 hào của quẻ) — chỉ nhãn + text.

- [ ] **Step 4: Nối vào 2 màn** — `que_chi_tiet_page.dart`: thay khối `if (que.hao.isNotEmpty) ...` bằng `LoiHaoList(que: que, haoDong: null)`. `ket_qua_page.dart`: thêm `LoiHaoList(que: goc, haoDong: ketQua.haoDong)` ngay **dưới** `Row` sơ đồ hào (trước phần "Tượng"), và tương ứng cho `bien` (quẻ biến) — hiển thị `LoiHaoList(que: bien, haoDong: null)` trong một khối `ExpansionTile` tên "Lời hào quẻ biến" để không làm trang quá dài.

- [ ] **Step 5: Run PASS** → PASS.

- [ ] **Step 6: Commit** — `feat(kd): hiện lời hào ở màn chi tiết + kết quả`.

### Task 5: Test hồi quy + đóng phase

**Files:**
- Test: `test/kinhdich/que_data_test.dart` (đã sửa ở Task 3), `test/kinhdich/hao_hien_thi_test.dart`

**Interfaces:**
- Consumes: toàn bộ Task 1–4.

- [ ] **Step 1: Chạy toàn suite** — Run: `flutter test`
  Expected: **tất cả PASS** (không có test nào còn assert `hao` rỗng).

- [ ] **Step 2: Chạy analyze** — Run: `flutter analyze`
  Expected: `No issues found!`.

- [ ] **Step 3: Smoke test trên máy thật** — build debug APK, cài, mở 1 quẻ có hào động → xác nhận lời hào hiện đúng vị trí, hào động được tô màu, màn chi tiết hiện đủ 6 hào. (Máy thật: realme 8 Pro, serial `1a79dec0`; nếu `adb devices` rỗng → `adb kill-server` + `adb start-server` rồi thử lại.)

- [ ] **Step 4: Commit** — `chore(kd): phase 2A lời hào — test + smoke pass`.

## Quy trình pháp lý (bắt buộc đọc trước Task 2)

Sau khi dọn pháp lý ngày 2026-12-01, `assets/data/kinh_dich/que_64_vi.json` **không còn
trong git** (chứa `luanGiai` verbatim từ tinix — không LICENSE). Nghĩa là:

- **Bản dịch lời hào** đi vào `translations/hao_386_vi.json` → **được commit**
  (bản dịch của chính chủ nhân, nền Hán văn CC0 → không có vấn đề bản quyền).
- **File asset** (`que_64_vi.json`) vẫn nằm ngoài git → **không commit**, chỉ sinh
  lại bằng `python -I tools/build_kinh_dich_data.py` (cần `data_sources/` có sẵn).
- **Không** ghi bản tiếng Anh Baynes vào bất kỳ file tracked nào (kể cả nhật ký
  dịch) — chỉ dùng để đối chiếu nghĩa tại máy.

## Phần để người thực hiện tự quyết (không hỏi lại)

- Tên class/hàm phụ (trừ `LoiHaoList`, `Hao`, `Que` — đã cố định ở trên).
- Bố cục chi tiết trong `LoiHaoList` (cột trái hay trên).
- Có dùng `ExpansionTile` cho quẻ biến hay không.
- Câu chữ trong bản dịch VI (miễn đúng nghĩa + đúng thuật ngữ + không thêm ý).
