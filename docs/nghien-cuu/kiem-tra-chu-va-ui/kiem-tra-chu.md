# Kiểm tra chữ hiển thị toàn app Tinh Quẻ

Ngày rà: 12/12/2026 (lệnh chủ nhân 18:01, khởi đầu từ chú thích
"hoàng đạo · hắc đạo · ngày lễ" hoa thường không nhất quán).

## Phạm vi và cách đếm

- Chỉ ĐỌC, không sửa code, không commit. Cây làm việc lúc rà có nhiều file
  widget v2-08 chưa commit (`LichWidget.kt`, `strings_widget.xml`, layout
  widget, `lich_thang_page.dart`, `lich_bao_*`…); số dòng dưới đây theo cây
  hiện tại, có thể lệch khi đội widget commit.
- Trích xuất tự động mọi chuỗi literal trong `lib/` (Dart) +
  `android/app/src/main` (Kotlin, XML strings/layout), loại khóa/path/id,
  prompt AI (`prompts.dart`, `kymon_prompts.dart`, `tarot_ai_prompt.dart` —
  không hiển thị) và chuỗi lỗi nội bộ thuần kỹ thuật. Còn lại
  **1.945 chuỗi hiển thị ứng viên** trên 65 file, gồm cả bảng tên
  sao/cung/cửa/thần/cách cục và chuỗi semantics/tooltip/thông báo.
- Không rà nội dung diễn giải đóng gói trong `assets/data/**` (nghĩa quẻ,
  nghĩa lá, diễn giải Tử Vi/Kỳ Môn dạng JSON) — đó là kho nội dung riêng,
  cần một lượt rà chính tả riêng nếu chủ nhân muốn.
- "Điểm cần sửa" đếm theo cụm/occurrence đã đối chiếu tay, không phải mọi
  lần một từ xuất hiện (vd "âm lịch" viết thường giữa câu là đúng, chỉ tính
  khi cùng vai trò nhãn/tiêu đề mà hai nơi viết khác nhau). Tổng khoảng
  **120–130 điểm**, chồng lấn giữa các nhóm nên không cộng máy móc.

### Chuỗi đã rà theo module

| Module | Chuỗi |
|---|---:|
| Kỳ Môn | 529 |
| Tử Vi | 496 |
| Lịch + widget + thông báo | 484 |
| Tarot | 136 |
| Kinh Dịch | 134 |
| Credits (Nguồn dữ liệu) | 66 |
| Lịch sử | 46 |
| Cài đặt | 27 |
| Lõi/điều hướng/miễn trừ | 23 |
| Khác (MainActivity) | 4 |
| **Tổng** | **1.945** |

## Kết luận nhanh

Chữ trong app nhìn chung sạch chính tả (không thấy lỗi dấu/thiếu dấu hàng
loạt), nhưng **chưa có quy ước hoa thường và thuật ngữ dùng chung**, nên mỗi
module tự quyết một kiểu. Ba mẫu lỗi lặp nhiều nhất:

1. Cùng một nhãn, nơi viết hoa đầu, nơi viết thường (chú thích/chip/viên
   thuốc; tiêu đề mục sau dấu `·`).
2. Cùng một khái niệm, hai tên (Giờ tốt/Giờ hoàng đạo; luận giải/diễn
   giải; Lịch báo/Nhắc việc & giỗ; Bình/Bình thường).
3. Ngôn ngữ nội bộ và thuật ngữ Anh lọt ra màn hình (đợt 1/đợt 2, bản Việt
   tạm, fixture, dataset, Key/model/license, tab, bloc).

## Số lỗi theo nhóm

