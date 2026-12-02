# Tinh Quẻ — Spec: Bộ bài Tarot (kích thước ảnh, đóng gói, nhiều bộ bài)

Ngày: 2026-12-02
Trạng thái: draft đã chốt với chủ nhân (mặt lưng chung, nhiều bộ bài, kích thước ảnh)

---

## 1. Quyết định đã chốt

| # | Quyết định | Ghi chú |
|---|---|---|
| 1 | **1 ảnh mặt lưng cho cả bộ bài** | Mỗi bộ có đúng 1 file lưng, dùng chung cho 78 lá |
| 2 | **Nhiều bộ bài, người dùng tự chọn** | Bộ mặc định đóng gói sẵn trong APK; bộ khác user tự thêm (drop-in) |
| 3 | **78 lá, nguồn public-domain** | Bộ mặc định = RWS Tarot 1910 (Pamela Colman Smith) |
| 4 | **Nghĩa 78 lá tự viết** | Không dùng dataset ngoài → sạch pháp lý tuyệt đối |

---

## 2. Kích thước ảnh — đề xuất

### 2.1 Tỉ lệ
Tỉ lệ chuẩn Rider-Waite = **70mm × 120mm ≈ 1 : 1.71**. Toàn bộ ảnh trong app
đều chuẩn hoá về tỉ lệ này để mọi bộ bài nhìn đồng nhất.

Bộ mặc định tải về có kích thước gốc 960×1610…960×1692 (tỉ lệ 1:1.68…1:1.76) —
đều lệch nhẹ so với chuẩn → pipeline sẽ **crop nhẹ về giữa** (không méo, không
letterbox) để mọi lá cùng tỉ lệ.

### 2.2 Kích thước đích trong app

| Tầng | Kích thước | Định dạng | Dung lượng / lá | Tổng 78 lá | Dùng để |
|---|---|---|---|---|---|
| **`sd` (mặc định trong APK)** | 480 × 822 | WebP q68 | ~80 KB | **~6.2 MB** | Bộ mặc định đóng gói sẵn |
| **`hd` (bộ user thêm)** | 720 × 1234 | WebP q72 | ~135 KB | ~10 MB | Bộ drop-in từ máy, xem toàn màn hình |

> **Số liệu đo thật** (bộ RWS 1910, 78 lá, đo bằng `tool/tarot_prepare.py`):
> - 480×822 WebP q68 → **6.24 MB** (TB 80 KB/lá)
> - 420×719 WebP q70 → ~5.0 MB (bản nhẹ hơn nếu cần)
> - 360×616 WebP q75 → ~3.5 MB (bản tối giản)
>
> Ảnh RWS là tranh line-art nhiều nét trên nền sáng → WebP nén **không** mạnh
> được. Đã thử: JPEG q4 nặng gấp đôi (140 KB/lá), WebP lossless gấp 8 (586 KB/lá).
> → **WebP lossy là lựa chọn đúng.**

**Khuyến nghị chính: `sd` 480×822 WebP q68 cho bộ trong APK.**
Lý do:
- Màn hình điện thoại ~1080 px rộng; 1 lá chiếm 1/3 màn hình ≈ 360 px thực → 480 px
  là **dư 1.33×** (không nhòe trên hầu hết máy).
- APK debug hiện đã 193 MB (debug, chưa rút gọn). Release + multi-deck → cần nhẹ.
- Với 2–3 bộ bài, tổng `sd` vẫn dưới 19 MB.
- Nếu cần nhẹ hơn: đổi `--width 420 --height 719 --quality 70` → ~5 MB.

**Khi nào dùng `hd`:** người dùng thêm bộ riêng, hoặc xem 1 lá toàn màn hình / zoom.
App sẽ tự resize về tầng phù hợp lúc nạp → người dùng không phải lo.

### 2.3 Quy tắc cho bộ bài của chủ nhân (drop-in)

Bộ bài chủ nhân tự thiết kế **không cần** đúng kích thước — pipeline sẽ chuẩn hoá.
Nhưng để có chất lượng tốt nhất, đề xuất:

- **Bản gốc chủ nhân gửi:** bất kỳ, ≥ 900 px chiều cao, PNG hoặc JPEG.
- **Kích thước "lý tưởng" nếu chủ nhân muốn kiểm soát:** 1200 × 2057 (1:1.71),
  hoặc bội số của 480×822 = 960×1644.
- **Tỉ lệ:** giữ ~1:1.71. Lệch quá 5% sẽ bị crop.

### 2.4 Quy ước file trong repo

```
assets/tarot/
  decks/
    rws_1910/                    # bộ mặc định (đóng gói trong APK)
      manifest.json              # metadata + mapping 78 lá
      back.webp                  # 1 ảnh lưng, cùng tỉ lệ
      cards/
        00_the_fool.webp
        01_the_magician.webp
        ...
        77_the_world.webp
    <deck_id_user_them>/          # bộ user thêm (copy vào app storage)
      manifest.json
      back.webp
      cards/…
```

Tên file: `<index>_<slug>.webp`, index 2 chữ số, slug snake_case tiếng Anh
(để ổn định, không phụ thuộc ngôn ngữ UI).

### 2.5 manifest.json

