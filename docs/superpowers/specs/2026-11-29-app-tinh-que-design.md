# Design: App "Tinh Quẻ" (package nội bộ không dấu: tinhque) — Kinh Dịch + Tử Vi + Tarot (Android/Flutter)

Ngày: 2026-11-29
Trạng thái: chờ chủ nhân duyệt

## 1. Ý định và lý do

App Android cá nhân dùng cho chủ nhân và bạn bè, gồm 3 module chiêm tinh/huyền học
chung một app: gieo quẻ Kinh Dịch (Mai Hoa Dịch Số), lập lá số Tử Vi Đẩu Số, và trải
bài Tarot. Mục tiêu chính: dùng cho bản thân + bạn bè trước (không nhắm phát hành
Play Store ngay), ưu tiên đúng tính năng và đúng dữ liệu tiếng Việt.

## 2. Goals

- **Module Kinh Dịch**: gieo quẻ 2 chế độ — (a) Mai Hoa Dịch Số theo thời điểm hiện
  tại (năm/tháng/ngày/giờ), (b) theo số ngẫu nhiên (bấm random hoặc nhập số tùy ý).
  Hiển thị quẻ (2 quái, hào động, quẻ biến) + diễn giải tiếng Việt.
- **Module Tử Vi**: nhập ngày sinh (dương hoặc âm) + giờ sinh (giờ:phút) + giới
  tính → lá số ĐẦY ĐỦ ~100+ sao (14 chính tinh + phụ tinh + tạp diệu + trang trí),
  12 cung, tứ hóa, đại vận/tiểu vận/lưu niên, hiển thị tên sao tiếng Việt.
  Diễn giải offline độ phủ SÂU NHẤT: nghĩa từng sao + từng cung + cặp chính tinh
  theo cung + text theo đại vận/lưu niên (tách nhiều đợt làm, xem mục 7.11).
- **Module Tarot**: bộ 78 lá Rider-Waite (ảnh + nghĩa), trải bài rút N lá tùy chọn
  N ∈ {3, 6, 9, 12, 15}, rút ngẫu nhiên, có hỗ trợ úp ngược (reversed).
- **Diễn giải KẾT HỢP**: data cứng tiếng Việt bundle offline cho phần cơ bản
  (nghĩa từng quẻ/lá bài/cung-sao) + AI tạo động cho phần luận giải sâu theo ngữ
  cảnh câu hỏi của người dùng.
- **Lịch sử**: lưu lượt gieo quẻ/trải bài/lá số đã xem, xem lại được.
- **Tiếng Việt là ngôn ngữ UI duy nhất.**

## 3. Non-goals

- Không đăng nhập, không cloud sync, không server riêng.
- Không monetization (quảng cáo/phí) — không phát hành store ở phase này.
- Không iOS ngay (Flutter giữ khả năng port sau, nhưng phase này chỉ Android).
- Không chat AI free-form — AI chỉ phục vụ diễn giải ngữ cảnh cố định.
- Không hỗ trợ đa ngôn ngữ UI.

## 4. Anti-goals (sẽ là thất bại dù technically chạy)

- **Nhúng API key cứng trong app** — key phải do người dùng tự nhập trong Cài đặt.
- **License nguồn mở (điều chỉnh sau phản biện, 2026-11-29)**: nguồn "license
  chưa rõ" — tinix-bazi-pro (GitHub license: null) và text Wilhelm–Baynes 1950
  (có thể còn bản quyền tới ~2046) — chỉ dùng cho **BẢN CÁ NHÂN trong vòng tin
  cậy**, với điều kiện bắt buộc: `data_sources/` nằm trong `.gitignore` (không
  commit/push ra repo công khai) và màn Credits vẫn ghi nguồn thật. Nếu sau này
  phát hành công khai: phải chuyển nền sang James Legge 1899 (public domain) +
  bỏ/tự viết phần tinix. Dataset CC BY 4.0 (nhatnguyet...) ghi credit bắt buộc.
  Nghê Hải Hạ (CC BY-NC-SA): không dùng — lý do chính là khối lượng 56GB tiếng
  Trung không khả thi (NC cho phép non-commercial). Nguồn tarot không-license
  (bunheree) sẽ chốt khi làm phase 2 theo cùng nguyên tắc này.