| # | Nhóm | Số điểm (occurrence đã đối chiếu) | Mức |
|---|---|---:|---|
| 1 | Hoa thường không nhất quán cùng vai trò | ~45 | Trung bình |
| 2 | Thuật ngữ hai tên cho một khái niệm | ~30 | Trung bình–cao |
| 3 | Thuật ngữ Anh/ngôn ngữ nội bộ chưa dịch | 58 chuỗi chứa, ~25 điểm thật cần sửa | Trung bình |
| 4 | Dấu câu/ký hiệu phân cách hai kiểu (`•`/`·`, `...`/`…`, nháy thẳng/cong, `/` có/không khoảng trắng) | 43 chuỗi dùng `•`/`·` lẫn nhau; 2 `...`; 26 nháy thẳng | Nhỏ |
| 5 | Chính tả biến thể (Huỷ/Hủy, Vd, 23h, mùng một/mùng 1) | ~10 | Nhỏ |
| 6 | Định dạng số/ngày/giờ không thống nhất | ~12 | Trung bình |
| 7 | Câu chữ vụng/lỗi diễn đạt ("lạ dữ liệu", "lưu AI", "Để báo không bị trễ") | ~12 | Trung bình |
| 8 | Nhãn dài nguy cơ cắt chữ / viết tắt khó hiểu | ~10 nhãn ≥28 ký tự ở nút/tiêu đề mục; 3 viết tắt (Vd, VN, L.) | Nhỏ–trung bình |

## Số điểm theo màn hình (ước lượng cụm cần sửa)

| Màn hình | Điểm | Ghi chú chính |
|---|---:|---|
| Credits (Nguồn dữ liệu) | ~18 | Anh/nội bộ nhiều nhất: phase 2, fixture, dataset, Engine, Public domain, scan, icon/path/solid |
| Lịch tháng + chi tiết ngày | ~18 | Chú thích thường, Giờ tốt, tiêu đề mục sau `·`, HÔM NAY, Thứ Hai…, tab |
| Widget + thông báo | ~16 | Viên thuốc thường, Giờ tốt, bloc, THÁNG/THỨ BẢY, Lịch báo |
| Kỳ Môn (bàn + cung) | ~14 | Trực Phù/phù, Dịch Mã/mã, Độn Cục/độn cục, VN, Thời gia, đợt 1 |
| Nhắc việc & giỗ | ~12 | Vd:, JSON không giải thích, mùng một/mùng 1, rằm/Rằm, Để báo không bị trễ |
| Tarot | ~11 | Celtic Cross, `...`, nháy thẳng, đường dẫn docs/manifest/cards lộ ra |
| Kinh Dịch | ~10 | GIEO QUẺ, `...`, 23h–24h, bản Việt tạm ×2, luận giải riêng một kiểu |
| Tử Vi | ~9 | LÁ SỐ TỬ VI, `<THÂN>`, L. viết tắt, đợt 2 ×2, "14 giờ 05" |
| Cài đặt | ~9 | Key/key/API key, Base URL, Model, license, app |
| Lịch sử | ~7 | Huỷ ×2, `•`/`·`, lạ dữ liệu ×2, tooltip "Lịch sử xem quẻ" |
| Miễn trừ + điều hướng | ~4 | bốc/gieo, `&`, luận giải |

## Chi tiết theo nhóm, kèm ví dụ thật

### 1. Hoa thường

- **Chú thích Lịch viết thường, chip viết hoa** — đúng điểm chủ nhân chỉ:
  `● hoàng đạo · ○ hắc đạo · ★ ngày lễ.` tại
  `lib/lich/pages/lich_thang_page.dart:160`, trong khi chip cùng màn ghi
  `● Hoàng đạo` / `○ Hắc đạo` (`lib/lich/widgets/chip_danh_gia.dart:57`)
  và lý do đánh giá ghi `Hoàng đạo (Thanh Long)`
  (`lib/lich/logic/lich_engine.dart:411`). Chú thích Kỳ Môn lại viết hoa
  từng mục: `★ Trực phù · ◆ Trực sử · ○ Không vong · Dịch mã`
  (`lib/kymon/pages/ban_page.dart:554`) — hai chú thích cùng vai trò, hai
  quy ước ngược nhau.
- **Viên thuốc widget viết thường**: `"hoàng đạo"`/`"hắc đạo"`
  (`LichWidget.kt:446`, semantics `:504`), placeholder layout nhỏ ghi
  `Hoàng đạo` (`widget_lich_nho.xml:90`), layout lớn ghi
  `Thanh Long hoàng đạo` (`widget_lich_lon.xml:125`).
- **Tiêu đề mục sau dấu `·`**: `Hướng xuất hành · tuổi xung hợp`,
  `Ngày kỵ · lễ · sao` viết thường sau `·`
  (`lich_chi_tiet_page.dart:223,257`) nhưng `Tiết khí · Tết` viết hoa
  (`:288`); nhãn con ngay dưới lại là `Tuổi xung (theo chi)` (`:240`).
