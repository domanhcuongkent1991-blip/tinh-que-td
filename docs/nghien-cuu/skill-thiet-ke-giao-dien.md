# Nghiên cứu skill thiết kế giao diện cho phong cách A giấy dó ấm (12/12/2026)

Chủ nhân duyệt phong cách A (mẫu `docs/nghien-cuu/giao-dien-moi/`) và hỏi có cần nạp
thêm skill thiết kế giao diện không. Chỉ nghiên cứu + đề xuất, chưa cài, chưa code.

## Kết luận ngắn

**Không cần nạp thêm skill ngoài.** Skill hiện có phủ đủ nguyên tắc; phần thiếu là
token/quy tắc riêng của phong cách A, thứ không skill ngoài nào có. Đề xuất **tự viết
một skill nội bộ mỏng `tinh-que-giay-do`** từ mẫu đã duyệt (đúng luật 3 lần: việc áp
giao diện sẽ lặp qua nhiều làn/module) và dùng nó làm chuẩn khi code.

## 1. Skill hiện có phủ được gì, thiếu gì

| Nhu cầu áp giao diện A | Đã có | Thiếu |
|---|---|---|
| Nguyên tắc UX, thứ tự ưu tiên, tương phản ≥4,5:1, vùng chạm 44px, bottom nav ≤5 | `uxui_pro_max` (10 nhóm quy tắc, ~130 quy tắc WCAG/Material/HIG, `references/pro-rules.md` cho app native/Flutter, tra cứu stack `flutter`) | — |
| Bảng màu/cặp font tham khảo, xuất token | `uxui_pro_max` kho 194 bảng màu, 74 cặp font, `--tokens dtcg/css` | Token giấy dó cụ thể của mẫu A (phải tự chốt, xem mục 3) |
| Chuyển động | `motion-designer` trong kho + nhóm Animation của uxui | Token thời lượng riêng cho app (chốt trong skill nội bộ) |
| Biểu tượng/icon | `logo-design` vừa nạp, icon mặt trời bát quái đã áp | — |
| Responsive 320dp, cỡ chữ 1,3×, bố cục ô không phụ thuộc cỡ chữ hệ thống | Bài học nội bộ đã ghi (FittedBox, textScaler, test 320dp) từ chuyến Kỳ Môn | Chưa đóng gói thành checklist dùng lại cho mọi màn |
| Accessibility Flutter (semantics, nhãn đọc màn hình) | Nguyên tắc chung trong uxui | Checklist semantics riêng Flutter; `accessibility-testing` trong kho là web/axe, đã đánh dấu lệch nền tảng trong KHO-SKILL-LOG |
| Component spec từng màn Tinh Quẻ | Mẫu A 3 màn hình | Spec cho các màn còn lại (Tarot, Tử Vi, Kỳ Môn, Lịch, Cài đặt, Lịch sử) — việc của làn code, không skill ngoài nào làm thay |

Hiện trạng code thuận lợi: `lib/core/theme/app_theme.dart` (254 dòng) đã tập trung
token màu + TextTheme Material 3, cấm hardcode hex trong widget; toàn app chỉ còn
54 chỗ `Color(0x...)` nằm trong 3 file (theme, lá số Tử Vi, ô cung Kỳ Môn). Đổi giao
diện chủ yếu là thay token + bố cục trang chủ, không phải viết lại từng màn.

## 2. Ứng viên skill ngoài đã xét

| Ứng viên | Giấy phép/bảo trì | Đánh giá |
|---|---|---|
| `design-system` (nextlevelbuilder, skill anh em của uxui_pro_max) | MIT, repo lớn, bảo trì tốt | Token 3 lớp nhưng xuất CSS variables/Tailwind cho web + slide; Flutter dùng ThemeData/ThemeExtension nên phần dùng được chỉ là ý tưởng 3 lớp, đã biết. Script Node cần rà soát riêng. **Không nạp** — trùng uxui, lệch nền tảng |
| `material-3` (hamen/material-3-skill) | MIT, ~1,4k sao | Compose-first, Flutter là đường phụ; token md.sys đã có trong Material 3 của Flutter. **Không nạp** |
| `flutter-design` (m3taz-ahmed/aizee), `flutter-ui` (adrigm06) | Chưa rõ giấy phép/bảo trì từ trang tổng hợp; cài qua npx | Nội dung Material 3 token/responsive/accessibility trùng uxui_pro_max + pro-rules. Nạp thêm là trùng lặp đúng thứ đợt dọn kho 12/12 vừa loại bỏ. **Không nạp** |
| `flutter-ui-design` (thiennc-tesoglobal/flutter-skills) | BSD-3-Clause, repo nhỏ, cập nhật ~3 tháng trước | Hướng "art direction, tránh giao diện generic, bằng chứng hình ảnh" gần nhất với nhu cầu, nhưng vẫn trùng nguyên tắc uxui; chỉ đáng cân nhắc nếu sau này thấy thiếu. Ứng viên dự phòng duy nhất, nạp chọn lẻ 1 file sau audit nếu cần |
| Skill accessibility Flutter riêng | — | Chưa thấy ứng viên nổi bật đáng tin hơn checklist tự viết trong skill nội bộ |