```json
{
  "id": "rws_1910",
  "ten": "Rider–Waite 1910",
  "tacGia": "Pamela Colman Smith",
  "nguon": "Wikimedia Commons",
  "license": "Public domain",
  "tieuLe": "RWS Tarot 1910 — 78 lá public domain (Pamela Colman Smith).",
  "anhLung": "back.webp",
  "kichThuoc": { "rong": 480, "cao": 822 },
  "la": [
    { "id": 0,  "ten": "Người Ngốc",          "file": "cards/00_the_fool.webp" },
    { "id": 1,  "ten": "Nhà Ảo Ranh",          "file": "cards/01_the_magician.webp" },
    …
    { "id": 77, "ten": "Thế Giới",            "file": "cards/77_the_world.webp" }
  ]
}
```

`id` (0–77) là khóa ổn định, **không đổi** kể cả khi bổ sung bộ khác:
- 0–21: 22 lá Trọng (Major Arcana)
- 22–35: Gậy (Wands) 01–14
- 36–49: Chén (Cups) 01–14
- 50–63: Kiếm (Swords) 01–14
- 64–77: Đồng Tiền (Pentacles) 01–14

---

## 3. Nhiều bộ bài — cơ chế

### 3.1 Nguồn bộ bài
1. **Bộ mặc định** `rws_1910` — đóng gói trong APK, luôn có, không mất khi user xoá cache.
2. **Bộ do user thêm** — user copy thư mục bộ vào app storage:
   `Android/data/<package>/files/tarot/decks/<deck_id>/`
   App quét thư mục này mỗi lần vào màn "Bộ bài" → hiện danh sách.

### 3.2 Vì sao không tải bộ từ server
App là offline-first, không có backend. Nếu sau này cần phân phối bộ mới thì
bổ sung "tải từ URL" — nhưng kiến trúc manifest đã hỗ trợ sẵn (cùng format).

### 3.3 Chọn bộ
- Lưu `deck_id` đang chọn vào SharedPreferences.
- Đổi bộ → UI refresh, các lá đã rút giữ nguyên (vì nghĩa lá là chung, chỉ hình đổi).

### 3.4 Nghĩa lá tách khỏi hình
**Quyết định quan trọng:** nghĩa 78 lá nằm ở `assets/data/tarot/`, **không** nằm
trong manifest của bộ. Lý do:
- Ngữ nghĩa tarot là chung theo truyền thống, không phụ thuộc bộ hình.
- Thêm bộ mới không cần viết lại nghĩa.
- Bộ user thêm có thể là bộ bất kỳ — nghĩa vẫn đúng.

---

## 4. Nghĩa 78 lá — tự viết

Nguồn: tự viết dựa trên ngữ nghĩa truyền thống Rider-Waite (public domain về mặt
ý tưởng). **Không tải dataset ngoài** → không rủi ro bản quyền.

Mỗi lá gồm:
- `ten` — tên tiếng Việt
- `tuKhoa` — 3–5 từ khóa
- `thuan` — 1–2 câu nghĩa thuận
- `nguoc` — 1–2 câu nghĩa khi lá ngược

File: `assets/data/tarot/laconthe_78_vi.json`

---

## 5. Pipeline xử lý ảnh

Script: `tools/tarot_prepare.py` (Python + ffmpeg, không cần Pillow).

```
raw/*.png (960×1610)  →  ffmpeg scale+crop  →  WebP q68  →  assets/tarot/decks/rws_1910/
```

- `scale` + `crop` để đạt đúng 480×822 mà không méo.
- WebP: `ffmpeg -i in.png -vf "scale=480:822:force_original_aspect_ratio=increase,crop=480:822" -c:v libwebp -quality 68 -compression_level 6 out.webp`
- Kiểm tra đầu ra: đủ 78 + 1, đúng kích thước, tổng dung lượng ≤ 6.5 MB.

Lệnh đã chạy (bộ mặc định):

```bash
python tools/tarot_prepare.py \
  --raw "G:/_KIEMDINH/2026-12-02/tarot-rws1909/raw" \
  --deck-id rws_1910 --ten "Rider–Waite 1910" \
  --tac-gia "Pamela Colman Smith" --nguon "Wikimedia Commons" \
  --license "Public domain" \
  --tieu-le "RWS Tarot 1910 — 78 lá public domain (Pamela Colman Smith). Mặt lưng: Tarot nouveau Grimaud 1898." \
  --width 480 --height 822 --quality 68
```

Kết quả: 78/78 lá, 6.24 MB, `assets/tarot/decks/rws_1910/`.

**Bộ của chủ nhân (bộ thứ 2):** đặt ảnh gốc vào một thư mục, đặt tên file theo
`<Suit>_<NN>_(Suffix).png` (suffix: Ace/Page/Knight/Queen/King, bỏ trống cho 2–10),
rồi chạy cùng lệnh với `--deck-id` khác và `--back <ten file lung>`. Script tự sinh manifest.

**Script tự chặn nếu chưa có seal:** nếu thư mục cha của `--raw` không có
`!VERIFIED.txt` thì script dừng (exit 3) — chỉ dùng được ảnh đã kiểm định.

---

## 6. Việc còn lại

- [ ] Chạy pipeline → `assets/tarot/decks/rws_1910/`
- [ ] Viết `assets/data/tarot/laconthe_78_vi.json` (78 lá)
- [ ] Model `TarotCard` / `TarotDeck` + loader (bundle + user thêm)
- [ ] Màn chọn bộ bài (Settings) + lưu lựa chọn
- [ ] UI rút bài: xếp bài, lật, hiện nghĩa lá