- App được xem là công cụ tham khảo tinh thần — phải có disclaimer "chỉ mang tính
  tham khảo", không đưa lời khuyên y tế/tài chính.

## 5. Constraints

- Flutter (Dart), chạy Android; build trên máy Windows của chủ nhân.
- Offline-first: mọi tính năng gieo quẻ/trải bài/lá số chạy không cần mạng; AI là
  lớp tùy chọn cần mạng.
- Dữ liệu tải từ Internet về bundle phải đi qua quy trình kiểm định của chủ nhân
  (`G:\_KIEMDINH`): xin phép + marker `#DL` + scan + seal `!VERIFIED.txt` trước khi dùng.

## 6. Approaches (cách đã cân nhắc)

| Phương án | Mô tả | Trade-off | Kết quả |
|---|---|---|---|
| **A. Flutter + dart_iztro** | Engine tử vi Dart có sẵn (an sao ~100+ sao, vi_VN, MIT) + âm lịch Dart + UI Material 3 | Phụ thuộc dart_iztro đóng băng ở iztro 2.5.3 (gốc JS đã 2.6.5); phụ thuộc GetX trong package | **ĐÃ CHỌN** — cân bằng tốt nhất, cross-platform sau này |
| B. Kotlin + Jetpack Compose | Native Android chuẩn | Phải port toàn bộ thuật toán an sao Tử Vi sang Kotlin — khối lượng lớn, rủi ro sai thuật toán | Bỏ |
| C. React Native + iztro JS gốc | Dùng engine TypeScript nguyên bản ít rủi ro lệch thuật toán nhất | Build Android trên Windows mệt hơn Flutter; hiệu năng animation kém | Bỏ |

Lý do chọn A: phần nặng nhất về thuật toán (an sao Tử Vi) có sẵn engine MIT đã có
bản dịch tiếng Việt; Flutter build Android ổn trên máy hiện tại; phần còn lại của
dự án là data + UI, không phụ thuộc ngôn ngữ native.

## 7. Các quyết định đã chốt (từ phỏng vấn chủ nhân)

1. **Mục đích**: dùng cá nhân + bạn bè (đã chốt).
2. **Diễn giải**: kết hợp — data cứng offline cơ bản + AI sâu theo câu hỏi (đã chốt).
3. **AI**: phần Cài đặt có ô nhập API key + base URL + model (OpenAI-compatible,
   GLM hoạt động theo chuẩn này); không nhúng key cứng; AI chỉ gọi khi người dùng
   bấm (đã chốt).
4. **Kinh Dịch**: 2 chế độ gieo — Mai Hoa theo giờ/ngày/tháng/năm + số ngẫu nhiên
   (đã chốt); có hào động → diễn giải quẻ gốc + hào động + quẻ biến (đã chốt).
5. **Tarot**: rút tùy hứng 3/6/9/12/15 lá (đã chốt); hỗ trợ úp ngược (call của tôi —
   dataset Tarotoo có sẵn nghĩa ngược, chủ nhân có thể bỏ nếu muốn).
6. **Tử Vi**: phạm vi đầy đủ như phần mềm chuẩn ~100+ sao (đã chốt).
7. **Thứ tự làm module**: Kinh Dịch → Tarot → Tử Vi (call của tôi — 2 module đầu
   nhẹ nhất, Tử Vi nặng nhất để sau).
8. **Mai Hoa — ranh giới năm chi**: mặc định theo **mùng 1 Tết âm lịch** (các nguồn
   đã tra đều ghi âm lịch, không nói Lập Xuân) (call của tôi, có thể sửa).
9. **Múi giờ**: tính theo giờ địa phương Việt Nam (+7) (call của tôi).
10. **Tarot không gán vị trí nghĩa**: rút N lá ngẫu nhiên đánh thứ tự (quá khứ/
    hiện tại/tương lai không áp dụng) — theo phỏng vấn chủ nhân, builder check
    đã đối chiếu lại (chủ nhân đã trả lời).
11. **Tử Vi offline sâu nhất cả vận**: nghĩa sao/cung/cặp chính tinh theo cung +
    text theo đại vận/lưu niên; tách nhiều đợt làm (chủ nhân chọn).