Rủi ro chung khi nạp thêm: kho skill vừa dọn trùng 12/12/2026, quy tắc đã chốt
"chưa nạp thêm skill/plugin ngoài cho tới khi có quyết mới; cần thì nạp chọn lẻ sau
rà soát an toàn". Nghiên cứu này không tìm thấy khoảng trống nào skill ngoài lấp được
mà skill hiện có + skill nội bộ không lấp được rẻ hơn.

## 3. Đề xuất: skill nội bộ `tinh-que-giay-do`

Viết mỏng (1 file SKILL.md, ~150–200 dòng) tại `~/workspace/custom-skills/`, nội dung:

- **Token màu A chốt cứng:** nền giấy `#F3E9D2`, thẻ `#FBF6E9`, chữ nâu mực
  `#3B2A1A`, nhấn đỏ son `#B33A2B`, vàng nghệ `#C08A2D`. Tương phản đo thật
  12/12/2026: chữ nâu trên nền 11,36:1, trên thẻ 12,7:1; đỏ son trên nền 4,89:1,
  trên thẻ 5,47:1, chữ trắng trên đỏ son 5,9:1 — đều đạt AA. **Vàng nghệ chỉ
  2,52:1 trên nền, 2,81:1 trên thẻ: cấm dùng làm chữ nhỏ**, chỉ trang trí/đường
  kẻ/biểu tượng lớn.
- **Phông chữ:** mẫu dùng Noto Serif (tiêu đề) + Noto Sans (nội dung), OFL, đủ
  tiếng Việt. App hiện dùng Cormorant + Inter. Chốt một trong hai khi bắt đầu làn
  0; đổi phông phải kiểm glyph tiếng Việt + dung lượng gói phông + Credits.
- **Khoảng cách/bo góc/vùng chạm:** thang 4/8/16/24, bo góc thẻ, vùng chạm ≥44dp,
  thanh dưới 4 mục theo mẫu (Trang chủ, Lịch, Lịch sử, Cài đặt) — lưu ý module
  Lịch đang đề xuất thanh 5 tab, hai thiết kế cần khớp nhau trước khi code nav.
- **Checklist bắt buộc mỗi màn:** 320dp + cỡ chữ 1,3× không tràn, tương phản
  ≥4,5:1, semantics cho nút icon, đối chiếu ảnh mẫu A, không hardcode hex ngoài
  theme.
- **Vùng cấm đổi bố cục:** lá số Tử Vi (12 cung, nền vàng nhạt hợp sẵn tông A) và
  bàn Kỳ Môn (9 cung) chỉ đổi màu khung/chữ theo token, giữ nguyên bố cục ô, cỡ
  chữ tự co và test hiện có; ảnh bộ bài Tarot giữ nguyên.

## 4. Kế hoạch áp giao diện A theo làn

| Làn | Việc | Ước lượng |
|---|---|---|
| 0 | Viết skill nội bộ + token vào `app_theme.dart` (thay palette tím đêm/gradient), chốt phông chữ, test tương phản ghim số | 1–2 buổi |
| 1 | Trang chủ mới theo mẫu (thẻ Hôm nay + lưới 5 module) + thanh điều hướng dưới | 2–3 buổi |
| 2 | Kinh Dịch + Tarot đổi token/component theo A | 2–3 buổi |
| 3 | Tử Vi + Kỳ Môn chỉ đổi màu khung, giữ bố cục ô; đối chiếu lá số/bàn với web như cổng cũ | 1–2 buổi |
| 4 | Module Lịch sinh ra dùng luôn A (gộp vào đợt 1 của module Lịch, không làm hai lần) | tính trong module Lịch |
| Cuối | Tích hợp, soát bug độc lập, kiểm điện thoại thật, đối chiếu mẫu A từng màn | 1–2 buổi |

Tổng khoảng **7–12 buổi** không tính module Lịch. Chế độ tối phong cách B làm sau
nếu chủ nhân muốn, dùng chung bố cục nên rẻ. Rủi ro chính: phông chữ mới thiếu glyph
hoặc nặng gói; vàng nghệ bị dùng làm chữ nhỏ (đã cấm trong skill); nav 4 mục của
mẫu A lệch đề xuất 5 tab của module Lịch — chốt một lần trước làn 1.
