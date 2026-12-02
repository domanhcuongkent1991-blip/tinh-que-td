# Tinh Quẻ — Phase 2B (Nội dung Ngô Tất Tố + UI 4 tab) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**v2 — 2026-12-02.** Sửa v1 theo phát hiện khi đo thật file nguồn: schema v1 **mất 373.595/756.853 ký tự prose (49%)**. v2 giữ **798.332/798.332 ký tự = 100%**, đã kiểm chứng bằng prototype `C:\tmp\ZCodeScratch\tinhque-check\proto_parser.py` (chênh lệch 0).

**Goal:** Màn chi tiết quẻ hiện **toàn bộ nội dung Kinh Dịch của Ngô Tất Tố**
(lời quẻ, 386 lời hào, tượng hào, thoán truyện, văn ngôn, 3 tầng giải nghĩa +
các tầng bàn luận khác) chia thành **4 tab** để đọc dễ trên điện thoại.

**Architecture:** Script Python đọc file nguồn Ngô Tất Tố (1.46 MB markdown, ngoài
git) → parse thành **64 file JSON** (mỗi quẻ 1 file, trung bình 20 KB) → app nạp
**lazy** từng file khi mở màn chi tiết. Model Dart mới `NgttQue` giữ nội dung đầy
đủ, tách khỏi `Que` (khung 64 quẻ vẫn nạp 1 lần lúc mở app).

**Tech Stack:** Python 3.12 (chỉ đọc file cục bộ, KHÔNG network) + Dart/Flutter
(hiện có). Không thêm package nào.

**Spec:** `D:\app-tinh-que\docs\superpowers\specs\2026-11-29-app-tinh-que-design.md`
(mục 9 nguồn dữ liệu, mục 11 visual) — plan này thực thi phần "phase 2 nội dung
đầy đủ" của mục 7.12.

## Global Constraints

- **Nguồn duy nhất: file Ngô Tất Tố của chủ nhân** —
  `C:\Users\Admin\Desktop\kinh-dich-ngo-tat-to-ban-day-du.md`
  (1.464.976 byte, 11.724 dòng). Ngô Tất Tố (1893–20/04/1954) → public domain tại
  VN (Điều 27 Luật SHTT) và đa số quốc gia → **sạch pháp lý**.
- **Asset sinh ra nằm NGOÀI git** (chủ nhân chốt 2026-12-01) — giữ nguyên nguyên
  tắc của repo: `assets/data/kinh_dich/que_64_vi.json` đã .gitignore vì chứa
  `luanGiai` verbatim từ tinix (không LICENSE). Asset mới cùng hưởng: thêm
  `assets/data/kinh_dich/ngtt/` vào `.gitignore`.
- **Không ghi bản tiếng Anh Baynes hay text tinix** vào bất kỳ file tracked nào.
- **UI: tiếng Việt duy nhất** (chủ nhân chốt) — KHÔNG hiện "Nguyên văn" (Hán) hay
  "Dịch âm" (phiên âm). Chỉ "Dịch nghĩa" + các tầng giải nghĩa.
- **Mọi màu qua `Theme.of(context)`** — cấm hardcode hex trong widget (spec mục
  11). Touch ≥ 44px.
- **Test mới phải gọi `moLichSuInMemory()`** nếu pump `App` — bẫy test-isolation đã
  ghi ở `app-tinh-que-rootbundle-test-isolation`.
- **Import `package:material_ui/material_ui.dart`** trong test (KHÔNG
  `flutter/material.dart`) — `material_ui` là package RIÊNG, class Material-specific
  là 2 Dart type độc lập → `find.byType(Card)` không match nếu import sai.
  `material_ui` export `TabBar` (`src/tabs.dart:1036`), `DefaultTabController`
  (`src/tab_controller.dart:366`), `ExpansionTile` (`src/expansion_tile.dart:138`).
- Mỗi task kết thúc bằng `git commit` cục bộ (không push). Repo **chưa có
  remote** — không tạo remote.
- `python -I -c "..."` in Hán văn ra console **crash cp1252** → phải có
  `sys.stdout.reconfigure(encoding='utf-8')`.
- `json.dump` Python 3.12: `fp` là **keyword-only** → `with io.open(...) as f:
  json.dump(data, f, ...)`.

## Rulings đã chốt (chủ nhân, 2026-12-01)

1. **Parse thẳng từ file nguồn** → asset. KHÔNG giữ `translations/hao_386_vi.json`
   (194 hào đã dịch theo văn phong phiên trước) làm tầng trung gian → **xoá file
   đó + `translations/hao_dich_xu_dien.md`**.
2. **"Thoán từ (tiếp)" ở quẻ 41 và 62 → nối thành 1 lời quẻ** (cùng 1 lời quẻ bị
   tách 2 đoạn trong nguồn).
3. **Chia 64 file** — mỗi quẻ 1 file ~20 KB, app nạp lazy theo quẻ.
4. **4 tab**: Lời quẻ · Lời hào · Tượng · Giải nghĩa:
   - Lời quẻ = Thoán từ + Thoán truyện + Văn ngôn
   - Lời hào = accordion 6–7 hào; mỗi hào = lời hào + tượng hào + các tầng giải
     nghĩa (gập)
   - Tượng = Tượng truyện
   - Giải nghĩa = giải nghĩa 3 tầng mức quẻ ("Giải nghĩa mở đầu")
5. **Thoán từ KHÔNG đưa vào mảng hào** — Thoán từ là lời quẻ, không phải lời hào.
6. **Sửa schema để GIỮ TOÀN BỘ prose nguồn** (chủ nhân chọn 2026-12-02, sau khi
   đo thật cho thấy schema v1 mất 49% prose). Mọi tầng giải nghĩa — không chỉ
   3 tầng — đều được lưu và hiển thị.

## Dữ kiện đã đo trên file nguồn (dùng lại, đừng đo lại)