- **Thứ trong tuần hoa cả hai từ**: `Thứ Hai`…`Chủ Nhật` ở cả Dart
  (`lib/lich/logic/dinh_dang_lich.dart:5-11`) lẫn Kotlin
  (`LichWidget.kt:602-608`) — 14 chuỗi. Chuẩn tiếng Việt phổ thông là
  "thứ Hai", "Chủ nhật". Đây là lựa chọn có chủ đích hay chưa chốt cần
  chủ nhân quyết, nhưng hiện nó là ngoại lệ duy nhất viết hoa kiểu này.
- **TOÀN HOA rải rác**: `GIEO QUẺ` (`kinhdich/pages/home_page.dart:211`,
  nút chính duy nhất toàn hoa), `LÁ SỐ TỬ VI` (`tuvi/pages/la_so_page.dart:914`),
  `HÔM NAY — …` (`lich_thang_page.dart:213`), `THÁNG 12 • 2026`
  (`lich_bao_logic.dart:409`, `LichWidget.kt:614`), `<THÂN>` trong ô cung
  (`la_so_page.dart:669`). Các tiêu đề còn lại đều hoa đầu câu.
- **Thuật ngữ Kỳ Môn/Tử Vi**: `Trực Phù` (tên thần, `kymon_ten.dart:45,177`;
  sao Tử Vi `ngu_hanh_sao.dart:119`) vs nhãn `Trực phù`
  (`ban_page.dart:367,554`; `o_cung_kymon.dart:17`) vs `trực phù` giữa câu
  (`cung_chi_tiet_page.dart:368`). `Dịch Mã` ở Credits
  (`data_credits_page.dart:160`) vs `Dịch mã` 3 nơi trong Kỳ Môn.
  `Âm Độn Nhất Cục` trên phiếu đầu bàn (`ban_page.dart:526`) vs
  `Âm độn 1 cục` ở khối thông tin/lịch sử (`kymon_ten.dart:204`).
  `Lạc Cung 6` (`kymon_ten.dart:179,192`) vs `Trung cung`
  (`kymon_ten.dart:117`). Hướng `Đông Bắc/Tây Nam` hoa cả hai
  (`lich_model.dart:167-173`, `kymon_ten.dart:127-134`) — nhất quán nội bộ
  nhưng khác quy ước hoa đầu câu của phần còn lại.
- **Âm lịch/Dương lịch**: nhãn chọn `Âm lịch`/`Dương lịch`
  (`la_so_page.dart:217-218`), widget `Âm lịch 4 tháng 11`
  (`LichWidget.kt:342`), nhưng giữa câu `âm lịch` (đúng) và rút gọn
  `Âm 4/11` (`widget_lich_nho.xml:67`), `Ngày âm 4/11`
  (`gieo_page.dart:191`), `Đổi âm ↔ dương` (`lich_thang_page.dart:356`)
  vs `Dương → Âm` (`doi_ngay_dialog.dart:151`). Bốn dạng cho một khái niệm.
- **Key/app/Tarot**: `Key lưu trong máy…` (`settings_page.dart:103`) vs
  `API key`, `Hiện key` (`:115,118`); `App phát hành…`
  (`data_credits_page.dart:81`) vs `app` 14 nơi; `tarot` thường trong
  đường dẫn lộ ra người dùng (`deck_picker_page.dart:208`,
  `data_credits_page.dart:143,149`).

### 2. Thuật ngữ hai tên

- **Giờ tốt vs Giờ hoàng đạo** (cùng dữ liệu 6 giờ): `Giờ tốt:` ở Lịch
  tháng (`lich_thang_page.dart:249`), widget (`LichWidget.kt:360`),
  mô tả kênh thông báo "Nhắc giờ tốt…" (`LichBaoReceiver.kt:54`), mô tả
  widget (`strings_widget.xml:4`); `Giờ hoàng đạo` ở chi tiết ngày
  (`lich_chi_tiet_page.dart:152`) và Credits. Kỳ Môn lại có
  `Khung giờ tốt:` (`ban_page.dart:761`) là khái niệm khác hẳn — người
  dùng dễ lẫn.