12. **Khối text tiếng Việt**: AI chuyển ngữ từ nguồn mở (Anh/Hán) + chủ nhân
    duyệt GOM CUỐI phase 1 lần (không chặn giữa đường) (chủ nhân chọn).
13. **Lịch sử lưu cả output AI** trong `ket_qua_json` → xem lại offline, không
    tốn token (call của tôi, builder check gợi ý).
14. **Giờ sinh nhập dạng giờ:phút** (vd 05:30), app tự quy đổi giờ chi + xử lý
    biên Tý 23h–1h; tùy chọn chọn 12 giờ chi trực tiếp cho kiểu truyền thống
    (call của tôi, builder check gợi ý).
15. **Visual: Hướng A "Đêm huyền bí"** — nền tối tím than + điểm vàng kim
    (chủ nhân chọn; chi tiết ở mục 11).
16. **Tên app hiển thị**: "Tinh Quẻ" (có dấu tiếng Việt); package id nội bộ giữ
    không dấu (vd com.tinhque.app) (chủ nhân chọn).
17. **Thứ tự triển khai**: Kinh Dịch → Tarot → Tử Vi — chủ nhân giữ nguyên.
18. **Trạng thái duyệt**: design doc được chủ nhân DUYỆT 2026-11-29 (6 call
    chấp nhận toàn bộ; Hard Gate mở cho bước lập kế hoạch).
19. **Quyết định sau phản biện (2026-11-29)**: nền data THỰC DỤNG — GIỮ tinix
    (không LICENSE, chỉ bản cá nhân) + GIỮ Wilhelm–Baynes làm nền dịch (đổi
    Legge 1899 chỉ khi phát hành công khai); `data_sources/` ngoài git
    (chủ nhân chốt).
20. **Hào động chế độ 2 số**: (số1 + số2 + giờ chi) mod 6, dư 0 → 6 — theo
    phương pháp 2 số phổ biến (sửa sau phản biện; nhãn "Mai Hoa chuẩn" cũ sai).
21. **Tý khuya 23:00–24:00**: mặc định dùng ngày âm của ngày hiện tại (ngày
    dương D → âm của D); setting "Tý mở ngày mới" cho trường phái ngược
    (sửa sau phản biện).
22. **Mốc năm chi Mai Hoa**: làm SETTING trong app — Tết âm lịch (default) /
    Lập Xuân (sửa sau phản biện; không có chuẩn tuyệt đối giữa các trường phái).
23. **Bảng binary→King Wen sinh từ nhatnguyet** (cột hao bottom→top có sẵn);
    binary wilhelm đọc TOP→BOTTOM — chỉ dùng tra text, không dùng map
    (sửa sau phản biện).

## 8. Thuật toán Mai Hoa Dịch Số (đã tra cứu, thống nhất 3 nguồn)

Đầu vào tất cả theo âm lịch Việt Nam:
- Năm = số thứ tự Địa Chi năm âm lịch: Tý=1, Sửu=2 ... Hợi=12 (không dùng can).
- Tháng = số tháng âm lịch (1–12); Ngày = số ngày âm lịch (1–30).
- Giờ = số thứ tự Địa Chi giờ: Tý (23h–1h)=1 ... Hợi (21h–23h)=12.

Công thức (dư 0 thì lấy chính số chia):
- Quẻ thượng = (Năm + Tháng + Ngày) mod 8
- Quẻ hạ = (Năm + Tháng + Ngày + Giờ) mod 8
- Hào động = (Năm + Tháng + Ngày + Giờ) mod 6
- Mã quái Tiên Thiên: Càn=1, Đoài=2, Ly=3, Chấn=4, Tốn=5, Khảm=6, Cấn=7, Khôn=8.

Ví dụ chuẩn (từ nguồn đã tra): năm Tỵ(6) + tháng 8 + ngày 3 + giờ Tỵ(6):
thượng 17 mod 8 = 1 → Càn; hạ 23 mod 8 = 7 → Cấn; hào động 23 mod 6 = 5
→ quẻ **Thiên Sơn Độn**, hào 5 động. Dùng ví dụ này làm bài test đơn vị.

