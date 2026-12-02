# Tinh Quẻ — Spec: Nghĩa lá theo từng bộ bài (bộ thứ hai: Thái Dương)

Ngày: 2026-12-02
Trạng thái: ĐÃ DUYỆT (2026-12-02) — chủ nhân chốt tên bộ mới là **Thái Dương**

---

## 1. Ý định và lý do

Chủ nhân có thêm bộ bài Tarot Việt (tự thiết kế, phong cách Việt) với bộ nghĩa
78 lá riêng, đầy đủ hơn bộ nghĩa hiện tại (có tình yêu, sự nghiệp, lời khuyên).

Yêu cầu: **app nhận thêm được nhiều bộ bài; mỗi bộ tự mang nghĩa lá của nó.**
Bộ RWS 1910 hiện có **giữ nguyên hoàn toàn** — không đổi tên lá, không đổi nghĩa.

## 2. Mục tiêu

- Thêm bộ `thai_duong` (**Thái Dương**) (78 lá + mặt lưng) vào APK.
- Nghĩa lá lưu **theo bộ**: bộ có nghĩa riêng thì dùng, không có thì rơi về nghĩa chung.
- Bộ RWS 1910 không thay đổi hành vi (tên "Người Ngốc", nghĩa hiện có).
- Bộ thứ ba trở đi: chỉ cần thêm thư mục bộ, không sửa code.

## 3. Không mục tiêu

- Không đổi giao diện rút bài hiện tại (vẫn rút/lật/trộn/nghĩa như cũ).
- Không thêm tính năng tình yêu/sự nghiệp/lời khuyên vào UI ở giai đoạn này
  (dữ liệu có sẵn trong file nghĩa, hiển thị sau nếu chủ nhân muốn).
- Không tải bộ bài từ Internet.

## 4. Cách làm (đã chọn)

**Nghĩa là file trong thư mục bộ.**

```
assets/tarot/decks/
  rws_1910/
    manifest.json          ← giữ nguyên, KHÔNG có file nghĩa → dùng nghĩa chung
    back.webp
    cards/…
  thai_duong/            ← bộ Thái Dương
    manifest.json          ← thêm field "nghiaFile": "meanings.json"
    meanings.json          ← 78 lá: tên + từ khóa + nghĩa thuận/ngược + (tùy chọn) tình yêu/sự nghiệp/lời khuyên
    back.webp
    cards/…
assets/data/tarot/
  laconthe_78_vi.json      ← nghĩa chung (fallback), giữ nguyên
```

### Quy tắc chọn nghĩa

1. Manifest có `nghiaFile` → đọc file đó, ghép theo `id` số 0..77.
2. Không có `nghiaFile`, hoặc file lỗi/thiếu lá → rơi về nghĩa chung cho
   **từng lá** (không hỏng cả bộ).
3. Nghĩa của bộ được cache riêng theo `deck.id`; `invalidate()` xóa cả hai.

### Chuyển đổi dữ liệu đầu vào (một lần)

Từ gói chủ nhân giao tại `C:\Users\Admin\Desktop\bài tarot\tarot-viet-app-nhe`:

| Nguồn | Đích | Ghi chú |
|---|---|---|
| `deck.json` (id chuỗi `major-00`…) | `manifest.json` (`id` số 0..77) | map: major-00→0 … major-21→21; wands-01→22 … wands-14→35; cups→36..49; swords→50..63; pentacles→64..77 |
| `bundle/*.webp` (79 file 640×960) | `assets/tarot/decks/thai_duong/cards/` + `back.webp` | giữ nguyên ảnh, không resize |
| `y-nghia-tarot-viet.json` | `meanings.json` | map field: `name_vi`→`ten`, `keywords_upright`→`tuKhoa`, `meaning_upright`→`thuan`, `meaning_reversed`→`nguoc`, thêm `love/career/advice` |
| (do chủ nhân cung cấp) | `tacGia/nguon/license/tieuLe` | tạm ghi "Tự thiết kế" nếu chưa có |

Ảnh `download/` (1024×1536) **không đóng gói** — chỉ dùng nếu sau này cần
bộ chất lượng cao cho drop-in.

## 5. Thay đổi code

| File | Thay đổi |
|---|---|
| `lib/tarot/model/tarot_card.dart` | `TarotCard` thêm field tùy chọn `love/career/advice` (nullable) |
| `lib/tarot/model/tarot_card.dart` | `TarotDeck` thêm `nghiaFile` (nullable) |
| `lib/tarot/data/tarot_deck_repository.dart` | Đọc `nghiaFile` khi có; ghép nghĩa theo id; fallback từng lá |
| `lib/tarot/pages/widgets/tarot_card_widget.dart` | Không đổi |
| `lib/tarot/pages/tarot_home_page.dart` | Không đổi (nghĩa hiển thị qua `card.nghia()`) |
| `pubspec.yaml` | Khai báo `assets/tarot/decks/tarot_viet/` + `cards/` |
| `tools/tarot_import.py` (mới) | Script chuyển đổi một lần, chạy tay |

## 6. Kiểm thử

- `tarot_deck_repository_test`: bộ có nghĩa riêng → lá 0 trả tên "Kẻ Khờ" +
  nghĩa riêng; bộ RWS không có `nghiaFile` → tên "Người Ngốc" + nghĩa chung;
  file nghĩa thiếu lá → lá đó fallback nghĩa chung.
- `tarot_home_page_test`: chọn bộ Tarot Việt → rút/lật hiện tên "Kẻ Khờ".
- Test dữ liệu: 78 lá nghĩa mới có đủ field, id khớp 0..77.
- `flutter analyze` 0 issue, toàn bộ test pass.

## 7. Rủi ro

| Rủi ro | Xử lý |
|---|---|
| APK tăng ~10 MB | Chấp nhận; nếu cần nhẹ, chạy pipeline resize 480×822 (~6 MB) |
| Tỷ lệ ảnh 1:1.5 khác bộ RWS 1:1.71 | App đọc `kichThuoc` từ manifest, render đúng — không cần sửa ảnh |
| Giấy phép bộ mới chưa rõ | Tạm ghi "Tự thiết kế"; chủ nhân xác nhận lại trước khi phát hành |
| Nghĩa mới có thêm field chưa hiển thị | Lưu sẵn trong model, UI hiển thị sau nếu chủ nhân yêu cầu |