- **Luận giải vs diễn giải vs giải nghĩa**: Kinh Dịch + Cài đặt + miễn trừ
  dùng "luận giải (sâu)" (8 chuỗi), Tarot/Kỳ Môn/Tử Vi dùng "diễn giải"
  (27 chuỗi), tab Ngô Tất Tố dùng "Giải nghĩa", Tarot dùng "Nghĩa lá".
  Nút bấm cùng chức năng AI: `Luận giải sâu` (Kinh Dịch) vs
  `Diễn giải AI` (Tarot, Kỳ Môn).
- **Nhắc việc**: trang tên `Nhắc việc & giỗ`, kênh thông báo tên
  `Lịch báo` (`LichBaoReceiver.kt:51`), mục con `Nhắc tự động`,
  `Báo ngày rằm`, `Báo mùng một`, `Báo giao tiết khí`, nút `Bật nhắc`,
  lỗi `chưa đặt được lịch báo`. Năm động từ cho một việc.
- **Mức đánh giá ngày hai bộ nhãn**: `Tốt/Bình/Xấu`
  (`lich_ngay.dart:19-21`, dùng cho widget) vs
  `Tốt/Bình thường/Xấu, nên kỵ` (`lich_model.dart:272-274`).
- **Bản ghi/lượt/mục**: Lịch sử trộn ba từ; tooltip `Lịch sử xem quẻ`
  (`root_appbar_actions.dart:15`) nhưng trang chứa cả Tarot/Tử Vi/Kỳ Môn.
- **Bốc/gieo**: miễn trừ ghi "bốc 2 số tùy hứng"
  (`first_launch_gate.dart:145`), màn gieo ghi "Gieo theo 2 số tùy hứng".
- **Thời gia** (`kymon_home_page.dart:95`, Credits `:103`) không giải
  thích cho người thường; **Tờ lịch bloc** (`strings_widget.xml:4,6`)
  là tiếng lóng nghề in.

### 3. Anh/nội bộ chưa dịch

- Cài đặt: `API key`, `Base URL`, `Model`, `license`
  (`settings_page.dart:115,128,140,184`), gợi ý `/chat/completions`.
  Các màn khác nhắc lại nguyên cụm "API key, Base URL và model"
  (Kinh Dịch/Tarot/Kỳ Môn, 3 nơi).
- Credits: `bottom→top`, `phase 2`, `dataset`, `fixture`, `TuViEngine`,
  `Engine`, `Public domain`, `scan`, `icon "horse" solid, path SVG,
  vector Flutter`, `Python package`, `Regular/SemiBold/Bold`
  (`data_credits_page.dart:41,50,81,89-96,109-113,161`).
- Nội bộ dự án lộ ra: `(bản Việt tạm)` ×2 (Kinh Dịch), `(đợt 2 chưa có
  nguồn)` ×2 (Tử Vi), `(duy nhất ở đợt 1)` (Kỳ Môn), "theo bản đóng băng
  trong tài liệu nghiên cứu của app" (Tarot, `tarot_spread.dart:90`),
  "hai tab có thể lệch một ngày" (`lich_chi_tiet_page.dart:333`),
  "mở lại màn này" + đường dẫn `docs/superpowers/specs/…md`,
  `manifest.json`, thư mục `cards/` (`deck_picker_page.dart:205-209`).
- `Celtic Cross` (`tarot_spread.dart:87`) không kèm tên Việt; `JSON`
  xuất/nhập sao lưu (7 chuỗi ở Nhắc việc) không giải thích là tệp sao lưu;
  `widget` trong Credits; `Nhat Nguyệt` thiếu dấu ở đầu mục Credits
  (`data_credits_page.dart:38`, có thể là tên riêng giữ nguyên — cần xác
  nhận), và cụm thừa "lịch âm lịch 1900–2100" (`:42`).

### 4. Dấu câu/ký hiệu

- Phân cách metadata: `·` 29 chuỗi, `•` 14 chuỗi, lẫn ngay trong Lịch sử
  (`history_page.dart:360` dùng `•`, `:541` dùng `·`).
- `Đang luận giải...` / `Đang diễn giải...` ba chấm ASCII
  (`ket_qua_page.dart:344`, `tarot_home_page.dart:849`) vs `…` ở
  `Đang tải quẻ gần nhất…`, `Đang nạp diễn giải…`.