Đo lại bằng script tạm `C:\tmp\ZCodeScratch\tinhque-check\measure_prose.py` +
`proto_parser.py` ngày 2026-12-02. **Mọi con số dưới đây đã verify bằng code.**

| Mục | Kết quả |
|---|---|
| `### Quẻ N: Tên` | 64 quẻ (dòng 78 → 11396) |
| `#### Thoán từ` | 66 (= 64 quẻ + 2 `Thoán từ (tiếp)` ở quẻ 41, 62) |
| `#### Thoán truyện N` | 187 (172 có số + 15 không số) |
| `#### Văn ngôn N` | 40 (chỉ quẻ 1 và 2) |
| `#### Tượng truyện` | 64 |
| `#### Giải nghĩa mở đầu` | 62 (thiếu ở quẻ 1, 2) |
| `#### Hào từ N. Tên` | 384 |
| `#### Tượng hào N. Tên` | 384 |
| `#### Dụng cửu` / `#### Dụng lục` | 1 mỗi loại (quẻ 1 / quẻ 2) |
| `#### Tượng Dụng cửu` / `#### Tượng Dụng lục` | 1 mỗi loại (quẻ 1 / quẻ 2) |
| `##### Giải nghĩa` | 1133 block, 2.068 đoạn prose |
| Trường `- **Dịch nghĩa:**` | 1127 section có trường này |
| **Tổng prose nguồn** | **798.332 ký tự** |

**Phân bố prose theo nhóm heading** (quyết định schema mới):

| Nhóm | Sections | Đoạn prose | Ký tự |
|---|---|---|---|
| Hào từ | 384 | 840 | 383.258 |
| Tượng hào | 384 | 521 | 111.347 |
| Thoán truyện | 187 | 311 | 99.916 |
| Thoán từ | 66 | 161 | 84.530 |
| Giải nghĩa mở đầu | 62 | 65 (direct) | 41.098 |
| Tượng truyện | 64 | 126 | 40.738 |
| Văn ngôn | 40 | 98 | 33.182 |
| Dụng cửu | 1 | 4 | 2.820 |
| Dụng lục | 1 | 2 | 680 |
| Tượng Dụng cửu | 1 | 2 | 250 |
| Tượng Dụng lục | 1 | 3 | 513 |

**Cấu trúc 3 tầng giải nghĩa — ĐO THẬT, khác plan v1:**

Plan v1 giả định "3 tầng: Trình Di → Chu Hy → tiên Nho" và tách bằng block
`##### Giải nghĩa`. Đo thật cho thấy **3 giả định đó sai**:

1. **Tầng KHÔNG phải lúc nào cũng đủ 3.** Chỉ **87/1133 block** có đủ 3 tầng.
   632 block có 2 tầng (thiếu tiên Nho), 360 chỉ có 1 tầng (thiếu Chu Hy).
2. **Nguồn có tầng thứ 4+** — 22 commentator khác, đếm trên toàn asset:
   Hồ Vân Phong (8), Hồ Song Hồ (5), Khâu Kiến An (3), Lý Long Sơn (3),
   Ngô Lâm Xuyên (2), Họ Vương, Họ Lý, Hồ Quảng, Lan Đình Thụy, Dương Thành Trai,
   Hồng Quát Sương, Sái Tiết Trai, Khấu Kiến An, Hồ Song Hổ, Hạng Bình Âm,
   Chu Hán Thương, Họ Lôi, Lý Xuân Niên, Từ Tiến Trai, Hồ Song Phương,
   Sách Đông Lâm của Quách Phác. Tổng số tầng đếm được trong asset:
   **1170 "Trình Di" + 753 "Chu Hy" + 123 "tiên Nho" + 49 commentator + 6 "Chưa rõ"**.
3. **`Giải nghĩa mở đầu` KHÔNG có block `##### Giải nghĩa`** — nó là prose trực
   tiếp ngay dưới heading `####`. 60/62 quẻ chỉ có 1 tầng (Trình Di); quẻ 44
   có 2 tầng (thêm tiên Nho); quẻ 48 có 2 tầng + 1 commentator (Lý Long Sơn).

→ **Schema mới: lưu tầng dạng danh sách động, KHÔNG cố định 3 tầng.**

### Schema JSON mới (đã verify 0 mất dữ liệu)

```json
{
  "kingWen": 1,
  "ten": "Kiền",
  "thoanTu": "Kiền: Đầu cả, hanh thông, lợi tốt, chính bền.",
  "thoanTuProse": [
    {"ten": "Trình Di", "doan": ["Truyện của Trình Di. ..."]},
    {"ten": "Chu Hy", "doan": ["..."]}
  ],
  "thoanTruyen": [
    {"so": 1, "dichNghia": "Thoán Truyện nói rằng: ...",
     "prose": [{"ten": "Trình Di", "doan": ["..."]}]}
  ],
  "vanNgon": [
    {"so": 1, "dichNghia": "Văn Ngôn nói rằng: ...",
     "prose": [{"ten": "Trình Di", "doan": ["..."]}]}
  ],
  "tuongTruyen": {
    "dichNghia": "Lời Tượng nói rằng: ...",
    "prose": [{"ten": "Trình Di", "doan": ["..."]}]
  },
  "giaiNghiaQue": [
    {"ten": "Trình Di", "doan": ["Truyện của Trình Di. ..."]}
  ],
  "hao": [
    {"n": 1, "ten": "Sơ cửu",
     "dichNghia": "Rồng lặn chớ dùng.",
     "nghia": [{"ten": "Trình Di", "doan": ["..."]}],
     "tuongHao": {"dichNghia": "Rồng lặn chớ dùng, Dương ở dưới vậy.",
                  "prose": [{"ten": "Trình Di", "doan": ["..."]}]}}
  ]
}
```

