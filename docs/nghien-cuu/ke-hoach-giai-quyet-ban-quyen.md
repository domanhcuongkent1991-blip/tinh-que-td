# Kế hoạch giải quyết bản quyền — app Tinh Quẻ

> Ngày lập: 12/12/2026. Chỉ nghiên cứu + lập kế hoạch, KHÔNG sửa code/dữ liệu,
> không push GitHub, không liên hệ ai bên ngoài.
>
> Căn cứ: `giai-quyet-ban-quyen.md` (phương án chính "Phát hành miễn phí, sạch P0,
> giữ nguyên dữ liệu") và các tài liệu trong `docs/nghien-cuu/`.
>
> **Đây không phải tư vấn pháp lý.** Trước khi phát hành công khai vẫn cần luật sư
> sở hữu trí tuệ rà lại, nhất là các mục ghi **[CẦN LUẬT SƯ]**.
>
> Nhãn độ tin cậy: **[ĐÃ XÁC MINH]** — kiểm trực tiếp trên đĩa/nguồn công khai ngày
> 12/12/2026; **[TỔNG HỢP]** — suy từ điều khoản giấy phép công khai; **[CHƯA XÁC MINH]**
> — cần chủ nhân hoặc bên liên quan xác nhận.

## 0. Nguyên tắc và thứ tự làm việc

1. **Cổng quyết định trước khi động tay (Q1):** chủ nhân xác nhận lại hướng phi
   thương mại cho đợt phát hành này. Mọi việc P0 dưới đây đều giả định hướng này.
   Nếu đổi hướng sang thương mại thì dừng kế hoạch này, chuyển sang lộ trình
   thương mại ở `giai-quyet-ban-quyen.md` §4 (20–30 buổi + phí xin phép).
2. **Thứ tự đề xuất (theo phụ thuộc, không theo số thứ tự P0):**
   - **Bước 0 — Q3 trước mọi việc liên quan `giaiThuong`:** chọn đổi nền Legge
     (phương án A, §4.2) hay ẩn khỏi bản phát hành (phương án B, §4.3). Lựa chọn này
     quyết định nội dung §3 (script build) và §4 (gỡ khỏi git).
   - **Bước 1 — Dọn "cửa sau" trước (§3 + §4.1):** gỡ file phái sinh khỏi git
     công khai và dọn script build, trước khi làm các việc ghi công. Lý do: chừng
     nào file còn nằm công khai thì mọi việc khác đều chưa đủ điều kiện phát hành.
   - **Bước 2 — Ghi công đúng (§1, §5, §8):** sửa Credits, README/NOTICE, trang
     giấy phép thư viện. Rẻ nhất, giá trị cao nhất.
   - **Bước 3 — Đổi tên RWS (§2):** đổi `ten` hiển thị, giữ nguyên `id`.
   - **Bước 4 — Hồ sơ nguồn gốc (§6, §7):** cần câu trả lời của chủ nhân (§6) và
     công rà 78 file (§7). Đây là việc dài nhất trong P0 — bắt đầu sớm, làm song
     song với các bước trên.
   - **Bước 5 — Phát hành rút gọn nếu cần (§9):** chỉ dùng khi tới hạn phát hành
     mà §6 hoặc §4 chưa xong.
3. **Quy tắc an toàn trong lúc làm:** mỗi việc xong phải chạy `flutter analyze`
   (0 issue) + `flutter test` hẹp cho vùng chạm tới; không build APK giữa chừng,
   chỉ build một bản cuối sau khi tích hợp hết (theo quy trình nhanh). Không tự
   ghi thay thông tin chỉ chủ nhân mới biết (§6). Không tải dữ liệu bản quyền lên
   kho công khai ở bất kỳ bước nào.

---

## 1. Sửa màn Credits cho khớp thực tế (P0-2, ~0,5 buổi)

### 1.1. File chạm tới

| File | Thay đổi |
|---|---|
| `lib/core/data_credits/data_credits_page.dart` | Sửa 3 mục cũ + thêm 4 mục mới (9 → 13 mục). |
| `test/core/data_credits_test.dart` (dòng 137) | Đổi kỳ vọng `credit.length` từ 9 → 13; thêm kỳ vọng: không mục nào ghi "nền đối chiếu" cho ziwei-knowledge; mục RWS có `license` chứa "Public domain"; mục 2 bộ Việt có `license` chứa "Tự thiết kế" (tạm, cho tới khi có hồ sơ §6). |
| `data_sources/CREDITS.md` (tạo mới, ngoài git) | Hồ sơ chi tiết từng nguồn — xem §1.3. File này hiện **không tồn tại** (comment trong code nhắc tới nhưng thư mục `data_sources/` chỉ còn `kinh_dich_ngo_tat_to.md`). |

### 1.2. Nội dung ghi công chuẩn từng mục

**Sửa 3 mục cũ:**

**Mục 1 — Nhat Nguyệt (CC BY 4.0), dùng cho bảng 64 quẻ/lịch âm:**
- `ten`: `Nhat Nguyệt — dữ liệu Kinh Dịch và âm lịch (nhatnguyet.org)` (giữ nhận diện, bỏ chữ "HuggingFace" ở tên vì nguồn chính là nhatnguyet.org).
- `license`: `CC BY 4.0` (không đổi).
- `dungCho`: giữ nguyên.
- `url`: `https://huggingface.co/datasets/nhatnguyet/nhatnguyet` — trỏ đúng dataset thay vì URL chung `https://huggingface.co/datasets/nhatnguyet` như hiện tại. **[CHƯA XÁC MINH]** — cần mở trang kiểm tra tên dataset chính xác trước khi sửa (không đoán tên dataset).

**Mục 6 — nhatnguyet/ziwei-knowledge (mục ghi SAI mức độ dùng — sửa bắt buộc):**
- `ten`: `nhatnguyet/ziwei-knowledge (Hugging Face)`.
- `license`: `CC BY-NC 4.0 (phi thương mại — chỉ dùng trong app miễn phí)`.
- `dungCho` (mới, thay hẳn câu cũ "nền đối chiếu khi viết TuViEngine"):
  > "Diễn giải chính tinh Tử Vi — 2.016 mục (14 sao × 12 chi × 12 cung), lấy nguyên văn từ dataset. App phát hành miễn phí, không thu tiền, không quảng cáo, tuân thủ điều kiện phi thương mại."
- `url`: URL đúng dataset ziwei-knowledge trên Hugging Face (trỏ đúng dataset, không dùng URL chung). **[CHƯA XÁC MINH]** tên dataset chính xác — kiểm tra trước khi sửa.
- Credit line chuẩn theo CC BY-NC 4.0 (ghi trong `data_sources/CREDITS.md`, xem §1.3): `Data: Nhat Nguyet (nhatnguyet.org), CC BY-NC 4.0, https://creativecommons.org/licenses/by-nc/4.0/`.

**Mục 7 — nhatnguyet 0.4.0 (Python package):**
- `ten`, `license` giữ nguyên.
- `url`: trỏ đúng package/dataset (hiện đang dùng URL chung `https://huggingface.co/datasets/nhatnguyet`) — kiểm tra và sửa cùng lúc với mục 1 và 6.

**Thêm 4 mục mới:**

**Mục 10 — Bộ bài Waite–Smith 1910:**
- `ten`: `Bộ bài Waite–Smith 1910 (Pamela Colman Smith)`.
- `license`: `Public domain (ảnh gốc 1909–1910; tên "Rider-Waite" là nhãn hiệu của U.S. Games Systems, app không dùng tên đó)`.
- `dungCho`: `Ảnh 78 lá Tarot + mặt lưng Grimaud 1898 trong bộ mặc định. Ảnh là scan bản in Pam-A khoảng 1910, nguồn Wikimedia Commons.`
- `url`: `https://commons.wikimedia.org/wiki/Category:Rider-Waite_tarot_deck`.

**Mục 11 — Bộ Sơ Khai:**
- `ten`: `Bộ bài Sơ Khai (tự thiết kế)`.
- `license`: `Tự thiết kế — đang chờ hồ sơ nguồn gốc (xem §6)`.
- `dungCho`: `Ảnh 78 lá + mặt lưng + nghĩa lá tự viết trong bộ bài Việt Sơ Khai.`
- `url`: để trống hoặc ghi `Hồ sơ nguồn gốc: docs/nghien-cuu/ho-so-bo-bai-viet.md` (file tạo ở §6).

**Mục 12 — Bộ Hàng Trống Thăng Long:** như mục 11, đổi tên bộ.

**Mục 13 — Nghĩa Tarot chung + diễn giải tự viết:**
- `ten`: `Nghĩa Tarot 78 lá + diễn giải Tử Vi phụ tinh + diễn giải Kỳ Môn (tự viết)`.
- `license`: `Tự viết (dự án Tinh Quẻ)`.
- `dungCho`: `Nghĩa 78 lá Tarot mặc định (assets/data/tarot/laconthe_78_vi.json); diễn giải 93 mục sao phụ Tử Vi; diễn giải 40 mục + 2 cách cục Kỳ Môn.`
- `url`: để trống.

**Không đổi:** mục opencosmos-ai/iching (CC0), vnlunar (BSD-3-Clause), Cormorant +
Inter (OFL 1.1), Ngô Tất Tố (Public domain — nên thêm vào `dungCho`: "Quyền nhân
thân: ghi tên tác giả Ngô Tất Tố"), ziwei_core + ephemeris_lite (MPL-2.0), Kỳ Môn
(tự viết; đối chiếu MIT).

### 1.3. Tạo lại `data_sources/CREDITS.md` (ngoài git)

File này là hồ sơ chi tiết mà màn Credits trong app chỉ tóm tắt. Mẫu cấu trúc:

```markdown
# Hồ sơ nguồn dữ liệu — Tinh Quẻ (ngoài git, chỉ trên máy)
Ngày cập nhật: ...
## 1. <Tên nguồn>
- Dùng cho: ...
- File trong repo: ...
- Giấy phép: ... (kèm link văn bản giấy phép)
- Credit line chuẩn: ...
- Ngày lấy / phiên bản dataset: ...
- Ghi chú: ...
## 2. ...
## Tài sản KHÔNG dùng khi phát hành
- Bộ Thái Dương: đã gỡ khỏi repo commit c5f70e2 (09/12/2026), không khôi phục.
- translations/dich_xu_dien.md: trích nguyên văn Wilhelm–Baynes, đã .gitignore, không đóng gói.
```

Mỗi nguồn trong §1.2 phải có một mục tương ứng ở đây, kèm ngày lấy/phiên bản dataset
(vd: ziwei-knowledge kiểm định 08/12/2026). Đây cũng là nơi ghi hồ sơ kiểm định
"đã tải sau mốc đổi giấy phép 20/11/2026" cho R1.

### 1.4. Kiểm chứng sau khi sửa

- Mở màn "Nguồn dữ liệu" trong app, đếm đủ 13 mục, đọc từng mục thấy khớp thực tế.
- `flutter test test/core/data_credits_test.dart` đạt (đã đổi kỳ vọng 9 → 13).
- Grep `lib/` không còn chuỗi "nền đối chiếu" cho ziwei-knowledge.

---

## 2. Đổi tên bộ RWS thành "Waite–Smith 1910" (P0-3, ~0,5 buổi)

### 2.1. Nguyên tắc: chỉ đổi tên hiển thị, giữ nguyên định danh kỹ thuật

- **Giữ nguyên `id: "rws_1910"`** trong manifest, thư mục `assets/tarot/decks/rws_1910/`,
  hằng `kDeckMacDinh = 'rws_1910'`, key SharedPreferences `tarot_deck_id`, và mọi
  đường dẫn file. Đổi `id` sẽ vỡ lựa chọn đã lưu của người dùng + lịch sử (lịch sử
  lưu cả `deckId` và `deckTen` — xem §2.3).
- **Chỉ đổi chuỗi hiển thị `ten`:** `"Rider–Waite 1910"` → `"Waite–Smith 1910"`.
  Dấu gạch nối trong tên mới dùng en dash `–` như tên cũ để đồng nhất hiển thị.
- **Không đổi tên lá bài** (tên lá là tên gọi chung, không phải nhãn hiệu).

### 2.2. Danh sách đầy đủ chỗ cần đổi (đã rà ngày 12/12/2026)

| # | File | Chỗ đổi |
|---|---|---|
| 1 | `assets/tarot/decks/rws_1910/manifest.json` | `"ten": "Rider–Waite 1910"` → `"Waite–Smith 1910"`; `"tieuLe"` bỏ cụm "RWS Tarot 1910" → "Waite–Smith 1910 — 78 lá public domain (Pamela Colman Smith). Mặt lưng: Tarot nouveau Grimaud 1898." |
| 2 | `assets/tarot/decks/so_khai/manifest.json` | `tieuLe` có cụm "độc lập với bộ Rider–Waite" → "độc lập với bộ Waite–Smith". |
| 3 | `assets/tarot/decks/hang_trong_thang_long/manifest.json` | Như #2. |
| 4 | `test/tarot/deck_picker_page_test.dart` | 4 chỗ: dòng 101, 238, 247, 283 (`find.text('Rider–Waite 1910')` → `'Waite–Smith 1910'`). |
| 5 | `test/tarot/tarot_deck_repository_test.dart` (dòng 159) | `expect(bundled.ten, 'Rider–Waite 1910')` → `'Waite–Smith 1910'`. |
| 6 | `test/tarot/tarot_home_page_test.dart` (dòng 65, 69) | Tên test + `find.text('Rider–Waite 1910')` → `'Waite–Smith 1910'`. |
| 7 | `README.md` | Dòng Tarot: "bộ bài RWS 1910 (public domain)" → "bộ bài Waite–Smith 1910 (ảnh public domain, Pamela Colman Smith)". |
| 8 | `docs/nghien-cuu/tarot.md`, `de-xuat-cai-tien.md`, `van-de-test-dot-2.md` | Đổi tên trong tài liệu nghiên cứu (không ảnh hưởng app, làm cùng lượt cho đồng nhất; ghi chú "tên cũ Rider–Waite" ở lần nhắc đầu để khỏi mất dấu vết tra cứu). |
| 9 | `docs/superpowers/specs/2026-11-29-app-tinh-que-design.md`, `2026-12-02-tarot-deck-spec.md` | Spec đã duyệt — **không tự sửa spec**; ghi chú đính chính vào `docs/nghien-cuu/` và để chủ nhân quyết có cập nhật spec không (theo tiền lệ: spec là tài liệu đã duyệt, chuẩn cao nhất). |
| 10 | Màn Credits (§1.2 mục 10) | Ghi tên mới ngay từ đầu (không ghi tên cũ trong app). |

**Không đổi:** `lib/tarot/model/tarot_card.dart` (chỉ có `id` + comment ví dụ
`rws_1910` — giữ nguyên), `lib/tarot/data/tarot_deck_repository.dart` (đọc `ten`
từ manifest nên tự đổi theo), `lib/tarot/pages/deck_picker_page.dart`,
`tarot_home_page.dart`, `tarot_controller.dart` (hiển thị `deck.ten` từ manifest
nên tự đổi theo).

### 2.3. Lịch sử cũ — không cần migration

- Lịch sử Tarot lưu snapshot `deckTen` tại thời điểm rút bài
  (`lib/tarot/tarot_controller.dart:204-209`, hiển thị ở
  `tarot_history_detail_page.dart:39` và `history_page.dart:477`). Các lượt rút cũ
  sẽ vẫn hiện "Rider–Waite 1910" — đây là dữ kiện lịch sử đúng tại thời điểm đó,
  **không sửa dữ liệu lịch sử**. Các lượt rút mới sẽ hiện tên mới. Ghi chú điều này
  trong file hồ sơ §6/§7 để khỏi ai tưởng là sót.
- Lựa chọn bộ đã lưu (`tarot_deck_id = 'rws_1910'`) không đổi nên không mất lựa chọn.

### 2.4. Kiểm chứng sau khi đổi

- `grep -rn "Rider" lib/ test/ assets/tarot/decks/*/manifest.json README.md` chỉ
  còn 0 kết quả, ngoại trừ: (a) ghi chú lịch sử trong docs ("tên cũ Rider–Waite"),
  (b) mục Credits giải thích nhãn hiệu (câu "tên Rider-Waite là nhãn hiệu..." —
  đây là ghi chú pháp lý, giữ lại có chủ đích), (c) tên file ảnh `cards/*.webp`
  không chứa "Rider".
- `flutter test test/tarot/` toàn bộ đạt.
- Mở app: trang chọn bộ + trang chính Tarot hiện "Waite–Smith 1910".

---

## 3. Dọn script build Kinh Dịch (P0-4, ~0,5–1 buổi)

### 3.1. File chạm tới

`tools/build_kinh_dich_data.py` — hiện đọc 3 nguồn: nhatnguyet (CC BY 4.0, được
phép), Wilhelm (`data_sources/iching_wilhelm_translation.js`, bản cá nhân, **file
hiện không còn trong `data_sources/`**), tinix (`data_sources/interpretations.js`,
không LICENSE, **file hiện không còn**).

### 3.2. Đoạn cần bỏ (theo thứ tự trong file)

| Đoạn | Hành động |
|---|---|
| Dòng đầu file (comment nguồn) | Sửa thành: `# Nguồn: nhatnguyet (CC BY 4.0) + Hán văn Zhōuyì CC0 (opencosmos-ai/iching). KHÔNG dùng Wilhelm/tinix.` |
| Khối Wilhelm (`raw = open(f'{DS}/iching_wilhelm_translation.js'...)`, `wil = json.loads...`, `assert len(wil) == 64`) | **Xóa hẳn.** Mọi chỗ dùng biến `wil` trong phần ghép (tra cứu judgment tiếng Anh để đối chiếu) cũng xóa theo. |
| Khối tinix qua node (`node_script`, `subprocess.run(['node', ...])`, biến `interp`) | **Xóa hẳn**, kèm hàm `build_luan_giai(v)` (chỉ dùng để ghép nội dung tinix). |
| Phần ghép `luanGiai` trong vòng lặp sinh asset | Đổi thành: `luanGiai` luôn là placeholder có chủ đích `"(Chưa có đoạn luận giải…)"` — **hoặc** chỉ nhận nội dung tự viết từ một file nguồn riêng được phép (quyết sau, không làm trong P0). Ghi rõ trong comment tại chỗ: "luanGiai để trống có chủ đích — nguồn tinix đã gỡ, xem giai-quyet-ban-quyen.md R4". |
| Khối overlay `TRANS_VI` (`translations/que_64_giai_thuong_vi.json`) | **Giữ nguyên tạm thời**, nhưng phụ thuộc Q3 (§4): nếu chọn phương án A (đổi nền Legge) thì đổi thành file dịch mới; nếu chọn phương án B (ẩn) thì xóa khối overlay và để `giaiThuong` rỗng. Không để script đọc file phái sinh Baynes sau khi đã gỡ khỏi git. |
| `OUT_MAP` (`lib/kinhdich/data/king_wen_map.dart`) | Giữ nguyên — sinh từ nhatnguyet, không dính Wilhelm/tinix. |

### 3.3. Kiểm chứng sinh lại asset (bắt buộc, làm trong môi trường kiểm thử)

1. Sao lưu `assets/data/kinh_dich/que_64_vi.json` hiện tại ra ngoài repo trước khi chạy.
2. Chạy `python -I tools/build_kinh_dich_data.py` với `data_sources/` đầy đủ (nhatnguyet CSV + Hán văn CC0). Script phải chạy xong **không lỗi**, không gọi `node`, không đọc file đã xóa.
3. Đối chiếu asset sinh lại với bản sao lưu:
   - Đủ 64 quẻ, mỗi quẻ đủ 6 hào (Ngô Tất Tố 386 mục hào là script riêng `build_ngtt_data.py`, không chạm trong việc này).
   - `giaiThuong`: đủ 64/64 không rỗng (nếu Q3a) hoặc rỗng có chủ đích 64/64 (nếu Q3b).
   - `luanGiai`: placeholder 64/64; `hao` rỗng 64/64 (đúng trạng thái hiện tại).
   - Không còn chuỗi tiếng Anh Baynes nào sót (chạy `flutter test test/kinhdich/que_data_vi_test.dart` — test này ghim đúng điều đó).
4. Chạy `flutter test test/kinhdich/que_data_test.dart` (ghim `giaiThuong` không rỗng — sẽ phải sửa kỳ vọng nếu Q3b) và `test/core/ai_luan_giai_test.dart`.
5. **Kiểm chứng âm tính (chống tái phát):** đổi tên tạm 2 file nguồn cũ nếu ai đó khôi phục (`iching_wilhelm_translation.js`, `interpretations.js`) rồi chạy lại script — script phải **không đọc** chúng (không có đường dẫn tới chúng trong code nữa). Grep `tools/` không còn chuỗi `wilhelm`, `tinix`, `interpretations.js`, `iching_wilhelm` (trừ ghi chú lịch sử trong docs).

---

## 4. Gỡ `giaiThuong` khỏi git công khai + xử lý nội dung

### 4.1. Gỡ khỏi lịch sử git (P0-5, ~0,5 buổi) — làm TRƯỚC khi force-push bất kỳ thứ gì khác

**Hiện trạng đã xác minh:** file `translations/que_64_giai_thuong_vi.json` (11.015
byte, 65 key gồm `_comment` ghi rõ nguồn Wilhelm–Baynes) chỉ xuất hiện trong **1
commit duy nhất `5dff191`** ("feat(kd): dịch tiếng Việt giaiThuong 64 quẻ (Task 11)"),
có mặt ở cả 2 nhánh `main` và `master` (cùng blob `25798966...`). Remote chỉ có
`origin/main`. `.gitignore` hiện **không** liệt kê file này (comment trong
`.gitignore` còn ghi sai là file "ĐƯỢC commit — không phải bản quyền Baynes").

**Các bước (theo thứ tự, không đảo):**

1. **Sao lưu file ra ngoài repo trước** (giữ 1 bản trên máy để đối chiếu khi dịch lại
   theo phương án A — lưu ngoài git, không đưa vào repo).
2. **Chọn công cụ viết lại lịch sử:**
   - **Ưu tiên: `git filter-repo`** (công cụ chính thức Git khuyến nghị thay
     `filter-branch`). Lệnh: `git filter-repo --path translations/que_64_giai_thuong_vi.json --invert-paths --force`.
     **Chưa cài trên máy** (`git filter-repo` báo không có lệnh) — cài bằng
     `pip install git-filter-repo` (cần mạng qua proxy, làm 1 lượt).
   - **Dự phòng: BFG Repo-Cleaner** (cần Java: `java -jar bfg.jar --delete-files que_64_giai_thuong_vi.json`). BFG cũng chưa có trên máy.
   - Không dùng `git filter-branch` (chậm, dễ lỗi, Git đã gắn cờ không khuyến nghị).
3. **Chạy viết lại trên bản sao repo trước:** clone repo ra thư mục tạm, chạy
   filter-repo ở đó, kiểm tra `git log --all -- translations/que_64_giai_thuong_vi.json`
   ra 0 commit và `git rev-list --objects --all | grep 25798966` ra 0 kết quả, rồi
   mới làm trên repo chính.
4. **Thêm file vào `.gitignore`** (dòng `translations/que_64_giai_thuong_vi.json`)
   và **sửa comment sai** trong `.gitignore` (đoạn ghi file "ĐƯỢC commit" — xóa câu
   đó, ghi rõ file là phái sinh Baynes, không commit).
5. **Force-push cả 2 nhánh** (`main` và `master`) sau khi chủ nhân duyệt
   (force-push viết lại lịch sử công khai — cần chủ nhân biết trước vì mọi bản
   clone cũ đều phải clone lại; đây là điểm cần báo trước, không tự force-push lén).
6. **Kiểm chứng sau force-push:** clone mới từ GitHub, `git log --all -- <file>`
   ra 0; file không còn trong cây; `git fsck` không còn blob cũ trong clone mới.
7. **Giới hạn phải nói rõ với chủ nhân:** viết lại lịch sử + force-push chỉ xóa
   file khỏi các nhánh hiện tại; bản sao đã fork/clone trước đó, cache GitHub, và
   blob cũ còn truy cập được bằng SHA trực tiếp vẫn có thể tồn tại một thời gian.
   Nếu cần xóa triệt để khỏi cache GitHub thì phải nhờ GitHub Support gỡ — đội
   không tự liên hệ thay chủ nhân. **Gỡ khỏi git không làm nội dung thành hợp pháp**
   — vẫn phải làm §4.2 hoặc §4.3 trước khi đóng gói vào APK phát hành.

### 4.2. Phương án A — Đổi nền sang Legge 1899 / Hán văn CC0 rồi dịch lại (2–4 buổi)

**Nguồn nền (public domain, đã tra ngày 12/12/2026):**
- James Legge, *The Yî King*, Sacred Books of the East vol. XVI, ấn bản 2 (1899),
  Oxford: Clarendon Press — bản dịch tiếng Anh đầy đủ 64 quẻ + hào, public domain
  (Legge mất 1897). Bản đọc online: sacred-texts.com (`sacred-texts.com/ich/yijing.htm`)
  và bản scan Internet Archive (`archive.org/details/ichingOOjame`).
- Hán văn Chu Dịch (Zhōuyì) — dataset opencosmos-ai/iching, CC0, đã có trong
  Credits. Dùng làm nền đối chiếu chính (tránh lệ thuộc hoàn toàn vào bản dịch
  tiếng Anh của Legge).

**Quy trình dịch (không "rửa" bản Baynes):**
1. Tải Legge 1899 + Hán văn Zhōuyì CC0, lưu vào `data_sources/` (ngoài git).
2. **Chủ nhân duyệt mẫu trước:** dịch thử 3–5 quẻ (đề xuất: quẻ 1 Càn, 2 Khôn,
   29 Khảm, 30 Ly, 64 Vị Tế — phủ cả quẻ thuần và quẻ khó) rồi dừng chờ duyệt mẫu.
   Mẫu duyệt gồm: Hán văn gốc + Legge tiếng Anh + bản dịch Việt mới + ghi chú chỗ
   nào khác bản Baynes cũ.
3. Dịch hết 64 mục thoán từ (chỉ thoán từ — phần hào hiện `hao` rỗng nên không
   dịch hào trong đợt này). Mỗi mục 2–4 câu, giọng văn nhất quán với 64 mục cũ về
   độ dài (để UI không vỡ), nhưng **câu chữ phải viết mới từ Legge/Hán văn, không
   đổi vài chữ từ bản Baynes cũ** — đổi chữ mà vẫn bám cấu trúc/cách diễn đạt của
   bản còn quyền thì vẫn là phái sinh.
4. Lưu bản dịch mới vào file mới (vd `translations/que_64_giai_thuong_legge_vi.json`),
   kèm `_comment` ghi rõ nguồn Legge 1899 + Hán văn CC0, ngày dịch, người duyệt mẫu.
   Script build (§3) đổi `TRANS_VI` sang file mới.
5. **Kiểm chứng:** đối chiếu ngược từng mục với Hán văn (người duyệt đọc Hán văn
   hoặc dùng bản Legge); chạy `flutter test test/kinhdich/que_data_vi_test.dart`
   (không còn câu tiếng Anh) + `que_data_test.dart` (`giaiThuong` không rỗng 64/64);
   so sánh độ dài từng mục với bản cũ để UI không tràn (mục nào dài hơn 30% thì
   biên tập ngắn lại).
6. Sau khi bản Legge xong và kiểm chứng đạt, file Baynes cũ (bản sao lưu ngoài repo
   ở §4.1 bước 1) được **xóa hẳn** — ghi rõ ngày xóa vào hồ sơ để không ai khôi phục.

**Ước tính:** 2–4 buổi (dịch 64 mục ~1,5–2 buổi + đối chiếu/duyệt mẫu 0,5–1 buổi +
tích hợp script + test 0,5 buổi). Không tốn tiền.

### 4.3. Phương án B — Ẩn khỏi bản phát hành, làm sau (0,5 buổi)

**Chỗ phải ẩn (đã rà):**

| # | File | Hành động |
|---|---|---|
| 1 | `lib/kinhdich/pages/widgets/ngtt_tab_giai_nghia.dart` (dòng ~36–45) | Ẩn khối `Text('Ý nghĩa quẻ (bản Việt tạm)')` + `Text(que!.giaiThuong, ...)` — chỉ hiện khi có cờ `coGiaiThuong` (mặc định tắt trong bản phát hành). Giữ lại khối "Giải nghĩa Ngô Tất Tố" (sạch). |
| 2 | `lib/core/ai/ai_luan_giai.dart` (`mucHienThi`, dòng ~118) | Không đưa `giaiThuong` vào danh sách mục hiển thị của AI khi cờ tắt — **quan trọng:** AI luận giải hiện đang nhận `giaiThuong` làm ngữ cảnh; chỉ ẩn UI mà vẫn gửi cho AI thì dữ liệu phái sinh vẫn được dùng. |
| 3 | `lib/core/ai/prompts.dart` (dòng 25) | Schema mô tả trường `"giaiThuong"` — cập nhật theo cờ (hoặc bỏ trường khỏi schema khi tắt). |
| 4 | `lib/kinhdich/model/que.dart` (dòng 20, 32, 48) | `giaiThuong` đang là trường bắt buộc (`required`, `as String`) — đổi thành nullable/không bắt buộc hoặc cho phép rỗng, để asset không có trường này vẫn parse được. |
| 5 | `test/kinhdich/que_data_test.dart` (dòng 55) | Kỳ vọng `q.giaiThuong isNotEmpty` — sửa thành kỳ vọng theo cờ (bản phát hành: rỗng; bản cá nhân: không rỗng). |
| 6 | `test/kinhdich/que_data_vi_test.dart` | Test ghim "đã dịch tiếng Việt" — tạm bỏ qua (skip có lý do) hoặc sửa thành kiểm tra "không có text Baynes" khi cờ bật. |
| 7 | `test/core/ai_luan_giai_test.dart`, `test/kinhdich/ket_qua_page_test.dart`, `test/core/dot2_thu_nho_test.dart` | Các test dùng `giaiThuong` giả ("Trời vững mạnh.") — giữ nguyên được vì đó là dữ liệu giả trong test, không phải nội dung Baynes. |

**Ảnh hưởng:** tab "Giải nghĩa" của quẻ chỉ còn Ngô Tất Tố + (tạm thời) không có
mục "Ý nghĩa quẻ" — nội dung vẫn đủ dùng vì Ngô Tất Tố đã đủ 386 mục hào. AI luận
giải mất một trường ngữ cảnh (chất lượng có thể giảm nhẹ — ghi rõ trong ghi chú
phát hành). Khi phương án A xong thì bật cờ lại, không cần sửa lại UI.

**So sánh A vs B (để chủ nhân chọn):**

| Tiêu chí | A. Đổi nền Legge | B. Ẩn tạm |
|---|---|---|
| Nội dung giữ được | Đủ 64 mục, sạch hoàn toàn | Mất mục "Ý nghĩa quẻ" trong bản phát hành |
| Công sức | 2–4 buổi | 0,5 buổi |
| Rủi ro chất lượng | Thấp–trung bình (bản dịch mới cần duyệt mẫu) | Thấp (chỉ ẩn) |
| Rủi ro pháp lý sau khi làm | Thấp (nền PD) | Thấp (không dùng nội dung rủi ro) |
| Việc sau này | Không còn việc tồn | Vẫn phải làm A sau (2–4 buổi) nếu muốn có lại mục này |
| Đề xuất | **Chọn A nếu muốn giữ đầy đủ nội dung** | **Chọn B nếu muốn phát hành nhanh** |

---

## 5. Ghi rõ giấy phép từng khối dữ liệu trong README/NOTICE (P0-6, ~0,5 buổi)

### 5.1. File chạm tới

- `README.md` — thêm mục "Giấy phép" ngay sau mục "Tính năng" (người ngoài đọc
  README trước tiên). Hiện README đã có mục "Dữ liệu không nằm trong git" — bổ sung
  bảng giấy phép vào đó và sửa dòng "bộ bài RWS 1910" theo §2.
- `NOTICE.md` — tạo mới ở gốc repo (file này chưa tồn tại). Apache-2.0 khuyến nghị
  NOTICE cho các thông báo ghi công của bên thứ ba.
- `LICENSE` — giữ nguyên Apache-2.0 (chỉ bao phủ code của repo, không bao phủ dữ liệu).

### 5.2. Mẫu nội dung README (mục "Giấy phép")

```markdown
## Giấy phép

- **Mã nguồn** (`lib/`, `test/`, `tools/`): Apache License 2.0 (xem `LICENSE`).
- **Dữ liệu trong `assets/` mỗi khối theo giấy phép riêng** (xem `NOTICE.md`):
  - Diễn giải Tử Vi chính tinh: CC BY-NC 4.0 — chỉ dùng phi thương mại; app này
    phát hành miễn phí, không thu tiền, không quảng cáo.
  - Kinh Dịch Ngô Tất Tố: public domain (tác giả 1893–1954).
  - Ảnh Tarot Waite–Smith 1910: public domain (Pamela Colman Smith, 1909–1910).
  - Bộ Sơ Khai / Hàng Trống Thăng Long: tự thiết kế.
  - Diễn giải Kỳ Môn: tự viết.
  - Phông Cormorant + Inter: SIL Open Font License 1.1.
- **Thư viện phụ thuộc:** xem trang "Giấy phép mã nguồn mở" trong app
  (Cài đặt → Giấy phép mã nguồn mở).
```

### 5.3. Mẫu nội dung NOTICE.md

```markdown
# NOTICE — Tinh Quẻ

Mã nguồn của repo này theo Apache License 2.0. Các khối dữ liệu và tài sản
bên dưới KHÔNG thuộc Apache-2.0 mà theo giấy phép riêng của từng khối:

| Khối | Vị trí | Giấy phép | Ghi công |
|---|---|---|---|
| Diễn giải Tử Vi chính tinh (2.016 mục) | assets/data/tuvi/dien_giai.json (trường `m`) | CC BY-NC 4.0 | Data: Nhat Nguyet (nhatnguyet.org) |
| Diễn giải Tử Vi phụ tinh (93 mục) | cùng file (trường `phu`) | Tự viết (Tinh Quẻ) | — |
| Kinh Dịch Ngô Tất Tố (386 mục hào) | assets/data/kinh_dich/ngtt/ | Public domain | Ngô Tất Tố (1893–1954) |
| Dịch nghĩa thoán từ (giaiThuong) | translations/ | Xem ghi chú: đang đổi nền Legge 1899 (public domain) / tạm ẩn khỏi bản phát hành | — |
| Ảnh Tarot Waite–Smith 1910 | assets/tarot/decks/rws_1910/ | Public domain | Pamela Colman Smith (1878–1951) |
| Bộ Sơ Khai / Hàng Trống Thăng Long | assets/tarot/decks/so_khai/, hang_trong_thang_long/ | Tự thiết kế | Hồ sơ nguồn gốc: docs/nghien-cuu/ho-so-bo-bai-viet.md |
| Nghĩa Tarot 78 lá | assets/data/tarot/laconthe_78_vi.json | Tự viết (Tinh Quẻ) | — |
| Diễn giải Kỳ Môn (40 mục) | assets/data/kymon/ | Tự viết (Tinh Quẻ) | — |
| Phông Cormorant, Inter | assets/fonts/ | SIL OFL 1.1 | Catharsis Fonts; rsms |
| ziwei_core, ephemeris_lite | pub.dev | MPL-2.0 | — |
| vnlunar | pub.dev | BSD-3-Clause | — |

Tên "Rider-Waite" là nhãn hiệu đã đăng ký của U.S. Games Systems, Inc.
App dùng tên "Waite–Smith 1910" và không liên kết với U.S. Games Systems.
```

### 5.4. Kiểm chứng

- Người ngoài đọc README + NOTICE hiểu đúng trong 1 phút: code Apache-2.0, dữ
  liệu mỗi khối một giấy phép, Tử Vi chỉ phi thương mại.
- `grep -rn "Apache" README.md NOTICE.md` — không chỗ nào ghi "toàn bộ repo là Apache-2.0".

---

## 6. Hồ sơ nguồn gốc 2 bộ Sơ Khai + Hàng Trống Thăng Long (P0-7a, ~0,5 buổi sau khi có câu trả lời)

### 6.1. File tạo mới

`docs/nghien-cuu/ho-so-bo-bai-viet.md` (trong git — hồ sơ mô tả, không chứa ảnh).
Mỗi bộ một mục, cùng mẫu sau:

```markdown
## Bộ Sơ Khai
- Tên bộ: Sơ Khai — id `so_khai`
- Tác giả từng hình (78 lá + mặt lưng): ...
- Công cụ tạo: ... (vẽ tay / phần mềm nào / công cụ AI nào + phiên bản)
- Nếu dùng AI: tên dịch vụ, ngày dùng, điều khoản dịch vụ về quyền sử dụng
  (được dùng thương mại? được sửa đổi? được phân phối? — trích đúng điều khoản + link)
- File gốc lưu ở đâu: ... (vd kho-tarot/goi-day-du-tarot-so-khai.zip — SHA-256: ...)
- Prompt/biên bản giao việc (nếu có): ...
- Có sao chép bố cục/chi tiết của bộ bài hiện đại nào không: ...
- Ngày hoàn thành: ...
- Người xác nhận: ... (ngày ...)
```

### 6.2. Câu hỏi chỉ chủ nhân mới trả lời được (không tự ghi thay)

1. Ảnh 78 lá + mặt lưng mỗi bộ do **ai** vẽ — chủ nhân tự vẽ, thuê người vẽ, hay
   dùng công cụ tạo ảnh?
2. Nếu dùng công cụ tạo ảnh: tên công cụ + phiên bản + ngày dùng là gì? (Để đọc
   đúng điều khoản dịch vụ của công cụ đó về quyền sử dụng.)
3. Nếu thuê người vẽ: có hợp đồng/thỏa thuận chuyển quyền không? File hợp đồng ở đâu?
4. File gốc (ảnh độ phân giải đầy đủ, prompt, file làm việc) còn không, lưu ở đâu?
   (Gói `kho-tarot/*.zip` hiện chỉ có README mô tả bố cục file, không có thông tin
   tác giả/công cụ — cần đối chiếu với file gốc.)
5. Nghĩa lá trong `meanings.json` mỗi bộ do ai viết? (Nếu tự viết thì ghi rõ;
   nếu tham khảo sách/trang nào thì ghi nguồn.)
6. Có lá nào sao chép bố cục của bộ bài hiện đại (vd bộ Thái Dương đã gỡ) không?

### 6.3. Rủi ro nếu câu trả lời cho thấy quyền chưa đủ

- Nếu điều khoản công cụ AI không cho phân phối/thương mại: phải vẽ lại các lá
  đó hoặc gỡ bộ khỏi bản phát hành (theo §9), chi phí vẽ lại chưa ước tính được.
- Nếu không còn file gốc/hợp đồng: ghi rõ "không còn bằng chứng gốc" trong hồ sơ
  và đánh giá lại rủi ro trước phát hành **[CẦN LUẬT SƯ nếu rơi vào trường hợp này]**.

---

## 7. Hồ sơ từng file ảnh RWS (P0-7b, ~1 buổi)

### 7.1. Mục tiêu

Chứng minh từng ảnh trong `assets/tarot/decks/rws_1910/` là scan bản in Pam-A
khoảng 1910 (public domain), **không phải** bản tô màu lại 1971 của U.S. Games
Systems (bản này còn bản quyền riêng).

### 7.2. Nguồn đối chiếu chuẩn (đã tra ngày 12/12/2026)

- Wikimedia Commons, thể loại con **"Rider-Waite-Smith tarot deck (TaionWC)"**
  (78 file) trong thể loại "Rider-Waite tarot deck".
- Tên file Commons: `RWS Tarot 1910 - NN Tên lá.png` (vd `RWS Tarot 1910 - 00 The Fool.png`,
  `RWS Tarot 1910 - 01 The Magician.png`), kích thước khoảng 1.108–1.144 × 1.919–1.920 px.
- Mỗi file Commons ghi: ngày 1910, nguồn `http://muzendo.jp/blog/`, tác giả Pamela
  Colman Smith (1878–1951), giấy phép `PD-old-auto-expired`, người tải lên TaionWC
  tháng 04/2024.
- Đối chiếu chéo: trang theimaginalis.com/sources-and-licences liệt kê đủ 78 file
  Commons tương ứng; trang mystic.bybowu.com/credits mô tả cùng bộ scan.

### 7.3. Quy trình kiểm chứng từng file (78 lá + 1 mặt lưng)

1. Liệt kê 78 file local `assets/tarot/decks/rws_1910/cards/*.webp` + `back.webp`.
   Local đã resize về 480 × 822 (manifest `kichThuoc`) nên **không so SHA-256 trực
   tiếp với file Commons** (file gốc PNG ~1.100 × 1.920) — so bằng ảnh, không so hash.
2. Với mỗi lá (theo thứ tự id 0–77 trong manifest):
   a. Mở file Commons tương ứng (URL theo mẫu `https://commons.wikimedia.org/wiki/File:RWS_Tarot_1910_-_NN_Tên_lá.jpg`
      — kiểm tra đúng tên file trên trang Commons trước khi ghi, không đoán URL).
   b. So bằng mắt với file webp local: cùng bố cục, cùng màu sắc tổng thể, cùng
      chi tiết (đặc biệt các lá dễ nhầm với bản 1971: xem màu nền, màu áo nhân vật).
   c. Ghi vào bảng hồ sơ: id lá, tên lá, file local + SHA-256 local, URL Commons,
      kích thước Commons, giấy phép Commons, kết quả (khớp/không khớp/ghi chú).
   d. Lá nào **không khớp** (khác màu rõ rệt, khác chi tiết) → đánh dấu, thay bằng
      file đúng từ Commons (tải về, resize về 480 × 822, ghi lại nguồn) rồi kiểm lại.
3. **Mặt lưng `back.webp` (kiểm riêng):** manifest ghi "Tarot nouveau Grimaud 1898"
   — tìm file gốc trên Commons theo tên đó, kiểm tra giấy phép riêng; nếu không tìm
   thấy nguồn thì đánh dấu **[CHƯA XÁC MINH]** và cân nhắc thay bằng mặt lưng khác
   có nguồn rõ (vd mặt lưng tự thiết kế) trước phát hành.
4. **Dấu hiệu phân biệt bản 1971 (để khỏi nhầm):** bản tô màu lại 1971 của U.S. Games
   có màu sắc khác bản Pam-A ở nhiều lá (vd màu nền, màu áo). Cách kiểm thực tế:
   đối chiếu với ảnh bản 1971 trên trang của U.S. Games hoặc tài liệu so sánh
   (theimaginalis có mục "What is not in the public domain") — lá nào giống bản
   1971 hơn bản Pam-A thì thay.

### 7.4. Hồ sơ lưu ở đâu

`docs/nghien-cuu/ho-so-rws-1910.md` — bảng 79 dòng (78 lá + mặt lưng) theo mẫu:

| id | Tên lá | File local (SHA-256) | URL Commons | Kích thước Commons | Giấy phép Commons | Kết quả |
|---|---|---|---|---|---|---|
| 0 | Người Ngốc | cards/00_the_fool.webp (`sha256…`) | … | 1.144 × 1.919 | PD-old-auto-expired | Khớp |

Kèm dòng tổng kết: ngày kiểm, người kiểm, số lá khớp/không khớp, lá nào đã thay.
File này nằm trong git (hồ sơ mô tả, không chứa ảnh).

### 7.5. Kiểm chứng cuối

- Đủ 79 dòng, không dòng nào để trống cột URL/kết quả.
- `flutter test test/tarot/tarot_content_test.dart` đạt (test này kiểm manifest +
  file tồn tại; sau khi thay file nào thì chạy lại).

---

## 8. Bật trang giấy phép thư viện trong app (P0-8, ~0,5 buổi)

### 8.1. Vị trí trong app

- **Nút mở:** `lib/core/settings/settings_page.dart`, ngay dưới mục "Nguồn dữ liệu"
  (dòng 162–166, mục này đã có sẵn và dẫn tới `DataCreditsPage`). Thêm một
  `ListTile` mới: tiêu đề `Giấy phép mã nguồn mở`, phụ đề `Giấy phép của các thư viện dùng trong app`,
  bấm vào mở trang giấy phép.
- **Trang mở:** dùng `showLicensePage(context: ...)` có sẵn của Flutter —
  Flutter tự gom giấy phép của mọi package trong `pubspec.yaml` (kể cả package
  gián tiếp) từ `LICENSE`/`NOTICE` của từng package. Không cần viết tay danh sách.
- **Tham số bắt buộc:** truyền `applicationName: 'Tinh Quẻ'`,
  `applicationVersion: '1.0.0-2004'` (lấy theo versionName hiện tại — cập nhật theo
  mã bản khi build mới), `applicationIcon` nếu có.

### 8.2. Nội dung cần có (kiểm sau khi bật)

- `ziwei_core` — MPL-2.0 (kèm toàn văn giấy phép).
- `ephemeris_lite` — MPL-2.0.
- `vnlunar` — BSD-3-Clause (kèm copyright notice).
- Các package Flutter khác (riverpod, go_router, sqflite, shared_preferences…) —
  giấy phép MIT/BSD/Apache tương ứng, Flutter tự liệt kê.
- **Lưu ý:** phông Cormorant/Inter (OFL 1.1) **không** nằm trong danh sách tự động
  của Flutter (phông là asset, không phải package) — giấy phép phông đã có trong
  màn Credits (§1) và NOTICE (§5), không cần thêm ở đây. Nếu muốn đầy đủ hơn thì
  thêm một mục tay trong trang Credits trỏ tới file `OFL.txt` kèm trong repo
  (file này chưa có — tạo kèm khi làm §5 nếu còn thời gian).

### 8.3. Kiểm chứng

- Mở app → Cài đặt → "Giấy phép mã nguồn mở" → trang hiện, tìm thấy `ziwei_core`
  (MPL-2.0) và `vnlunar` (BSD-3-Clause) trong danh sách.
- `flutter test` hẹp cho settings page (nếu có test ghim danh sách mục cài đặt thì
  cập nhật kỳ vọng số mục +1).

---

## 9. Phương án dự phòng — "Phát hành rút gọn"

Dùng khi tới hạn phát hành mà §6 (hồ sơ 2 bộ Việt) hoặc §4 (giaiThuong) chưa xong.
Nguyên tắc: **ẩn khỏi bản phát hành, không xóa dữ liệu khỏi repo** — để làm nốt sau
rồi bật lại.

### 9.1. Nếu chưa xong hồ sơ 2 bộ Việt (§6)

| Hành động | Chỗ làm | Ảnh hưởng |
|---|---|---|
| Tạm gỡ 2 bộ khỏi danh sách bộ đóng gói | `lib/tarot/data/tarot_deck_repository.dart` — hằng `kDeckDongGoiBosung` (dòng ~45) chứa id `so_khai`, `hang_trong_thang_long`: bỏ 2 id khỏi danh sách trong bản phát hành | Trang chọn bộ chỉ còn Waite–Smith 1910 (+ bộ người dùng tự thêm). Nghĩa lá trong `meanings.json` của 2 bộ không được đọc tới. |
| Không đóng gói ảnh 2 bộ vào APK | `pubspec.yaml` (mục `assets:` khai báo `assets/tarot/decks/`) — thu hẹp khai báo chỉ còn `rws_1910` trong bản phát hành, hoặc giữ khai báo nhưng file không có trong cây build | APK nhẹ đi ~2 bộ × 78 ảnh webp. **Cẩn thận:** nếu chỉ sửa `pubspec.yaml` mà quên gỡ `kDeckDongGoiBosung` thì app sẽ lỗi thiếu asset khi chọn bộ. |
| Giữ lại trong repo | Không xóa file, không xóa manifest | Sau khi có hồ sơ thì thêm lại 2 id + khai báo asset, không cần làm lại ảnh. |

### 9.2. Nếu chưa quyết / chưa xong giaiThuong (§4)

Làm theo phương án B ở §4.3 (ẩn mục "Ý nghĩa quẻ" khỏi UI + khỏi ngữ cảnh AI).
Không cần thêm việc nào ngoài §4.3.

### 9.3. Bản rút gọn giữ lại những gì (không đổi)

- Tử Vi (diễn giải NC, phát hành miễn phí + Credits đúng).
- Kinh Dịch Ngô Tất Tố (public domain, đủ 386 mục hào).
- Kỳ Môn Độn Giáp (tự viết, 40 mục diễn giải — lưu ý: diễn giải hiện 0/40 hiển
  thị trên UI, chờ duyệt gom cuối; không liên quan bản quyền).
- Tarot bộ Waite–Smith 1910 (đã đổi tên §2 + hồ sơ §7).
- Nghĩa Tarot 78 lá tự viết.

### 9.4. Sau phát hành rút gọn, làm nốt theo thứ tự

1. Hoàn thành hồ sơ 2 bộ Việt (§6) → bật lại 2 bộ trong bản cập nhật sau.
2. Hoàn thành đổi nền Legge (§4.2) → bật lại mục `giaiThuong`.
3. Hoàn thành hồ sơ RWS đầy đủ (§7) nếu lúc phát hành mới làm một phần.

---

## 10. Đường cấp tài nguyên riêng an toàn (tài sản ngoài git)

**Hiện trạng:** clone mới từ GitHub không build được app vì thiếu asset mà
`pubspec.yaml` khai báo: `assets/data/kinh_dich/que_64_vi.json`,
`assets/data/kinh_dich/ngtt/`, `assets/data/kymon/` (diễn giải Kỳ Môn tự viết,
chưa push). Đây vừa là lớp bảo vệ (tài sản nhạy cảm không nằm công khai), vừa là
việc phải giải quyết trước khi phát hành.

**Quy tắc:**
1. **Không đưa tài sản nhạy cảm lên kho công khai** dưới bất kỳ hình thức nào:
   không commit, không đẩy lên GitHub (kể cả nhánh `releases`), không dùng link
   công khai có thể sửa (link công khai từng gây sự cố ngày 08/12/2026 — giữ nguyên
   quyết không dùng).
2. **Đường cấp đã dùng và chứng minh được:** gói file nén (.zip) kèm mã băm chuẩn
   (SHA-256) ghi trong việc/biên bản, gửi qua kênh đã duyệt (kênh chat/kênh giao
   việc đã duyệt — không gửi file qua kênh công khai). Người nhận kiểm mã băm trước
   khi giải nén. Mẫu đã dùng: gộp `master` vào `main` ngày 11/12/2026 bằng 4 snapshot
   file chữ + mã băm; áp gói B3/B4 lên PC bằng tar + mã băm.
3. **README phải ghi rõ cách lấy asset để build từ clone mới** (mục "Dữ liệu không
   nằm trong git" đã có — bổ sung: từng asset lấy từ đâu, mã băm chuẩn nào, giải nén
   vào đâu). Không ghi link tải trực tiếp trong README công khai.
4. **Phân loại tài sản theo kênh:**
   - Kênh riêng (zip + mã băm): `que_64_vi.json`, `ngtt/`, `assets/data/kymon/`,
     `data_sources/` (nguồn sinh asset), gói `kho-tarot/*.zip` (gốc 2 bộ Việt).
   - Được ở lại repo công khai (sau khi làm P0): dữ liệu CC BY/CC BY-NC có ghi công
     đúng, ảnh RWS PD, phông OFL, diễn giải tự viết (sau khi cân nhắc Q7 ở
     `giai-quyet-ban-quyen.md` §3.3 — nếu chủ nhân chọn tách dữ liệu NC sang kênh
     riêng thì `dien_giai.json` Tử Vi cũng chuyển sang kênh riêng).
5. **Sau mỗi lần cấp asset riêng:** ghi vào `data_sources/CREDITS.md` (§1.3) ngày
   cấp, mã băm, người nhận — để có vết kiểm tra.

---

## 11. Bảng ước tính công sức + thứ tự

| # | Việc | Công sức | Phụ thuộc / cổng |
|---|---|---|---|
| 0 | Chủ nhân xác nhận hướng phi thương mại (Q1) + chọn A/B cho giaiThuong (Q3) | 0 (chờ quyết) | **Cổng bắt đầu — chưa có quyết thì chưa làm §3, §4** |
| P0-5 | Gỡ `giaiThuong` khỏi lịch sử git + force-push | 0,5 buổi | Làm đầu tiên sau Q3; cần chủ nhân biết trước khi force-push |
| P0-4 | Dọn script build Kinh Dịch | 0,5–1 buổi | Sau Q3 (phụ thuộc file overlay mới/cũ) |
| P0-2 | Sửa màn Credits + tạo `data_sources/CREDITS.md` | 0,5 buổi | Cần tra đúng URL dataset nhatnguyet trước khi sửa |
| P0-6 | README + NOTICE.md | 0,5 buổi | Sau §1 (dùng chung nội dung ghi công) |
| P0-3 | Đổi tên bộ RWS | 0,5 buổi | Cần Q4 (chủ nhân chốt đổi tên) — đề xuất là đổi |
| P0-8 | Bật trang giấy phép thư viện | 0,5 buổi | Không phụ thuộc quyết nào |
| P0-7a | Hồ sơ nguồn gốc 2 bộ Việt | 0,5 buổi (sau khi có câu trả lời) | Cần Q5 (câu trả lời của chủ nhân) — **việc dài nhất nếu chủ nhân trả lời chậm** |
| P0-7b | Hồ sơ từng file RWS (78 lá + mặt lưng) | 1 buổi | Không phụ thuộc quyết nào; làm song song được |
| **Tổng P0** | | **~2–3 buổi** (không tính thời gian chờ quyết/chờ trả lời) | |
| P1a | Đổi nền Legge + dịch lại 64 mục giaiThuong | 2–4 buổi | Chỉ khi chọn Q3a; duyệt mẫu 3–5 quẻ trước |
| P1b | Phát hành rút gọn (nếu cần) | 0,5 buổi | Chỉ khi tới hạn mà P0-7a hoặc Q3 chưa xong |

**Ghi chú ước tính:** 1 buổi = khoảng 1 phiên làm việc của đội (như các đợt trước).
Tổng P0 ~2–3 buổi khớp ước tính trong `giai-quyet-ban-quyen.md` §3.1; phần tăng thêm
so với ước tính cũ là công gỡ khỏi lịch sử git (0,5 buổi) đã tách riêng khỏi việc
"xóa file ở commit mới" vì xóa ở commit mới **không** xóa được file khỏi lịch sử cũ.

---

## 12. Danh sách quyết định còn chờ chủ nhân (không tự quyết thay)

| # | Quyết định | Lựa chọn | Đề xuất của đội | Chặn việc nào |
|---|---|---|---|---|
| Q1 | Hướng phát hành đợt này | (a) Phi thương mại, miễn phí, không quảng cáo; (b) Thương mại | **(a)** — đã chốt 11/12/2026, chỉ xác nhận lại | Toàn bộ kế hoạch |
| Q2 | Có xin phép thương mại Nhat Nguyệt không? | (a) Không; (b) Có — gửi yêu cầu, chờ báo giá | (a) trừ khi chủ nhân muốn thử đường thương mại | Không chặn P0 |
| Q3 | `giaiThuong` xử lý thế nào? | (a) Đổi nền Legge, dịch lại 64 mục (2–4 buổi); (b) Ẩn khỏi bản phát hành, làm sau; (c) Giữ nguyên chỉ cho bản cá nhân, không phát hành | (a) nếu muốn giữ đủ nội dung; (b) nếu muốn phát hành nhanh | §3 (script), §4 (gỡ + dịch/ẩn) |
| Q4 | Đổi tên bộ RWS? | (a) "Waite–Smith 1910"; (b) Giữ "Rider–Waite 1910" + tuyên bố miễn trừ | **(a)** | §2 |
| Q5 | Nguồn gốc 2 bộ bài Việt (§6.2 — 6 câu hỏi) | Chủ nhân trả lời | Đội không tự ghi thay | §6 (hồ sơ 2 bộ Việt) |
| Q6 | Có chi tiền mua giấy phép không? | (a) Không chi; (b) Chi để xin phép Nhat Nguyệt và/hoặc Princeton (Baynes) | (a) — chưa có báo giá cho cả hai đường | Không chặn P0 |
| Q7 | Tách dữ liệu Tử Vi NC khỏi repo public? | (a) Để nguyên trên GitHub (được phép khi phi thương mại); (b) Chuyển sang kênh riêng (§10) | (a) cho đợt phát hành đầu | §10 (đường cấp asset) |
| Q8 | Force-push viết lại lịch sử git (xóa file khỏi cả 2 nhánh)? | (a) Đồng ý — mọi bản clone cũ phải clone lại; (b) Chỉ xóa file ở commit mới (file vẫn còn trong lịch sử cũ) | (a) — vì chỉ (a) mới gỡ được thật khỏi git công khai | §4.1 |

---

## 13. Giới hạn tra cứu

- Chỉ nghiên cứu giấy phép công khai + đối chiếu repo; **không có tư vấn luật sư**.
- Chưa kiểm: URL dataset nhatnguyet chính xác (cần mở trang kiểm tra trước khi sửa
  Credits); điều khoản dịch vụ của công cụ đã tạo ảnh 2 bộ Việt (chưa biết công cụ
  nào — cần Q5); từng file ảnh RWS với scan Wikimedia (chỉ tra được nguồn chuẩn +
  quy trình, chưa đối chiếu từng file — đó là việc của §7); toàn bộ mã nguồn repo
  ngoài; chưa kiểm OSV/Advisory.
- Không liên hệ ai bên ngoài trong lượt này.
- Số liệu đếm đo trực tiếp trên đĩa ngày 12/12/2026: file `giaiThuong` 11.015 byte /
  65 key / 1 commit `5dff191` / có mặt ở cả `main` và `master`; RWS/so_khai/
  hang_trong_thang_long mỗi bộ 78 ảnh; test ghim Credits 9 mục
  (`test/core/data_credits_test.dart:137`); `git filter-repo` chưa cài trên máy.

## 14. Nguồn đã tra (12/12/2026)

- Trong repo: `giai-quyet-ban-quyen.md`; `lib/core/data_credits/data_credits_page.dart`;
  `lib/core/settings/settings_page.dart`; `lib/tarot/model/tarot_card.dart`;
  `lib/tarot/data/tarot_deck_repository.dart`; `lib/tarot/tarot_controller.dart`;
  `lib/kinhdich/model/que.dart`; `lib/kinhdich/pages/widgets/ngtt_tab_giai_nghia.dart`;
  `lib/core/ai/ai_luan_giai.dart`, `prompts.dart`; `tools/build_kinh_dich_data.py`;
  `.gitignore`; `README.md`; `LICENSE`; `pubspec.yaml`; `assets/tarot/decks/*/manifest.json`;
  `translations/que_64_giai_thuong_vi.json` (chỉ đọc header + đếm key, không sửa);
  `test/core/data_credits_test.dart`; `test/tarot/*_test.dart`; `test/kinhdich/*_test.dart`.
- Web (chỉ đọc): Wikimedia Commons thể loại "Rider-Waite tarot deck" + thể loại con
  "Rider-Waite-Smith tarot deck (TaionWC)" (78 file, nguồn muzendo.jp, tải lên
  04/2024); theimaginalis.com/sources-and-licences + /public-domain (bộ scan Pam-A,
  nhãn hiệu Rider-Waite, bản tô màu 1971); mystic.bybowu.com/credits (cùng bộ scan);
  sacred-texts.com/ich/yijing.htm + archive.org/details/ichingOOjame (Legge 1899,
  SBE vol. XVI); library.rosmaryn.app (Legge 1899 public domain).