- Nháy thẳng `"Rút bài"`, `"Rider-Waite"`, `"horse"` và nháy tên sự kiện
  `"${ten}"` (26 chuỗi) vs nháy cong `“Không hạn chế”`, `“Thanh Long Hòa
  Hội”` (5 chuỗi).
- Gạch chéo: `hoàng/hắc`, `quẻ/bài/bàn` không khoảng trắng vs
  `Tất niên / Giao thừa`, `Việc nên làm / nên tránh (tham khảo)`,
  `Bính Ngọ / Canh Tý / …` có khoảng trắng.
- `&` trong tiêu đề (`Nhắc việc & giỗ`, `Cách tính & nguồn dữ liệu`,
  `Thuật ngữ & can Giáp ẩn`) thay cho "và".
- Điểm tốt cần giữ: không thấy khoảng trắng trước dấu câu, không thiếu
  khoảng trắng sau phẩy/chấm phẩy, `·` luôn có khoảng trắng hai bên.

### 5. Chính tả biến thể

- `Huỷ` 2 nút ở Lịch sử (`history_page.dart:195,228`) vs `Hủy` 4 nút ở
  Nhắc việc — cùng vai trò nút hủy hộp thoại. (Lưu ý "Thủy" chứa "hủy"
  không liên quan.)
- `Vd: Giỗ ông nội` (`lich_bao_page.dart:753`) vs `Ví dụ:`/`ví dụ` 4 nơi.
- `Tý khuya (23h–24h)` (`ket_qua_page.dart:103`) vs `23:00–24:00`
  (`settings_page.dart:173`), `23:00` (Kỳ Môn), `0:00` (Lịch).
- `Mùng một âm lịch`/`Báo mùng một` (tiêu đề thông báo) vs
  `mùng 1` trong nội dung ngay dưới (4 chuỗi); `Rằm âm lịch` vs
  `Báo ngày rằm`, `rằm tháng…`.
- Viết tắt: `VN` trong "giờ đồng hồ VN" ×2 (Kỳ Môn) vs "giờ Việt Nam"
  nơi khác; `L.` cho sao lưu/tứ hóa lưu trong ô cung Tử Vi
  (`la_so_page.dart:659` và `L.$ten`) không có chú thích.

### 6. Số/ngày/giờ

- Ngày: `12/12/2026` không số 0 đầu (Lịch sử, Kỳ Môn bàn) vs
  `01/02/2026` có số 0 đầu (Kỳ Môn trang chủ, `kymon_home_page.dart:285`;
  `ngayDuongDayDu` của Lịch). Âm lịch: `4/11`, `Âm 4/11`,
  `Ngày 4 tháng 11`, `Âm lịch 4 tháng 11`.
- Giờ: `07:05` (Lịch sử, Kỳ Môn) vs `7:05` không đệm giờ
  (`ket_qua_page.dart:141`) vs `14 giờ 05` (lá số Tử Vi,
  `la_so_page.dart:941`) vs `Sáng 7:00` thừa "sáng" (Nhắc việc).
- Múi giờ bốn cách: `UTC+7`, `giờ Việt Nam (UTC+7)`, `giờ đồng hồ VN`,
  `múi giờ +7` (Credits).
- Số nghìn dùng chấm đúng chuẩn Việt (`2.016 mục`) nhưng đứng cạnh
  phiên bản chấm thập phân Anh (`4.0`, `0.4.0`) — chấp nhận được, ghi
  nhận để không "sửa" nhầm.
- `#${id}` trong lỗi lịch sử (7 chuỗi) là mã nội bộ lộ ra người dùng.

### 7. Diễn đạt vụng

- `Bản ghi không đọc được (lạ dữ liệu lá số).` và 2 biến thể
  (`history_page.dart:422,519`, `ky_mon_history_card.dart:48`).
- `…chưa có bản ghi lịch sử để lưu AI.` / `không lưu được AI.` ×6
  (Kinh Dịch/Tarot/Kỳ Môn) — thiếu tân ngữ "kết quả luận/diễn giải".