Mỗi `prose` là **list object `{ten, doan}`**: `ten` = tên tầng (string tự do —
`"Trình Di"`, `"Chu Hy"`, `"tiên Nho"`, hoặc tên commentator như `"Hồ Vân Phong"`),
`doan` = list đoạn. Mọi list đều **có thể rỗng**.

**Vì sao `dichNghia` vẫn tách riêng khỏi `prose`:** trường `- **Dịch nghĩa:**`
là **1 dòng riêng** của mỗi section (phần "dịch nghĩa" của Ngô Tất Tố), còn
`prose` là **phần giải nghĩa 3+ tầng** nằm trong block `##### Giải nghĩa`. Hai
thứ khác nhau, đều cần giữ.

### 6 lỗi trong nguồn (script tự xử lý, KHÔNG sửa file nguồn)

| Vị trí | Vấn đề | Cách xử lý |
|---|---|---|
| quẻ 2 hào 6 | `Dịch nghĩa` không có tiền tố "Hào Sáu Trên:" | regex bóc tiền tố, không khớp → giữ nguyên chuỗi |
| quẻ 47 hào 5 | không có tiền tố | như trên |
| quẻ 53 hào 2 | không có tiền tố | như trên |
| quẻ 14 hào 3 | dùng `.` thay vì `:` (`Hào Chín Ba. Tước công…`) | regex chấp nhận `[:.；;]` |
| quẻ 21 hào 1 | dùng `;` thay vì `:` (`Hào Chín Đầu; Xéo xiềng…`) | như trên |
| 4 typo tiền tố | `Hào Chin Tư`, `Hào Sáu năm`, `Hào chín Ba`, `Háo Sáu Trên` | regex không phụ thuộc chính tả |

Regex bóc tiền tố: `^(?:Hào|Háo|Dụng|dụng)\s+[^:;.]{0,20}?[:;.]\s*`
(đo thật: 386/386 lời hào sau khi bóc đều **không rỗng**).

### 4 chỗ nguồn có tiền tố tầng khác chuẩn (script tự chấp nhận)

| Chỗ | Trong nguồn | Xử lý |
|---|---|---|
| `Bản Nghĩa của Trình Di` | 3 lần (quẻ 5 hào 5, quẻ 6 tượng truyện, quẻ 7 hào 1) | coi như tầng "Trình Di" |
| `Truyện của Trinh Di` | 2 lần (quẻ 45, quẻ 48) | coi như tầng "Trình Di" |
| `Lời bàn của Chu Hy` | 1 lần (quẻ 59 hào 3) | coi như tầng "Chu Hy" |
| `Bản nghĩa cua Chu Hy` | 1 lần | coi như tầng "Chu Hy" |

**6 đoạn "không rõ"** (đoạn đầu tiên của block, không có mốc tầng, không phải
commentator): quẻ 1 văn ngôn 20, quẻ 6 hào 2, quẻ 7 hào 4, quẻ 28 tượng hào 5,
quẻ 33 hào 1, quẻ 64 tượng hào 2. 4 đoạn trong số đó là **ghi chú của người
số hóa** trong ngoặc `(...)` — ví dụ `(Nguồn không có đoạn giải nghĩa riêng cho
đoạn này.)`. → Tầng tên `"Chưa rõ"`, **vẫn lưu, không xóa**.

### 4 section có >1 block `##### Giải nghĩa`

| Quẻ | Section | Số block |
|---|---|---|
| 24 | Thoán từ | 2 |
| 45 | Thoán từ | 3 |
| 48 | Thoán từ | 2 |
| 55 | Tượng hào 4. Cửu tứ | 3 |

→ Script phải **nối các block của cùng section thành 1 list đoạn** (giữ thứ tự),
không được giữ dạng list-block lồng nhau.

## Review Focus

Các lỗi có xác suất cao nhất mà test chưa ghim — mỗi dòng gắn với task sở hữu:

1. **Mất prose**: script bỏ sót tầng nào đó → người dùng đọc thiếu nội dung mà
   không có tín hiệu nào. Test phải đo **tổng ký tự prose trong asset == tổng ký
   tự prose trong nguồn** (798.332). → Task 1.
2. **Sai thứ tự hào**: hào `n=1` phải là hào DƯỚI cùng (bottom→top), khớp
   `binary[n-1]=='1'` là dương. Lệch 1 hào = đọc sai nghĩa toàn bộ quẻ. → Task 2.
3. **Bóc sai tiền tố "Hào X:"**: 6 entry dùng dấu phân cách khác (`.` / `;` /
   không có) và 4 entry có typo tiền tố → lời hào hiển thị kèm tiền tố thừa.
   → Task 1.
4. **Mất 1 tầng giải nghĩa**: code giả định cả 3 tầng (Trình Di / Chu Hy / tiên
   Nho) đều có mặt → hiện heading rỗng HOẶC giấu mất tầng có thật. → Task 1,
   Task 3.
5. **Quẻ 1 có 7 hào, quẻ 2 có 7 hào** — hào `n=7` (Dụng cửu, quẻ 1) và `n=8` (Dụng
   lục, quẻ 2) **KHÔNG thuộc 6 hào của quẻ** → không được vẽ glyph (không có
   `binary[n-1]`), nhãn phải là "Dụng hào" chứ không phải "Hào 7"/"Hào 8". → Task 3.
6. **Nối sai "Thoán từ (tiếp)"**: quẻ 41 và 62 có 2 đoạn Thoán từ là 1 lời quẻ duy
   nhất → tách thành 2 lời quẻ là sai ngữ nghĩa. → Task 1.

---

### Task 1: Script parse file Ngô Tất Tố → 64 file JSON

**Files:**
- Create: `tools/build_ngtt_data.py` (tracked)
- Create (chạy, KHÔNG commit): `data_sources/kinh_dich_ngo_tat_to.md` — copy từ Desktop (đã .gitignore)
- Create (chạy, KHÔNG commit): `assets/data/kinh_dich/ngtt/que_01.json` .. `que_64.json` (thêm `.gitignore`)

