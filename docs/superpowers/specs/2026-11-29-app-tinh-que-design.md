# Design: App "Tinh Quẻ" (package nội bộ không dấu: tinhque) — Kinh Dịch + Tử Vi + Tarot + Kỳ Môn Độn Giáp (Android/Flutter)

Ngày: 2026-11-29
Trạng thái: đã duyệt 2026-11-29 (mục 7.18); phần bổ sung 2026-12-05 (module Kỳ
Môn Độn Giáp + quyết định Tử Vi mới) đã duyệt 2026-12-05.

## 1. Ý định và lý do

App Android cá nhân dùng cho chủ nhân và bạn bè, gồm 3 module chiêm tinh/huyền học
chung một app: gieo quẻ Kinh Dịch (Mai Hoa Dịch Số), lập lá số Tử Vi Đẩu Số, và trải
bài Tarot. Mục tiêu chính: dùng cho bản thân + bạn bè trước (không nhắm phát hành
Play Store ngay), ưu tiên đúng tính năng và đúng dữ liệu tiếng Việt.

Bổ sung 2026-12-05: module thứ tư **Kỳ Môn Độn Giáp** (lập bàn theo giờ + luận
theo việc cần hỏi) và các quyết định mới cho Tử Vi (mục 7.24–31). Chi tiết thiệt
hai module nằm trong spec riêng `2026-12-05-tuvi-design.md` và
`2026-12-05-ky-mon-don-giap-design.md`; doc này chỉ cập nhật các chỗ liên quan.

## 2. Goals

- **Module Kinh Dịch**: gieo quẻ 2 chế độ — (a) Mai Hoa Dịch Số theo thời điểm hiện
  tại (năm/tháng/ngày/giờ), (b) theo số ngẫu nhiên (bấm random hoặc nhập số tùy ý).
  Hiển thị quẻ (2 quái, hào động, quẻ biến) + diễn giải tiếng Việt.
- **Module Tử Vi**: nhập ngày sinh (dương hoặc âm) + giờ sinh (giờ:phút) + giới
  tính → lá số ĐẦY ĐỦ ~100+ sao (14 chính tinh + phụ tinh + tạp diệu + trang trí),
  12 cung, tứ hóa, đại vận/tiểu vận/lưu niên, hiển thị tên sao tiếng Việt.
  Diễn giải offline độ phủ SÂU NHẤT: nghĩa từng sao + từng cung + cặp chính tinh
  theo cung + text theo đại vận/lưu niên (tách nhiều đợt làm, xem mục 7.11).
  Lập theo lối Việt (mục 7.25); nam và nữ lập khác nhau.
- **Module Kỳ Môn Độn Giáp** (bổ sung 2026-12-05): nhập thời điểm + việc cần hỏi →
  bàn 9 cung (Chuyển Bàn, bát thần/bát môn/cửu tinh/thiên can + địa bàn), giải nghĩa
  từng thành phần, gợi ý phương hướng/khung giờ, AI luận sâu; lưu lịch sử.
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
| **A. Flutter + engine Tử Vi** | Flutter + engine Tử Vi Dart. Ban đầu chọn dart_iztro; từ 2026-12-05 thay bằng **ziwei_core + module quy tắc Việt tự viết** (mục 7.24) + UI Material 3 | dart_iztro: đóng băng ở iztro 2.5.3, kéo GetX, chạy thật có 4 lỗi (mục 7.24). ziwei_core: MPL-2.0, không có i18n, thiếu vài sao lối Việt → phải tự viết phần quy tắc | **ĐÃ CHỌN Flutter** — cân bằng tốt nhất, cross-platform sau này |
| B. Kotlin + Jetpack Compose | Native Android chuẩn | Phải port toàn bộ thuật toán an sao Tử Vi sang Kotlin — khối lượng lớn, rủi ro sai thuật toán | Bỏ |
| C. React Native + iztro JS gốc | Dùng engine TypeScript nguyên bản ít rủi ro lệch thuật toán nhất | Build Android trên Windows mệt hơn Flutter; hiệu năng animation kém | Bỏ |

Lý do chọn A: phần nặng nhất về thuật toán (an sao Tử Vi) có engine Dart; Flutter
build Android ổn trên máy hiện tại; phần còn lại của dự án là data + UI, không phụ
thuộc ngôn ngữ native. (Cập nhật 2026-12-05: dart_iztro ban đầu được chọn vì có
sẵn vi_VN, nhưng spike chạy thật 12 ca cho thấy 4 lỗi — mục 7.24 — nên engine được
thay bằng ziwei_core + quy tắc Việt; cách chọn Flutter không đổi.)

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
    (Riêng Tử Vi: thay bằng nền Nhat Nguyệt + tự viết thêm — mục 7.26.)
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