Chế độ số ngẫu nhiên (chốt sau phản biện): người dùng nhập 2 số tùy ý (hoặc bấm
random) → số 1 mod 8 (dư 0→8) = quái thượng, số 2 mod 8 = quái hạ; **hào động =
(số1 + số2 + giờ chi) mod 6** (dư 0 → 6) — phương pháp 2 số phổ biến, hai số nhập
chi phối toàn quẻ. Quy ước Tý khuya 23:00–24:00: mặc định dùng ngày âm của ngày
hiện tại, setting "Tý mở ngày mới" đảo lại. Mốc năm chi: setting Tết âm lịch
(default) / Lập Xuân (mục 7.21-22).

## 9. Nguồn dữ liệu (đã tra cứu 2026-11-29, license đã xác minh)

### Kinh Dịch
- **nhatnguyet/64-que-kinh-dich** (Hugging Face, CC BY 4.0): 64 quẻ — tên/ten_han/
  quái trên-hạ/nhị phân bottom→top/tượng ngắn TIẾNG VIỆT; các dataset phụ
  (lich-am-duong-1900-2100, moc-tiet-khi-1900-2100, gio-hoang-dao-60-ngay,
  hoa-giap-ghep-cheo) là dataset RIÊNG cùng tác giả — kiểm license từng cái khi
  tải (Task 2). Vai trò: khung tên/quái/binary + NGUỒN SINH bảng binary→King Wen.
  Ghi credit "Nhat Nguyệt, CC BY 4.0".
- **sadboid4/tinix-bazi-pro** (**KHÔNG có LICENSE** — GitHub license: null,
  phản biện đã kiểm chứng; chấp nhận dùng cho BẢN CÁ NHÂN theo quyết định
  chủ nhân, mục 7.19): luận giải mức quẻ tiếng Việt (tổng quan/sự nghiệp/tài
  lộc/tình cảm/tinh thần/an toàn) — không có text hào; không phát hành công khai.
- **adamblvck/iching-wilhelm-dataset** (MIT cho phần đóng gói; **text
  Wilhelm–Baynes 1950 có thể còn bản quyền tới ~2046 — chấp nhận dùng cho bản
  cá nhân theo mục 7.19, quy ước không phát hành công khai**): 384 hào tiếng Anh
  (KHÔNG có 2 dụng hào Càn/Khôn — lấy nguồn khác ở phase 2, nguồn còn CHƯA XÁC
  MINH) + judgment + image từng quẻ; **chỉ tải file `.js`** (CSV cùng repo bị hỏng:
  32/64 dòng thiếu ký tự binary — phản biện vòng 2 đã đếm); binary trong dataset
  đọc TOP→BOTTOM — chỉ dùng tra text, không dùng map (mục 7.23).
- **opencosmos-ai/iching** (CC0): Hán văn 卦辞 + 爻辞 + Thập Dực đầy đủ — đối chiếu
  khi dịch; **có sẵn 2 dụng hào 用九/用六 trong `sources/zhouyi/01.md`, `02.md`**
  (phản biện vòng 2 đã xác minh — nguồn bù dụng hào, không còn "chưa xác minh").

### Tử Vi
- **dart_iztro** (pub.dev 2.5.3, MIT): engine an sao — 14 chính tinh + phụ + 38 tạp
  diệu + 48 trang trí, 12 cung, tứ hóa, đại vận/tiểu vận/lưu niên, locale vi_VN có sẵn.
  Input: ngày dương/âm + giờ chi + giới tính. Phụ thuộc GetX (translation) + lunar 6tail.
- **iztro (JS gốc) 2.6.5** (MIT): tham chiếu đối chiếu kết quả khi dart_iztro đáng ngờ.
- **Renhuai123/ziwei-doushu**: chỉ tham khảo cấu trúc/format dataset CC BY 4.0;
  KHÔNG dùng phần Nghê Hải Hạ (CC BY-NC-SA). Diễn giải sao/cung tiếng Việt tự xây.

### Tarot
- **mixvlad/TarotCards** — deck Rider-Waite 1909: public domain; bundle ảnh 720px
  (78 lá, tên file `00_Fool.jpg`, `Cups01.jpg`, `Pents05.jpg`...); chỉ lấy deck RWS.