**Interfaces:**
- Consumes: `data_sources/kinh_dich_ngo_tat_to.md` (copy của file chủ nhân gửi).
- Produces: `assets/data/kinh_dich/ngtt/que_{NN}.json`, NN = 01..64, schema ở mục
  "Schema JSON mới" phía trên.

- [x] **Step 1: Copy file nguồn vào `data_sources/`** — Run:
  ```
  cp "C:/Users/Admin/Desktop/kinh-dich-ngo-tat-to-ban-day-du.md" data_sources/kinh_dich_ngo_tat_to.md
  ```
  Expected: file tồn tại, `wc -c` = 1464976.

- [x] **Step 2: Viết `tools/build_ngtt_data.py`** — chỉ đọc file cục bộ, `io.open(..., encoding='utf-8')`, KHÔNG network. Logic:
  - Tách theo `^###\s+Quẻ\s+(\d+)` → 64 nhóm.
  - Trong mỗi nhóm, chia theo `^####\s+(.+)$` → mỗi section có: `fields` (các dòng
    `- **X:** value`), `direct` (prose ngay dưới heading), `blocks` (list block
    `##### Giải nghĩa`, mỗi block là list đoạn).
  - Phân loại section theo prefix heading: `Thoán từ` / `Thoán truyện` /
    `Văn ngôn` / `Tượng truyện` / `Giải nghĩa mở đầu` / `Hào từ` / `Tượng hào` /
    `Dụng cửu` / `Dụng lục` / `Tượng Dụng cửu` / `Tượng Dụng lục`.
  - **Tách tầng** (`tach_tang(doan)`): quét từng đoạn, regex nhận diện mốc tầng
    ở đầu đoạn; đoạn có mốc → mở tầng mới; đoạn không có mốc → **nối vào tầng
    đang mở**; nếu chưa có tầng nào mở → tầng tên `"Chưa rõ"`.
    - Mốc tầng (chấp nhận typo): `^(?:Truyện|Bản Nghĩa) của Tr(?:ình|inh) Di\.?\s*`
      → "Trình Di"; `^Bản Nghĩa của Chu Hy\.?\s*` → "Chu Hy";
      `^Lời bàn của Chu Hy\.?\s*` → "Chu Hy";
      `^Lời bàn của tiên Nho\.?\s*` → "tiên Nho";
      `^(?:Lời bàn của\s+)?(<Tên>) (?:nói rằng|bàn rằng)\s*:` → tên commentator
      (giữ nguyên tên, ví dụ "Hồ Vân Phong").
    - Đoạn thuộc 4 tầng chuẩn nhưng **mở đầu không đúng mốc** → gộp vào tầng
      đang mở trước đó.
  - **Nối các block `##### Giải nghĩa` của cùng section** thành 1 list đoạn
    (4 section nhiều block — xem bảng ở trên).
  - **Bóc tiền tố lời hào**: `^(?:Hào|Háo|Dụng|dụng)\s+[^:;.]{0,20}?[:;.]\s*` —
    khớp → lấy phần sau; không khớp → giữ nguyên chuỗi.
  - **Gắn theo quẻ**:
    - `thoanTu` = nối `Dịch nghĩa` của mọi section `Thoán từ` (kể cả `(tiếp)`)
      bằng `' '`; `thoanTuProse` = nối `prose` của các section đó.
    - `thoanTruyen` = list `{so, dichNghia, prose}` — `so` = số trong heading
      (`Thoán truyện 1` → 1; `Thoán truyện` không số → 0).
    - `vanNgon` = list `{so, dichNghia, prose}`.
    - `tuongTruyen` = `{dichNghia, prose}` của section `Tượng truyện` (shape
      `NgttDoan`).
    - `giaiNghiaQue` = `prose` của section `Giải nghĩa mở đầu` (list `{ten, doan}`).
    - `hao` = list theo `n` tăng dần; `Hào từ N. Tên` → `{n, ten, dichNghia, nghia}`;
      `Dụng cửu` → `n=7`, `ten="Dụng cửu"`; `Dụng lục` → `n=8`, `ten="Dụng lục"`.
      `Tượng hào N` → gắn `tuongHao = {dichNghia, prose}` vào `hao[N]`
      (shape `NgttDoan`).
      `Tượng Dụng cửu` → `tuongHao` của `hao[7]`; `Tượng Dụng lục` → `hao[8]`.
  - Script tự **assert** và exit 1 nếu: số quẻ ≠ 64; quẻ nào (khác 1, 2) thiếu
    hào 1..6; quẻ 1 thiếu `n=7`; quẻ 2 thiếu `n=8`; quẻ nào khác 1, 2 có
    `n=7`/`n=8`; tổng số hào ≠ 386; bất kỳ hào nào có `dichNghia` rỗng sau khi
    bóc; **tổng ký tự prose trong asset ≠ 798.332**; **có section nào đó không
    được phân loại vào nhóm nào** (bắt buộc — nếu bỏ qua heading lạ thì prose
    của nó mất im lặng).

- [x] **Step 2b: Đối chiếu kích thước asset** — Sau khi script chạy, kiểm tra
  kích thước file sinh ra khớp prototype đã đo:
  | Quẻ | Bytes |
  |---|---|
  | 1 | 81.738 |
  | 45 | 24.197 |
  | 48 | 21.535 |
  | 64 | 15.952 |
  | **Tổng 64 file** | **1.298.681 byte ≈ 1.268 KB** |

  Run: `du -sb assets/data/kinh_dich/ngtt/` → kỳ vọng ~1.298.681.
  Lệch >1% → kiểm tra lại phép đếm prose (thiếu section chưa phân loại).

- [x] **Step 3: Chạy script** — Run: `python -I tools/build_ngtt_data.py`
  Expected in ra:
  ```
  OK assets/data/kinh_dich/ngtt/: 64 file
  OK: 386 hao (384 chinh + 2 dung hao)
  OK: 64 thoan tu (2 que co 2 doan -> da noi)
  OK: 798332 ky tu prose giu nguyen (0 mat)
  ```
  và KHÔNG có dòng `CANH BAO`.