Bổ sung 2026-12-05 (phỏng vấn + spike chọn engine, chủ nhân chốt):

24. **Engine Tử Vi: `ziwei_core` 1.1.0 + module quy tắc Việt tự viết.** dart_iztro
    2.5.3 bị loại — chạy thật 12 ca: ném `invalid earhlyBranchName String` khi
    locale GetX là vi_VN/en_US/ja_JP; `bySolar('2008-8-8')` ném `FormatException`;
    hàm `calculateChart()` tính mốc giờ `(hour / 2).floor()` → sai ở giờ lẻ và 23h;
    đổi năm theo Lập xuân + đại vận theo chi năm (khác lối Việt). `nhatnguyet`
    (Python) không nhúng được vào Flutter — chỉ làm dữ liệu mẫu đối chiếu.
25. **Trường phái Tử Vi — lối Việt** (khớp lá số tuvivietnam.vn và nhatnguyet):
    giờ Tý 23:00–24:00 KHÔNG đổi ngày; tháng nhuận tính là tháng trước; lịch âm
    Việt Nam UTC+7; tứ hóa tuổi Canh: Thiên Đồng Hóa Khoa, Thái Âm Hóa Kỵ; Thiên
    Khôi/Thiên Việt tuổi Canh tại Sửu/Mùi; Linh Tinh khởi Tỵ, Giải Thần tại Tuất;
    có Thiên Quý, Đẩu Quân, Quốc Ấn, Thiên Giải, Địa Giải, Đường Phù, Thiên Y,
    Thiên La, Lưu Hà; độ sáng 5 mức Miếu/Vượng/Đắc/Bình/Hãm. **Nam và nữ lập
    khác nhau** (Dương Nam Âm Nữ đại vận thuận, ngược lại nghịch; một số sao an
    theo giới tính) — giới tính là tham số bắt buộc.
26. **Diễn giải Tử Vi**: lấy NỀN từ Nhat Nguyệt (`ziwei-knowledge`, **CC BY-NC
    4.0** — không thương mại, ghi credit) + tự viết thêm.
27. **Kỳ Môn Độn Giáp — phạm vi**: bàn THEO GIỜ (thời gia) + luận theo VIỆC CẦN
    HỎI. Bàn năm/tháng/ngày và lựa chọn phù đầu để sau.
28. **Kỳ Môn — chỉ làm "Chuyển Bàn"** (mặc định của trang mẫu), dùng trước;
    "Phi Bàn", "Phi Toàn Bàn" để sau. Không có package Dart → tự viết engine, tách
    phần "phương pháp lập bàn" để thêm sau.
29. **Nguồn dữ liệu chuẩn**: lá Tử Vi và bàn Kỳ Môn lấy từ tuvivietnam.vn (chủ
    nhân chỉ định); nhatnguyet làm dữ liệu đối chiếu cho Tử Vi.
30. **Điều hướng**: 5 tab Kinh Dịch · Tarot · Tử Vi · Kỳ Môn · Lịch sử. Lịch sử
    lưu/tách theo loại module (hiện chỉ lọc `kinhdich`).
31. **Tham chiếu thuật toán Kỳ Môn**: bảng cục 24 tiết khí + khớp Giáp → 6 nghi
    từ `arc119226/qimen_dunjia` (MIT); `perfhelf/bigfishmarquis-qimen` (MIT) tham
    khảo. Bảng cục phải lấy nguyên văn từ engine, ghim bằng test.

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

### Tử Vi (cập nhật 2026-12-05)
- **ziwei_core 1.1.0** (pub.dev, `RedSC1/ziwei_core`, MPL-2.0): engine tính lá số —
  thuần Dart, hàm thuần, phụ thuộc duy nhất `ephemeris_lite`; 14 chính tinh + phụ
  tinh + tạp tinh, tứ hóa tùy biến, đại vận. KHÔNG có i18n → tự map tên tiếng Việt.
  Thiếu vài sao lối Việt và một số cách an khác → viết thêm module quy tắc Việt.
- **nhatnguyet** (PyPI 0.4.0; code MIT, dữ liệu CC BY 4.0): chỉ chạy ngoài app để
  sinh dữ liệu mẫu đối chiếu (đúng lối Việt) — không nhúng.
- **tuvivietnam.vn/lasotuvi/ansaotuvi** (chủ nhân chỉ định): lá mẫu chuẩn, so từng
  cung/sao/độ sáng.
- **Nhat-Nguyet `ziwei-knowledge`** (CC BY-NC 4.0): nền diễn giải tiếng Việt
  (12 cung, chính tinh + 55 phụ tinh, độ sáng, tứ hóa, cách cục có trích dẫn);
  credit "Data: Nhat Nguyet (nhatnguyet.org)"; không thương mại.