- **Tarotoo-com/tarotoo-tarot-dataset** (MIT): nghĩa upright/reversed + keywords cho
  78 lá — nền chuyển ngữ tiếng Việt.
- **dariusk/corpora** `tarot_interpretations.json` (CC0): fortune_telling + meanings
  light/shadow — câu chữ phong phú, dùng bổ trợ khi chuyển ngữ.
- **bunheree/tarot**: tiếng Việt đủ 78 lá nhưng KHÔNG có license — CẤM dùng.

### Package Dart âm lịch
- **vnlunar** (BSD-3-Clause): port thuật toán Hồ Ngọc Đức, âm lịch Việt múi +7,
  dải 1800–2199 — dùng làm nguồn âm lịch chính cho Mai Hoa. KHÔNG có can chi.
- **full_calender** (MIT): có can chi năm/tháng/ngày/giờ tiếng Việt + giờ hoàng đạo;
  thuật toán nền chưa xác minh có theo Hồ Ngọc Đức không — dùng có chọn lọc, đối chiếu
  với vnlunar; nếu lệch thì ưu tiên vnlunar + tự viết can chi (~20 dòng).
- **lunar** (6tail, MIT): lịch TRUNG QUỐC — chỉ đi kèm dart_iztro nội bộ, không dùng
  làm âm lịch Việt chính.

## 10. Kiến trúc

```
app_tinh_que/ (Flutter)
├── lib/
│   ├── core/            # theme, constants, disclaimer, nguồn dữ liệu (credits)
│   ├── data/
│   │   ├── assets_json/ # build-time: 64 quẻ + 386 hào VI; 78 lá tarot VI; sao/cung TV
│   │   ├── ai_service/  # OpenAI-compatible client (base URL + key + model từ settings)
│   │   ├── lunar/       # vnlunar + can chi tự viết; giờ chi từ giờ cục bộ
│   │   └── history/     # sqflite/drift: bảng phan_loai | ngay_gio | input_json | ket_qua_json (chứa CẢ output AI) | ghi_chu
│   ├── kinhdich/        # màn gieo (mai hoa giờ / số ngẫu nhiên) + kết quả + chi tiết quẻ
│   ├── tarot/           # màn chọn số lá + lật bài + diễn giải lá + tổng hợp
│   ├── tuvi/            # form nhập sinh + lưới lá số 4x4 + chi tiết cung/sao + vận
│   └── settings/        # API key/base URL/model, toggle bài ngược, xóa lịch sử
```

- State management: Riverpod hoặc Provider (chọn một, KHÔNG GetX toàn app);
  phần translation của dart_iztro dùng GetX phải được bọc trong lớp riêng của module tuvi.
- AI prompts: template riêng cho từng loại (quẻ KD / lá số / tarot) — gửi JSON kết
  quả có cấu trúc + câu hỏi người dùng; hiển thị stream; không lưu key ngoài settings.
- Diễn giải AI chạy kèm nút "Luận giải sâu (cần key)" ở mỗi kết quả.

## 11. Visual Design — Hướng A "Đêm huyền bí" (chủ nhân đã chọn)

Cảm giác: như ngồi trước bàn thầy bói dưới ánh nến — nền tối tím than, lá Tarot
và lá số nổi bật như bản đồ sao. Nguồn đề xuất: bộ màu "Dramatic dark + spotlight
gold" + style dark (từ công cụ design intelligence, đã đối chiếu).

**Palette (dark là identity):**
| Vai trò | Hex |
|---|---|
| Background | #0F0F23 (sâu) → #1E1B4B (tím than, gradient/nhấn) |
| Card | #1B1B30 |
| Card Foreground (chữ) | #F8FAFC (trắng ngà) |
| Muted Foreground | #94A3B8 |
| Accent (vàng kim) | #CA8A04 — dùng cho nút chính, hào động, tên quẻ |
| Border | #4338CA (nơi cần viền mảnh) |
| Destructive | #EF4444 |