- [x] **Step 4: Verify độc lập bằng lệnh Python khác** — Run:
  ```
  python -I -c "import io,json,glob;fs=sorted(glob.glob('assets/data/kinh_dich/ngtt/*.json'));print(len(fs));d=json.load(io.open(fs[0],encoding='utf-8'));print(d['kingWen'],d['ten'],len(d['hao']));print(d['hao'][0]['dichNghia'])"
  ```
  Expected: `64`, `1 Kiền 7`, và lời hào 1 KHÔNG còn tiền tố "Hào Chín Đầu:".

- [x] **Step 5: Thêm `.gitignore`** — sửa `D:\app-tinh-que\.gitignore`, thêm vào khối cuối:
  ```
  # assets/data/kinh_dich/ngtt/ — nội dung Ngô Tất Tố (public domain nhưng giữ
  # nguyên tắc "asset ngoài git" của repo; sinh lại bằng tools/build_ngtt_data.py).
  assets/data/kinh_dich/ngtt/
  ```

- [x] **Step 6: Commit** — `chore(kd): script parse nội dung Ngô Tất Tố → 64 file asset`
  (chỉ commit `tools/build_ngtt_data.py` + `.gitignore`; file `data_sources/` và `assets/.../ngtt/` KHÔNG commit).

---

### Task 2: Model Dart `NgttQue` + loader lazy

**Files:**
- Create: `lib/kinhdich/model/ngtt_que.dart`
- Create: `lib/kinhdich/data/ngtt_loader.dart`
- Test: `test/kinhdich/ngtt_data_test.dart`

**Interfaces:**
- Produces: `lib/kinhdich/model/ngtt_que.dart` với 4 class:

```dart
/// 1 tầng giải nghĩa. `ten` tự do: "Trình Di", "Chu Hy", "tiên Nho", tên
/// commentator ("Hồ Vân Phong"), hoặc "Chưa rõ".
class NgttTang {
  const NgttTang({required this.ten, this.doan = const []});
  final String ten;
  final List<String> doan;
  factory NgttTang.fromJson(Map<String, dynamic> j) => /* đọc ten + doan */;
}

/// 1 mục có số thứ tự (Thoán truyện N / Văn ngôn N).
class NgttMuc {
  const NgttMuc({required this.so, required this.dichNghia, this.prose = const []});
  final int so;
  final String dichNghia;
  final List<NgttTang> prose;
  factory NgttMuc.fromJson(Map<String, dynamic> j) => /* ... */;
}

/// 1 đoạn "Dịch nghĩa" + các tầng giải nghĩa kèm theo (Tượng truyện / Tượng hào).
class NgttDoan {
  const NgttDoan({this.dichNghia = '', this.prose = const []});
  final String dichNghia;
  final List<NgttTang> prose;
  factory NgttDoan.fromJson(Map<String, dynamic> j) => /* ... */;
}

/// 1 hào: lời hào + tượng hào + các tầng giải nghĩa.
class NgttHao {
  const NgttHao({
    required this.n,
    required this.ten,
    required this.dichNghia,
    this.nghia = const [],
    this.tuongHao = const NgttDoan(),
  });
  final int n;        // 1..6; 7 = Dụng cửu (quẻ 1); 8 = Dụng lục (quẻ 2)
  final String ten;   // "Sơ cửu" | "Dụng cửu"
  final String dichNghia;  // lời hào, KHÔNG kèm tiền tố "Hào X:"
  final List<NgttTang> nghia;
  final NgttDoan tuongHao;
  factory NgttHao.fromJson(Map<String, dynamic> j) => /* ... */;
}

/// Nội dung Ngô Tất Tố của 1 quẻ.
class NgttQue {
  const NgttQue({
    required this.kingWen,
    required this.ten,
    required this.thoanTu,
    this.thoanTuProse = const [],
    this.thoanTruyen = const [],
    this.vanNgon = const [],
    this.tuongTruyen = const NgttDoan(),
    this.giaiNghiaQue = const [],
    this.hao = const [],
  });
  final int kingWen;
  final String ten;
  final String thoanTu;            // đã nối cả "Thoán từ (tiếp)"
  final List<NgttTang> thoanTuProse;
  final List<NgttMuc> thoanTruyen;
  final List<NgttMuc> vanNgon;
  final NgttDoan tuongTruyen;
  final List<NgttTang> giaiNghiaQue;
  final List<NgttHao> hao;
  factory NgttQue.fromJson(Map<String, dynamic> j) => /* ... */;
}
```

- Produces: `lib/kinhdich/data/ngtt_loader.dart`:

```dart
class NgttLoader {
  NgttLoader._();
  static const _dir = 'assets/data/kinh_dich/ngtt';
  static Future<NgttQue?> load(int kingWen) async;   // null nếu thiếu/lỗi
}
```

`load` đọc `'$_dir/que_${kingWen.toString().padLeft(2, '0')}.json'` qua `rootBundle.loadString`, `jsonDecode`, `NgttQue.fromJson`. **Bọc try/catch → trả `null`** (giống `LapXuanLoader.load()` ở `lib/kinhdich/data/lap_xuan_loader.dart:20` — không làm app crash).

- [ ] **Step 1: Viết test fail** — `test/kinhdich/ngtt_data_test.dart`:

