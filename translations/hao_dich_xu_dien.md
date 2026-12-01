# Nhật ký dịch lời hào Kinh Dịch (386 lời hào)

> Trạng thái 2026-12-01: **đang chờ bản dịch chuẩn 64 quẻ + 384 hào từ chủ nhân.**
> Xem `app-tinh-que-phase2a-handoff.md` (memory) + ledger
> `.superpowers/sdd/2026-12-01-tinhque-phase2a-lao-hoa/progress.md`.

## Cấu trúc dữ liệu

`translations/hao_386_vi.json` — JSON object:

- **key** = `"<kingWen>-<line_no>"`
  - `line_no` 1..6 = hào chính, đọc **từ dưới lên** (bottom→top), khớp với cột
    `binary` của dataset (hào `n` dương ⟺ `binary[n-1] == '1'`)
  - `line_no` **7** = **dụng hào 用九** (chỉ quẻ 1 — Càn)
  - `line_no` **8** = **dụng hào 用六** (chỉ quẻ 2 — Khôn)
- **value** = `{"text": "<lời hào tiếng Việt>"}`
- 4 key metadata bắt đầu bằng `_`: `_comment`, `_source`, `_format`, `_text`

**Tổng: 386 lời hào = 384 hào chính + 2 dụng hào.** (62 quẻ × 6 hào, quẻ 1 có
7 hào, quẻ 2 có 7 hào.)

## Nguồn

| Nguồn | Vai trò | Ghi chú pháp lý |
|---|---|---|
| `data_sources/opencosmos_zhouyi/NN.md` — mục `## 爻辭` | **Nền Hán văn** (CC0) | `opencosmos-ai/iching`, CC0 → sạch pháp lý |
| `data_sources/hao_386_han.csv` | Trung gian: `kingWen,line_no,label_han,text_han` | sinh bởi `tools/build_hao_data.py`; nằm trong `data_sources/` (gitignore) |
| `wilhelm_lines` (Baynes 1950) | **Chỉ đối chiếu nghĩa, đọc tại máy** | KHÔNG ghi bản EN vào file tracked |
| Bản dịch **Ngô Tất Tố** (1893–20/04/1954) | **Chuẩn văn phong** (chủ nhân chọn) | public domain tại VN (Điều 27 Luật SHTT) + đa số quốc gia (life+70) |

> Baynes 1950 **chỉ dùng để đối chiếu nghĩa, không sao chép vào file tracked.**

## Các đợt dịch

| Đợt | Quẻ | Số lời hào | Trạng thái | Commit |
|---|---|---|---|---|
| 1 | 1–16 (+ 用九 Càn, 用六 Khôn) | 98 | xong | `cd4aa9d` |
| 2 | 17–32 | 96 | xong | `f38cf3c` |
| 3 | 33–48 | 96 | chờ bản chuẩn | — |
| 4 | 49–64 | 96 | chờ bản chuẩn | — |
| | **Tổng** | **386** | **194/386** | |

## Thuật ngữ (chuẩn — lấy từ `translations/que_64_giai_thuong_vi.json` của chủ nhân)

| Hán | Tiếng Việt | | Hán | Tiếng Việt |
|---|---|---|---|---|
| 貞 | giữ chính | | 吉 | gặp may |
| 元吉 | gặp may lớn | | 吝 | phi lý |
| 无咎 | không lỗi | | 利 | lợi |
| 亨 | thông suốt | | 君子 | quân tử |
| 大人 | đại nhân | | 悔 | đáng tiếc |
| 厲 | gian nan | | 凶 | xấu |

## Các hào cần mắt (đã đánh dấu cho chủ nhân)

| Key | Hán văn | Vấn đề |
|---|---|---|
| `1-1` | 潛龍勿用 | 3 hướng dịch khác nhau: tôi "ẩn dưới nước" / Ngô Tất Tố "rồng lặn" / Baynes "beneath the earth" |
| `9-6` | 既雨既處，尚德載… | 尚德載 rất mơ hồ |
| `13-4` | 乘其墉，弗克，攻吉 | 攻吉 sau 弗克 — ngược logic |
| `16-4` | 朋盍簪 | ẩn dụ lược gài tóc |
| `10-3` | 眇能視，跛能履 | tự tệ vẫn làm — ẩn dụ người thiếu năng lực |