- `Để báo không bị trễ` (`lich_bao_page.dart:327`) cụt; `Lên trời
  (không kỵ hướng)` (`lich_engine_lan_a.dart:63`) khẩu ngữ;
  `Chưa mở được $ten tự động… chỉnh tay` (`lich_bao_page.dart:202`);
  lỗi thô `$e` nối thẳng vào SnackBar nhiều nơi (gieo quẻ, lập lá số,
  nạp bộ bài, lưu lịch sử) nên thông điệp kỹ thuật có thể hiện nguyên văn.

### 8. Độ dài/cắt chữ

- Nhãn dài ở nút/tiêu đề mục: `Xem cung này theo việc đã chọn` (31 ký tự),
  `Diễn giải từng thành phần (tự viết — tham khảo)` (46),
  `Thuật ngữ & can Giáp ẩn (cục, nguyên, trực phù, trực sử, không vong)`
  (~68), `Nghĩa Tarot 78 lá + diễn giải Tử Vi phụ tinh + …` (Credits, 88).
  Các chỗ này không đặt `maxLines`/ellipsis nên nguy cơ là xuống dòng xấu
  hoặc tràn ở cỡ chữ lớn, chưa kiểm trên máy thật trong lượt này.
- Ngược lại, thẻ lịch sử và ô cung Kỳ Môn đã có ellipsis/`softWrap:false`
  — tên quẻ/lá dài sẽ bị cắt, chấp nhận được nếu bấm vào xem đủ.

## Quy ước chữ tiếng Việt đề xuất cho app

### Nguyên tắc chung

1. **Hoa đầu câu cho mọi tiêu đề, nhãn, nút, chú thích** (sentence case):
   chỉ hoa chữ đầu + tên riêng/thuật ngữ đã chốt trong bảng dưới. Không
   hoa mọi từ, không TOÀN HOA trừ khi là yếu tố trang trí đã duyệt riêng
   (vd triện "Quẻ"); muốn nhấn mạnh thì dùng độ đậm/cỡ chữ, không đổi hoa
   thường trong chuỗi.
2. **Một khái niệm một tên** trên toàn app, kể cả widget/thông báo/semantics.
3. **Không lộ ngôn ngữ nội bộ**: đợt, phase, fixture, dataset, tab, màn
   này, đường dẫn file, mã `#id`, lỗi thô `$e`.
4. Câu thông báo/lỗi: hoa đầu, chấm cuối, nói việc gì + làm gì tiếp.
   Nhãn/nút/tiêu đề: không chấm cuối. Gợi ý nhập liệu bắt đầu "Ví dụ: …".

### Bảng thuật ngữ chốt (đề xuất)

| Khái niệm | Chốt dùng | Bỏ |
|---|---|---|
| 6 giờ trong ngày | Giờ hoàng đạo (mọi nơi, kể cả widget/thông báo) | Giờ tốt |
| Ngày hoàng/hắc | Hoàng đạo / Hắc đạo khi đứng riêng làm nhãn; hoàng đạo/hắc đạo giữa câu | trộn hai kiểu trong cùng chú thích |
| Chú thích ký hiệu | `● Hoàng đạo · ○ Hắc đạo · ★ Ngày lễ` | bản viết thường |
| AI giải | Luận giải AI (mọi module) hoặc Diễn giải AI — chọn một | luận giải/diễn giải song song |
| Nghĩa truyền thống | Giải nghĩa (Kinh Dịch), Nghĩa lá (Tarot) giữ theo module nhưng không thêm tên thứ ba | Ý nghĩa quẻ (bản Việt tạm) |
| Nhắc sự kiện | Nhắc việc & giỗ (trang + kênh thông báo + nút) | Lịch báo, Báo… |
| Mức ngày | Tốt / Bình thường / Xấu (một bộ, widget rút gọn vẫn cùng chữ) | Bình, Xấu nên kỵ |
| Thứ trong tuần | thứ Hai … thứ Bảy, Chủ nhật; đầu câu/tiêu đề mới hoa chữ đầu | Thứ Hai, Chủ Nhật |
| Âm/dương lịch | âm lịch/dương lịch giữa câu; Âm lịch/Dương lịch làm nhãn; rút gọn `Âm 4/11` chỉ trong widget nhỏ | Ngày âm, Đổi âm ↔ dương (→ Đổi âm lịch ↔ dương lịch) |
| Trực phù/sử, Dịch mã | Trực phù, Trực sử, Dịch mã (hoa chữ đầu) mọi vai trò nhãn; tên thần/sao trong bảng dữ liệu giữ nguyên văn nguồn | Trực Phù/Dịch Mã ở nhãn |
| Cục Kỳ Môn | Âm độn 1 cục / Dương độn 9 cục (số) mọi nơi | Âm Độn Nhất Cục |
| Hủy | Hủy | Huỷ |
| Ví dụ | Ví dụ: | Vd: |
| Ứng dụng | ứng dụng (văn xuôi), app chỉ khi cần ngắn và nhất quán thường | App/app lẫn |
| Khóa API | Khóa API; Địa chỉ API; Tên mô hình — kèm tên Anh trong ngoặc ở Cài đặt lần đầu | Key/key/Base URL/Model trần |
| Sao lưu | Tệp sao lưu (kèm JSON trong ngoặc nếu cần) | JSON trần |
| Trải bài | Thập tự Celtic (Celtic Cross) | Celtic Cross trần |