```dart
group('NgttLoader', () {
  test('nạp đủ 64 quẻ, mỗi quẻ có đúng số hào', () async {
    for (var kw = 1; kw <= 64; kw++) {
      final q = await NgttLoader.load(kw);
      expect(q, isNotNull, reason: 'quẻ $kw');
      expect(q!.kingWen, kw);
      final nCo = q.hao.map((h) => h.n).toList()..sort();
      if (kw == 1) {
        expect(nCo, [1, 2, 3, 4, 5, 6, 7]);
      } else if (kw == 2) {
        expect(nCo, [1, 2, 3, 4, 5, 6, 8]);
      } else {
        expect(nCo, [1, 2, 3, 4, 5, 6]);
      }
    }
  });

  test('mọi lời hào khác rỗng và KHÔNG còn tiền tố', () async {
    // Regex bao trọn cả typo "Háo ..." và "Dụng/dụng ..." trong nguồn.
    final coTienTo = RegExp(r'^(Hào|Háo|Dụng|dụng)\s');
    for (var kw = 1; kw <= 64; kw++) {
      final q = (await NgttLoader.load(kw))!;
      for (final h in q.hao) {
        expect(h.dichNghia.trim(), isNotEmpty, reason: 'quẻ $kw hào ${h.n}');
        expect(h.dichNghia, isNot(matches(coTienTo)),
            reason: 'quẻ $kw hào ${h.n} còn tiền tố: "${h.dichNghia}"');
      }
    }
  });

  test('tổng 386 hào; quẻ 1 Dụng cửu (n=7), quẻ 2 Dụng lục (n=8)', () async {
    var tong = 0;
    for (var kw = 1; kw <= 64; kw++) {
      final q = (await NgttLoader.load(kw))!;
      tong += q.hao.length;
      final dung = q.hao.where((h) => h.n > 6).toList();
      if (kw == 1) {
        expect(dung.single.n, 7);
        expect(dung.single.ten, 'Dụng cửu');
      }
      if (kw == 2) {
        expect(dung.single.n, 8);
        expect(dung.single.ten, 'Dụng lục');
      }
      if (kw != 1 && kw != 2) expect(dung, isEmpty);
    }
    expect(tong, 386);
  });

  test('KHÔNG mất prose: tổng ký tự prose == 798.332', () async {
    // Đếm mọi đoạn prose trong mọi tầng của cả 64 quẻ.
    var tong = 0;
    for (var kw = 1; kw <= 64; kw++) {
      final q = (await NgttLoader.load(kw))!;
      tong += _demChars(q.thoanTuProse);
      tong += _demChars(q.giaiNghiaQue);
      tong += _demChars(q.tuongTruyen.prose);
      for (final m in q.thoanTruyen) tong += _demChars(m.prose);
      for (final m in q.vanNgon) tong += _demChars(m.prose);
      for (final h in q.hao) {
        tong += _demChars(h.nghia);
        tong += _demChars(h.tuongHao.prose);
      }
    }
    expect(tong, 798332);
  });

  test('có tầng KHÔNG phải 3 tầng chuẩn (commentator)', () async {
    // Quẻ 1 hào 3 có Họ Vương; quẻ 59 hào 3 có Lời bàn của Chu Hy.
    final q1 = (await NgttLoader.load(1))!;
    final ten1 = q1.hao.firstWhere((h) => h.n == 3).nghia.map((t) => t.ten);
    expect(ten1, contains('Họ Vương'));

    final q59 = (await NgttLoader.load(59))!;
    final ten59 = q59.hao.firstWhere((h) => h.n == 3).nghia.map((t) => t.ten);
    expect(ten59, contains('Chu Hy'));
  });
});
```

Helper trong file test:
```dart
int _demChars(List<NgttTang> tangs) =>
    tangs.fold(0, (s, t) => s + t.doan.fold(0, (a, d) => a + d.length));
```

- [x] **Step 2: Run FAIL** → FAIL (chưa có `NgttLoader`).

- [x] **Step 3: Implement `lib/kinhdich/model/ngtt_que.dart`** — 4 class theo Interfaces
  block. `fromJson` đọc list với `as List? ?? const []`, mỗi phần tử
  `Map<String, dynamic>`; `NgttTang.doan` là `List<String>`.

- [x] **Step 4: Implement `lib/kinhdich/data/ngtt_loader.dart`** — `load(int kingWen)`
  trả `NgttQue?`, bọc try/catch, dùng `rootBundle.loadString`.

- [x] **Step 5: Run PASS** → PASS (83 + 6 test mới = 89; `flutter analyze` sạch).
  Lưu ý: thêm khai báo asset `assets/data/kinh_dich/ngtt/` vào `pubspec.yaml`
  (bắt buộc — test đọc asset qua `rootBundle`).

- [x] **Step 6: Commit** — `feat(kd): model NgttQue + loader lazy 64 quẻ Ngô Tất Tố`.

---

### Task 3: Widget `QueChiTietPage` chuyển sang 4 tab

**Files:**
- Modify: `lib/kinhdich/pages/que_chi_tiet_page.dart` (89 dòng hiện tại — viết lại `body`)
- Modify: `pubspec.yaml` — khai báo asset thư mục
- Create: `lib/kinhdich/pages/widgets/ngtt_tab_loi_que.dart`, `ngtt_tab_loi_hao.dart`, `ngtt_tab_tuong.dart`, `ngtt_tab_giai_nghia.dart`, `ngtt_tang_block.dart`
- Test: `test/kinhdich/ngtt_ui_test.dart`

**Interfaces:**
- Consumes: `NgttLoader.load(kingWen)` (Task 2), `Que` (khung 64 quẻ), `HaoGlyph` (`lib/kinhdich/pages/widgets/hao_glyph.dart`).
- Produces: 5 widget con trong `lib/kinhdich/pages/widgets/`:
  - `NgttTabLoiQue({required NgttQue ngtt})` — Thoán từ + Thoán truyện + Văn ngôn.
  - `NgttTabLoiHao({required NgttQue ngtt, required Que que, required int? haoDong})` — accordion 6–7 hào.
  - `NgttTabTuong({required NgttQue ngtt})` — Tượng truyện.
  - `NgttTabGiaiNghia({required NgttQue ngtt})` — các tầng giải nghĩa mức quẻ.
  - `NgttTangBlock({required List<NgttTang> tangs})` — dùng chung mức quẻ + mức hào;
    hiện mỗi tầng thành 1 khối: tiêu đề = `tang.ten`, nội dung = các đoạn.
    **Chỉ hiện tầng có `doan` khác rỗng.**