- **dart_iztro 2.5.3 / iztro JS**: KHÔNG dùng nữa (lý do ở mục 7.24).

### Kỳ Môn Độn Giáp
- **tuvivietnam.vn/kymon** (chủ nhân chỉ định): bàn mẫu "Chuyển Bàn - Sách Bổ";
  cách trang điền bàn đã tái dựng và khớp 6 bàn thật (chi tiết + vector ở spec riêng).
- **arc119226/qimen_dunjia** (JS, MIT): bảng cục 24 tiết khí, khớp Giáp → 6 nghi,
  hệ thần âm cục (Bạch Hổ/Huyền Vũ) — lấy bảng, không nhúng.
- **perfhelf/bigfishmarquis-qimen** (TypeScript, MIT): 81 cách cục + thập can khắc
  ứng (tiếng Trung) — tham khảo, phải tự dịch.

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
- **lunar** (6tail, MIT): lịch TRUNG QUỐC — trước đây chỉ đi kèm dart_iztro; từ
  2026-12-05 KHÔNG dùng (dart_iztro đã loại).

## 10. Kiến trúc

```
app_tinh_que/ (Flutter)
├── lib/
│   ├── core/            # theme, constants, disclaimer, nguồn dữ liệu (credits)
│   ├── data/
│   │   ├── assets_json/ # build-time: 64 quẻ + 386 hào VI; 78 lá tarot VI; sao/cung TV; diễn giải TV; bàn Kỳ Môn
│   │   ├── ai_service/  # OpenAI-compatible client (base URL + key + model từ settings)
│   │   ├── lunar/       # vnlunar + can chi tự viết; giờ chi từ giờ cục bộ
│   │   └── history/     # sqflite/drift: bảng phan_loai | ngay_gio | input_json | ket_qua_json (chứa CẢ output AI) | ghi_chu
│   ├── kinhdich/        # màn gieo (mai hoa giờ / số ngẫu nhiên) + kết quả + chi tiết quẻ
│   ├── tarot/           # màn chọn số lá + lật bài + diễn giải lá + tổng hợp
│   ├── tuvi/            # form nhập sinh + lưới lá số 4x4 + chi tiết cung/sao + vận
│   ├── kymon/           # (mới) nhập thời điểm + việc cần hỏi → bàn 9 cung + diễn giải
│   └── settings/        # API key/base URL/model, toggle bài ngược, xóa lịch sử
```

- State management: Riverpod hoặc Provider (chọn một, KHÔNG GetX toàn app).
  (Đang dùng `flutter_riverpod`. dart_iztro — nguồn GetX duy nhất — đã loại.)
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
- Bottom nav ≤ 5 mục: Kinh Dịch · Tarot · Tử Vi · Kỳ Môn · Lịch sử
  (từ 2026-12-05; Cài đặt qua appbar).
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
- Bộ test đơn vị thuật toán: ví dụ Thiên Sơn Độn hào 5 (mục 8); Tử Vi chéo với
  nhatnguyet + lá mẫu tuvivietnam.vn; Kỳ Môn chéo với 6 bàn lấy từ tuvivietnam.vn
  (vector ở spec riêng).
- Quy trình build data: tải các dataset về `G:\_KIEMDINH\<ngày>\<gói>\` theo quy trình
  kiểm định của chủ nhân (xin phép + marker #DL + scan + seal) rồi mới xử lý vào assets.

## 13. Rủi ro đã biết

- Tử Vi (cập nhật 2026-12-05): dart_iztro đã loại (mục 7.24). Rủi ro mới: ziwei_core
  MPL-2.0 + `ephemeris_lite` (~1.35 MB Dart, chưa đo ảnh hưởng APK); phần quy tắc
  Việt tự viết (Linh Tinh, Giải Thần, Thiên Quý, Khôi Việt tuổi Canh, độ sáng 5
  mức…) phải kiểm trên nhiều lá thật, kể cả nam/nữ; diễn giải CC BY-NC → không
  thương mại. Lịch Việt Nam UTC+7: đặt `CalendarOptions(mode: localAstronomical,
  utcOffsetMinutes: 420)`.
- Kỳ Môn: engine tự viết theo trang mẫu — khớp 6 bàn thật (5 âm cục, 1 dương cục)
  ở 6 lớp; quy tắc vị trí trực sử đã tìm ra 2026-12-05 (khớp 6/6 bàn, chưa kiểm
  trên bàn mới) → engine ghim 6 bàn rồi kiểm trên ≥ 3 bàn mới; chưa có vector giờ
  Tý muộn, can giờ Giáp, trực sử rơi cung 5. Ghim bằng test.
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