**Typography (điều chỉnh sau phản biện vòng 2 — đã xác minh bằng cmap file font thật):**
Cormorant (display — **đủ dấu tiếng Việt, đã xác minh cmap**) + **Inter** (body —
Google Fonts khai báo subset vietnamese; xác minh cmap khi bundle, nếu thiếu thì
fallback Cormorant Garamond). **KHÔNG dùng Outfit** (thiếu 9 glyph tổ hợp tiếng Việt:
ạ ệ ộ ỹ ĩ ậ ế ọ — phản biện vòng 2 đã chứng minh) và **Marcellus** (thiếu dấu VI).
Playfair Display (đủ VI) là fallback display thay thế.

**Quy tắc UX bắt buộc (từ ui-ux-pro-max):**
- Bottom nav ≤ 5 mục: Kinh Dịch · Tarot · Tử Vi (+ Cài đặt qua appbar).
- Touch target ≥ 44px, spacing ≥ 8px; contrast chữ ≥ 4.5:1 trên mọi nền.
- Icon SVG (Material Icons / Lucide), CẤM emoji làm icon.
- Animation lật bài Tarot ~300ms, exit nhanh hơn enter, tôn trọng reduced-motion.
- Flutter: `theme` + `darkTheme` qua ThemeData (dark là identity, light mode đầy đủ);
  mọi màu qua `Theme.of(context)`, cấm hardcode hex trong widget.
- Màn hình chính đã duyệt qua text sketch (hộp GIEO QUẺ nổi + 2 card Tarot/Tử Vi +
  quẻ gần nhất + bottom nav).

## 12. Phần để builder quyết định (what's left to the builder)

- Cấu trúc JSON chi tiết của từng dataset (schema từng bảng quẻ/lá/sao) — chọn
  đơn giản, phẳng, dễ map giữa các nguồn.
- Map binary 6-bit quẻ ↔ số King Wen (bảng cố định).
- UI từng màn hình (bố cục lưới lá số 4×4 chuẩn tử vi, animation lật bài).
- Riverpod hay Provider (một trong hai).
- Bộ test đơn vị thuật toán: ví dụ Thiên Sơn Độn hào 5 (mục 8), chéo với iztro JS
  cho vài lá số mẫu.
- Quy trình build data: tải các dataset về `G:\_KIEMDINH\<ngày>\<gói>\` theo quy trình
  kiểm định của chủ nhân (xin phép + marker #DL + scan + seal) rồi mới xử lý vào assets.

## 13. Rủi ro đã biết

- dart_iztro đóng băng 06/2025 (tụt sau iztro 2.6.5), uploader pub.dev chưa verify —
  chấp nhận: pin 2.5.3, chuẩn bị fork nếu gặp bug; đối chiếu chéo iztro JS.
- Giờ sinh VN: engine thiên lịch Trung Quốc — app tự chuẩn hóa ngày giờ +7 trước khi
  đưa vào dart_iztro.
- Ranh giới năm chi Mai Hoa chưa có nguồn nói tường minh Tết vs Lập Xuân — mặc định
  Tết (mục 7.8), nêu rõ trong app tooltip.
- Text hào tiếng Việt tự chuyển ngữ là khối lượng viết lớn nhất — chia đợt theo
  phê duyệt của chủ nhân (mục 7.12): phase 1 đủ 64 quẻ (judgment + image), phase 2
  đủ 384 hào + 2 dụng hào Càn/Khôn (wilhelm thiếu 2 dòng này; nguồn bù đã xác
  minh: opencosmos `sources/zhouyi/01-02.md` có 用九/用六); Tử Vi sâu cả vận tách
  thêm các đợt riêng.
- Nền dịch Baynes + tinix không license: chỉ dùng cho bản cá nhân; `data_sources/`
  ngoài git; đổi nền Legge + bỏ tinix khi phát hành công khai (mục 7.19).
- Mốc Tết/Lập Xuân + quy ước Tý khuya: không có chuẩn tuyệt đối giữa các trường
  phái — làm setting trong app, default đã chốt (mục 7.21-22).
- Rủi ro "duyệt gom cuối": chủ nhân phải đọc một khối text lớn một lần — quy ước
  trình duyệt theo module kèm checklist (số entry đã dịch / nguồn mỗi entry / điểm
  cần mắt chủ nhân nhất) để lần duyệt cuối nhẹ gánh.