- [ ] **Step 1: Khai báo asset trong `pubspec.yaml`** — sửa khối `assets:`:
  ```yaml
  assets:
    - assets/data/kinh_dich/que_64_vi.json
    - assets/data/kinh_dich/lap_xuan_map.json
    - assets/data/kinh_dich/ngtt/
  ```
  (khai báo THƯ MỤC → Flutter bundle tất cả file `.json` bên trong).

- [ ] **Step 2: Viết test fail** — `test/kinhdich/ngtt_ui_test.dart`:
  ```dart
  group('QueChiTietPage — 4 tab Ngô Tất Tố', () {
    testWidgets('có 4 tab: Lời quẻ / Lời hào / Tượng / Giải nghĩa', (tester) async {
      final q33 = (await QueDataLoader.loadAll()).firstWhere((q) => q.kingWen == 33);
      await tester.pumpWidget(MaterialApp(home: QueChiTietPage(que: q33)));
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('Lời quẻ'), findsOneWidget);
      expect(find.text('Lời hào'), findsOneWidget);
      expect(find.text('Tượng'), findsOneWidget);
      expect(find.text('Giải nghĩa'), findsOneWidget);
    });
    testWidgets('tab Lời hào hiện 6 accordion cho quẻ 33', (tester) async {
      // tap tab "Lời hào", pumpAndSettle
      // expect(find.byType(ExpansionTile), findsNWidgets(6));
    });
    testWidgets('quẻ 1: nhãn "Dụng hào", KHÔNG vẽ glyph cho hào 7', (tester) async {
      // pump trang quẻ 1 → tab "Lời hào"
      // expect(find.text('Dụng hào'), findsOneWidget);
      // expect(find.byType(HaoGlyph), findsNothing);  // hào 7 không thuộc 6 hào của quẻ
    });
    testWidgets('quẻ 2: nhãn "Dụng hào" cho hào n=8', (tester) async { /* ... */ });
  });
  ```
  Import `package:material_ui/material_ui.dart` (KHÔNG `flutter/material.dart`).

- [ ] **Step 3: Run FAIL** → FAIL (chưa có TabBar).