### Dấu câu và ký hiệu

- Phân cách metadata: `·` (có khoảng trắng hai bên) duy nhất; bỏ `•`
  trừ đầu dòng danh sách.
- Ba chấm: `…`. Nháy: `“…”`. Gạch ngang câu: `—`; khoảng số/ngày/giờ:
  `–` không khoảng trắng (`1900–2100`, `23:00–24:00`).
- Gạch chéo ghép từ: không khoảng trắng (`hoàng/hắc đạo`); liệt kê trụ
  can chi dùng `·` thay `/`.
- Tiêu đề mục ghép: hoa đầu mục đầu, các mục sau thường trừ tên riêng
  (`Hướng xuất hành · tuổi xung hợp` là đúng mẫu; sửa `Tiết khí · Tết`
  giữ nguyên vì Tết là tên riêng — quy ước này giải thích được cả hai).
- `và` thay `&` trong tiêu đề.

### Số, ngày, giờ

- Ngày dương: `d/m/yyyy` không số 0 đầu trong văn xuôi/thẻ; bảng/ô cố
  định mới đệm `dd/mm/yyyy`. Ngày âm: `ngày 4 tháng 11 âm lịch` đầy đủ,
  `4/11 âm` rút gọn; widget nhỏ được dùng `Âm 4/11`.
- Giờ: `HH:mm` đệm đủ hai số (`07:05`) mọi nơi, kể cả kết quả gieo;
  không `23h`, không `14 giờ 05` trong cùng app (lá số in có thể giữ
  dạng chữ nếu chủ nhân muốn nét cổ, nhưng ghi thành ngoại lệ).
- Múi giờ: `giờ Việt Nam (UTC+7)` lần đầu, sau đó `UTC+7`; bỏ `VN`,
  `múi giờ +7`.
- Số nghìn: chấm (`2.016`); thập phân: phẩy (`1,5`) trừ số phiên bản.
- `mùng 1`, `rằm` viết thường giữa câu; tiêu đề thông báo
  `Mùng 1 âm lịch`, `Rằm âm lịch` (số, không chữ "một").

### Độ dài

- Nút: ≤ 24 ký tự, động từ + tân ngữ ngắn (`Xem cung theo việc`).
- Tiêu đề mục: ≤ 36 ký tự; phần giải thích đưa xuống dòng phụ.
- Nhãn ô cung/thẻ: cho ellipsis nhưng phải có semantics đọc đủ.

## Ưu tiên sửa đề xuất (khi chủ nhân duyệt, ngoài phạm vi lượt này)

1. Chú thích Lịch + viên thuốc widget + Giờ hoàng đạo thống nhất
   (điểm chủ nhân chỉ, chạm ít file, nhưng chờ đội widget v2-08 commit
   xong để tránh xung đột).
2. Huỷ→Hủy, `...`→`…`, Vd→Ví dụ, 23h→23:00 (sửa cơ học, an toàn).
3. Chọn một tên luận/diễn giải AI + một tên Nhắc việc, sửa đồng loạt.
4. Dọn ngôn ngữ nội bộ/Anh ở Credits, Cài đặt, Tarot deck picker,
   Tử Vi/Kỳ Môn (đợt 1/2).
5. Chốt hoa thường thứ trong tuần + TOÀN HOA, rồi mới sửa hàng loạt
   (14 chuỗi thứ + 7 chuỗi toàn hoa).