- [ ] **Step 4: Implement 5 widget con** — dùng `DefaultTabController` (length 4) + `TabBar` + `TabBarView` từ `package:material_ui/material_ui.dart`.
  - `NgttTangBlock`: `Column` → mỗi `NgttTang` có 1 `Text(tang.ten, style: titleSmall)` +
    các `Text(doan, style: bodyMedium)`. Bỏ qua tầng có `doan` rỗng.
  - `NgttTabLoiHao`: với mỗi hào trong `ngtt.hao` → `ExpansionTile`:
    - title = `Row` gồm nhãn (`h.n <= 6 ? 'Hào ${h.n}' : 'Dụng hào'`) + `HaoGlyph(yang: que.binary[h.n - 1] == '1', dong: h.n == haoDong)`.
      **Chỉ vẽ `HaoGlyph` khi `h.n` trong 1..6** — dụng hào không thuộc 6 hào của quẻ (Review Focus #5).
    - children = lời hào `h.dichNghia` + `h.tuongHao.dichNghia` (nếu khác rỗng) +
      `NgttTangBlock(tangs: h.nghia)` + `NgttTangBlock(tangs: h.tuongHao.prose)`.
  - Mọi màu qua `Theme.of(context)`; hào động dùng `theme.colorScheme.primary`.
  - `QueChiTietPage`: `body` → `DefaultTabController(length: 4, child: Column(children: [TabBar(tabs: [...]), Expanded(child: TabBarView(children: [...]))]))`.
    - Tab "Lời hào" cần `que` (khung) + `ngtt` (nội dung) + `haoDong` (null ở màn chi tiết).
    - `QueChiTietPage` phải load `NgttQue` **bất đồng bộ** → chuyển `StatelessWidget` → `StatefulWidget` với `FutureBuilder<NgttQue?>`; khi chưa xong → hiện `CircularProgressIndicator` trong body, tab bar vẫn hiện.
    - Giữ nguyên phần sơ đồ hào + `DisclaimerBanner` hiện có **ở phía trên TabBar** để sơ đồ luôn thấy.

- [ ] **Step 5: Run PASS** → PASS.

- [ ] **Step 6: Commit** — `feat(kd): màn chi tiết quẻ — 4 tab nội dung Ngô Tất Tố`.

---

### Task 4: Tab "Lời hào" ở màn kết quả + cập nhật credits

**Files:**
- Modify: `lib/kinhdich/pages/ket_qua_page.dart` (303 dòng)
- Modify: `lib/core/data_credits/data_credits_page.dart` — thêm nguồn Ngô Tất Tố (6 → 7 mục)
- Modify: `test/core/data_credits_test.dart` — số mục 6 → 7
- Test: `test/kinhdich/ngtt_ket_qua_test.dart`

**Interfaces:**
- Consumes: `NgttLoader.load(kingWen)` (Task 2), `NgttTabLoiHao` (Task 3).
- Produces: ở `KetQuaPage`, ngay **dưới** sơ đồ hào (sau dòng 102), thêm 2 khối:
  - `ExpansionTile` tên **"Lời hào quẻ gốc"** → `NgttTabLoiHao(ngtt: ngttGoc, que: goc, haoDong: ketQua.haoDong)`
  - `ExpansionTile` tên **"Lời hào quẻ biến"** → `NgttTabLoiHao(ngtt: ngttBien, que: bien, haoDong: null)`
  - Đóng mặc định để trang không quá dài.

- [ ] **Step 1: Viết test fail** — `test/kinhdich/ngtt_ket_qua_test.dart`:
  ```dart
  testWidgets('màn kết quả có "Lời hào quẻ gốc" và "Lời hào quẻ biến"', (tester) async {
    final all64 = await QueDataLoader.loadAll();
    final don = all64.firstWhere((q) => q.kingWen == 33);
    final kq = KetQuaGieo(
      queGoc: don,
      queBien: QueBienResolver.resolve(don, 5, all64),
      haoDong: 5,
      thoiDiem: DateTime(2025, 1, 28, 23, 30),
      cheDo: 'maiHoa',
    );
    await tester.pumpWidget(MaterialApp(home: KetQuaPage(ketQua: kq)));
    await tester.pumpAndSettle();
    expect(find.text('Lời hào quẻ gốc'), findsOneWidget);
    expect(find.text('Lời hào quẻ biến'), findsOneWidget);
  });
  ```
  + test mở expansion "Lời hào quẻ gốc" → đúng **1** `HaoGlyph` có `dong == true` (hào 5 động).

- [ ] **Step 2: Run FAIL** → FAIL.

- [ ] **Step 3: Implement ở `KetQuaPage`** — `KetQuaPage` đã là `ConsumerStatefulWidget` → dùng `FutureBuilder` cho 2 lần load (`goc` + `bien`). Vị trí: ngay dưới `Row` sơ đồ hào (dòng 90–102), **trước** khối "Tượng".

- [ ] **Step 4: Thêm nguồn Ngô Tất Tố vào credits** — `data_credits_page.dart`: thêm `DataCredit` thứ 7:
  ```dart
  DataCredit(
    ten: 'Kinh Dịch — Ngô Tất Tố (bản dịch giải)',
    license: 'Public domain (tác giả 1893–1954)',
    dungCho: 'Lời quẻ, lời hào, tượng hào, thoán truyện, văn ngôn và các tầng '
        'giải nghĩa cho 64 quẻ.',
    url: 'https://vi.wikisource.org/wiki/Kinh_Dịch',
  ),
  ```
  Cập nhật comment "đúng 6 mục" → "đúng 7 mục" và docstring tương ứng.

- [ ] **Step 5: Sửa `test/core/data_credits_test.dart`** — `expect(credit.length, 6)` → `7`; thêm assert:
  ```dart
  expect(credit.firstWhere((c) => c.ten.contains('Ngô Tất Tố')).license,
      contains('Public domain'));
  ```

- [ ] **Step 6: Run PASS** → PASS.

- [ ] **Step 7: Commit** — `feat(kd): lời hào ở màn kết quả + credit nguồn Ngô Tất Tố`.

---

### Task 5: Dọn file cũ + test hồi quy + smoke máy thật

**Files:**
- Delete: `translations/hao_386_vi.json` (194 hào văn phong phiên trước)
- Delete: `translations/hao_dich_xu_dien.md` (nhật ký dịch cũ)
- Test: toàn bộ `test/`

**Interfaces:**
- Consumes: Task 1–4.

- [ ] **Step 1: Kiểm tra `test/kinhdich/que_data_test.dart:47`** — assert `expect(q.hao, isEmpty)` vẫn **đúng** vì `Que.hao` (khung 64 quẻ) vẫn rỗng; nội dung Ngô Tất Tố nằm ở `NgttQue` riêng. **KHÔNG sửa assert** — chỉ thêm comment giải thích 2 model tách biệt.

- [ ] **Step 2: Xoá 2 file dịch cũ** — Run: `git rm translations/hao_386_vi.json translations/hao_dich_xu_dien.md`
  (chủ nhân đã chốt bỏ tầng trung gian; 194 hào này thay bằng bản Ngô Tất Tố).

- [ ] **Step 3: Chạy toàn suite** — Run: `flutter test`
  Expected: **tất cả PASS**. Baseline đo được 2026-12-02: `All tests passed!`
  (83 test, chạy lại cùng ngày). Sau Task 2 (+5 test) → 88; sau Task 3 (+4) → 92;
  sau Task 4 (+2) → 94.

- [ ] **Step 4: Chạy analyze** — Run: `flutter analyze`
  Expected: `No issues found!`.

- [ ] **Step 5: Smoke test trên máy thật** — build debug APK, cài, mở 1 quẻ có hào động → xác nhận 4 tab hiện đúng, mở accordion hào động thấy tô màu, tab "Giải nghĩa" hiện các tầng. (Máy thật: realme 8 Pro, serial `1a79dec0`; nếu `adb devices` rỗng → `adb kill-server` + `adb start-server` rồi thử lại. Emulator dự phòng: AVD `photnotes_avd`.)

- [ ] **Step 6: Cập nhật ghi chú bàn giao** — sửa `C:\Users\Admin\.zcode\cli\memories\projects\app-tinh-que-dbb352f8ab8c03ea\memory\app-tinh-que-phase2a-handoff.md`: ghi trạng thái Phase 2B xong, số liệu thật đo được, cách sinh lại asset.

- [ ] **Step 7: Commit** — `chore(kd): phase 2B — dọn file dịch cũ, test + smoke pass`.

---

## Ghi chú cho người thực hiện (không hỏi lại)

- Tên class/hàm phụ trừ `NgttQue`, `NgttHao`, `NgttTang`, `NgttMuc`, `NgttLoader`, `NgttTabLoiQue`, `NgttTabLoiHao`, `NgttTabTuong`, `NgttTabGiaiNghia`, `NgttTangBlock` (đã cố định ở trên).
- Bố cục chi tiết trong từng tab (thứ tự khối, khoảng cách, có gập mục nào không).
- Có dùng `Card` bọc mỗi hào hay không.
- Màu nhấn cho hào động (dùng `colorScheme.primary` là đúng theo spec).
- Cách hiển thị tầng không chuẩn (commentator) — hiện cùng kiểu với tầng chuẩn, chỉ khác tiêu đề.
