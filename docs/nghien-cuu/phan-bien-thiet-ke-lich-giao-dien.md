# Phản biện thiết kế module Lịch + giao diện giấy dó A (làn B, 12/12/2026)

Đội phản biện độc lập, theo lệnh chủ nhân 16:00: phản biện TRƯỚC khi code.
Chưa viết dòng code giao diện nào; không sửa code, không commit.

Tài liệu/code đã đối chiếu: `nghien-cuu-module-lich.md`,
`giao-dien-moi/README.md` + 3 ảnh mẫu A (trang chủ, lịch ngày, xem trước),
`skill-thiet-ke-giao-dien.md`, `lib/core/theme/app_theme.dart`,
`lib/core/nav/main_shell.dart`, `lib/app.dart`, appbar 4 module,
`lib/kinhdich/logic/lunar_service.dart`, test `theme_test.dart`,
`main_shell_nav_test.dart`, `font_glyph_test.dart`. Tương phản đo lại bằng
công thức WCAG; glyph Noto kiểm bằng fontTools trên bản Noto có sẵn ở máy.

Mức nghiêm trọng: **CHẶN** = phải chốt trước khi code (code trước sẽ phải
làm lại hoặc sinh lỗi người dùng thấy); **Cao** = sửa trong thiết kế đợt 1;
**Trung/Thấp** = ghi nhận, xử lý khi code/kiểm.

## Kết luận ngắn

Hướng tổng thể đúng (giấy dó A, 5 tab module, Lịch thay Lịch sử ở thanh
dưới, tuần thứ Hai, engine tự viết từ công thức). Nhưng có **7 điểm CHẶN**
chưa chốt, trong đó 3 điểm là mâu thuẫn ngay trong tài liệu đã duyệt
(mẫu A vẽ thanh 4 mục có Trang chủ/Cài đặt nhưng quyết là 5 tab module;
mẫu chi tiết ngày phóng to ngày ÂM nhưng đặc tả ghi số DƯƠNG rất to;
mẫu dùng vàng nghệ làm chữ nhỏ đúng điều token cấm). Code ngay theo quyết
giao việc sẽ phải tự đoán 7 chỗ này — mỗi đội đoán một kiểu.

## Bảng điểm CHẶN phải chốt trước code

| # | Điểm chặn | Đề xuất chốt |
|---|---|---|
| C1 | "Trang chủ theo mẫu A" nằm ở đâu khi thanh 5 tab không có Trang chủ và mở app vào Lịch? | Bỏ trang chủ lưới module; màn Lịch tháng gánh vai trò trang đầu (thẻ Hôm nay trên đầu lưới tháng). Hoặc giữ trang chủ thì phải bỏ 1 tab module — không đề xuất |
| C2 | Cài đặt vào bằng đâu? Hiện chỉ có biểu tượng ở appbar Kinh Dịch; quyết chỉ nói Lịch sử góc phải | Hai biểu tượng góc phải (Lịch sử + Cài đặt) trên appbar mọi tab, hoặc Cài đặt nằm trong màn Lịch sử. Chốt một |
| C3 | Chế độ tối: app đang theo hệ thống (dark "Đêm huyền bí"); giấy dó là sáng | Đợt này ép sáng giấy dó toàn app + ghi rõ chế độ tối (phong cách B) là đợt sau; hoặc giữ dark cũ song song. Không để mặc định hệ thống tự chọn giữa hai nhận diện |
| C4 | Chi tiết ngày phóng to số ÂM (mẫu) hay số DƯƠNG (đặc tả mục 7)? | Số ÂM to như mẫu (lịch vạn niên, khác biệt với lịch máy), dương rõ ở dòng trên; sửa đặc tả theo mẫu đã duyệt |
| C5 | Hoàng/hắc đạo theo tháng âm hay tháng tiết (nghiên cứu mục 1: "phải chốt trước khi code") | Tháng âm khớp lịch phổ thông, ghi quy ước trong app + vector đối chiếu chốt 1 nguồn |
| C6 | Nhãn chấm ngày: mẫu chip xanh "Ngày tốt", nghiên cứu chốt 3 mức "Nên cân nhắc/Bình thường/Nên tránh" không điểm số, thuật toán chấm chưa định nghĩa | Định nghĩa thuật toán + nhãn duy nhất trước khi vẽ chip; chưa có thuật toán thì đợt 1 chỉ hiện hoàng/hắc + lý do, không chip tốt/xấu |
| C7 | Phông Noto lấy từ đâu (repo chưa có, cấm tải mạng tùy tiện) và bỏ Cormorant+Inter hay giữ cả hai? | Chốt nguồn file + giấy phép OFL kèm theo + Credits; đo dung lượng (xem mục 6) trước khi nạp |

## 1. Điều hướng 5 tab, mở vào Lịch

**1.1 (CHẶN = C1) Mẫu A và quyết 5 tab là hai thiết kế khác nhau.**
Mẫu A: thanh dưới 4 mục Trang chủ | Lịch | Lịch sử | Cài đặt, trang chủ có
thẻ Hôm nay + lưới 5 module. Quyết: thanh 5 tab Lịch | Kinh Dịch | Tarot |
Tử Vi | Kỳ Môn, mở vào Lịch, Lịch sử thành biểu tượng góc phải. Hệ quả:
"trang chủ theo mẫu A" không còn chỗ đứng; lưới module trên trang chủ trùng
chức năng thanh tab. Kinh Dịch hiện tại cũng đang đóng vai trang chủ một
phần (hộp Gieo quẻ + card Tarot/Tử Vi trong `home_page.dart`) — giữ nguyên
bố cục module cũ thì card đó vẫn trỏ chéo module, chấp nhận được, nhưng
phải nói rõ là giữ, tránh đội code tự "dọn" theo mẫu.
*Sửa:* chốt C1 như bảng trên; thẻ Hôm nay của mẫu chuyển lên đầu màn Lịch
tháng (đúng chỗ người dùng mở app thấy đầu tiên), không dựng trang chủ riêng.

**1.2 (CHẶN = C2) Cài đặt sắp bị chôn sâu hơn.** Bằng chứng: biểu tượng
Cài đặt chỉ có ở appbar Kinh Dịch (`home_page.dart:24-30`); Tarot góc phải
là chọn bộ bài, Tử Vi/Kỳ Môn không có. Mở app vào Lịch + Lịch sử góc phải
mà không nói Cài đặt thì người dùng phải mò sang tab Kinh Dịch mới đổi
được khóa API — đúng thứ cần khi luận giải AI lỗi.
*Sửa:* chốt C2. Nếu hai biểu tượng góc phải mọi tab: appbar Tử Vi lá số đã
có 5 nút (zoom×3, chụp, sửa) — thêm 2 nữa là tràn 320dp; nên chỉ đặt ở
appbar 5 màn gốc của tab, màn con giữ nguyên.

**1.3 (Cao) "Lịch sử góc phải" chưa định nghĩa phạm vi + hành vi back.**
Hiện Lịch sử là branch tab (`/lichsu` trong shell, giữ trạng thái khi đổi
tab). Chuyển thành route đẩy lên (`push`) thì back quay về tab đang đứng —
tốt hơn — nhưng mất giữ trạng thái cuộn/lọc, và test/điều hướng sâu nào
trỏ `/lichsu` phải rà lại. Lịch sử cũng chứa lịch sử cả 4 module; biểu
tượng đồng hồ ở tab Tarot dễ hiểu nhầm là lịch sử riêng Tarot.
*Sửa:* ghi rõ: biểu tượng ở 5 màn gốc, mở route đẩy, tiêu đề "Lịch sử"
chung; tooltip/semantics "Lịch sử xem quẻ".

**1.4 (Trung) Mở vào Lịch đổi thói quen + initialLocation.** Hiện
`initialLocation: '/kinhdich'` (`app.dart:24`). Đổi sang `/lich` đơn giản,
nhưng: (a) người dùng cũ quen gieo quẻ ngay; (b) widget/deep link mở chi
tiết ngày phải đi qua FirstLaunchGate (gate nằm trên router) — lần đầu bấm
widget sẽ gặp màn đồng ý, cần hành vi rõ; (c) khôi phục trạng thái sau khi
hệ thống giết app: go_router không tự nhớ tab cuối, mở lại luôn về Lịch —
chấp nhận được nếu chủ đích, ghi vào thiết kế.
*Sửa:* ghi 3 hành vi trên thành quyết, test initial route.

**1.5 (Thấp) Icon Lịch vs Lịch sử giống nhau** (calendar vs history-clock)
đặt cùng màn (tab Lịch + biểu tượng góc phải) dễ bấm nhầm; nhãn "Lịch" là
tiền tố của "Lịch sử" cũng gây nhầm khi đọc màn hình. *Sửa:* icon Lịch
dùng dạng tờ lịch có số ngày, Lịch sử giữ đồng hồ; semantics phân biệt rõ.

**1.6 (Trung) Nhãn tab đổi tập hợp:** bỏ "Lịch sử", thêm "Lịch" — nhãn dài
nhất vẫn "Kinh Dịch" nên cơ chế tự co chữ hiện tại (`main_shell.dart`,
đã xử lý 320dp + 1,3×) còn nguyên giá trị; nhưng số đo trong comment dựa
phông Inter — đổi Noto Sans phải đo lại và cập nhật test
`main_shell_nav_test.dart` (đang ghim "Lịch sử" mục 4). Không chặn, nhưng
là việc bắt buộc đi kèm đổi phông (mục 6).

## 2. Bố cục tháng + chi tiết ngày

**2.1 (Cao) Ô ngày 320dp dưới ngưỡng chạm 44dp.** Lưới 7 cột, lề trang
16dp×2 → ô ≈41dp; lề 12dp → ≈42,3dp. Đặc tả đã biết ô ~43dp nhưng chưa
chốt cách xử lý: vùng chạm <44dp là vi phạm checklist skill thiết kế
(≥44dp) và người lớn tuổi bấm nhầm ngày kề. Chiều cao ô xếp dọc số dương
+ số âm nhỏ + hàng dấu: ở cỡ chữ 1,3×, dương 16sp→20,8, âm 11sp→14,3,
cộng dấu ≈64–70dp/ô; tháng 6 tuần = 384–420dp riêng lưới, cộng thẻ Hôm
nay (nếu theo C1), tiêu đề tháng, thẻ tóm tắt ngày chọn, thanh tab →
vượt chiều cao máy nhỏ, phải cuộn — cuộn thì thẻ tóm tắt dưới lưới bị
khuất đúng lúc chạm ngày.
*Sửa:* chốt trong thiết kế: lề ngang lưới 8–12dp, ô cao cố định không
phụ thuộc cỡ chữ hệ thống (số dương/âm dùng FittedBox hoặc kẹp textScaler
như bài học Kỳ Môn), chạm ô chỉ chọn ngày + cập nhật thẻ tóm tắt dính
(sticky) hoặc hiện ngay dưới lưới trong tầm nhìn; chạm lần hai/nút "Xem
chi tiết" mới mở chi tiết. Test 320dp + 1,3× cho cả tháng 6 tuần (vd
tháng bắt đầu Chủ nhật) là cổng bắt buộc.

**2.2 (Cao) Hàng dấu ● hoàng đạo / ○ hắc đạo / ▲ sự kiện / ★ lễ quá tải
kênh mã hóa.** Bốn ký hiệu nhỏ trong ô 41dp ở 1,3× gần như không phân biệt
được; ●/○ chỉ khác đặc/rỗng — người khiếm thị màu và máy đọc màn hình
không nhận được nếu không có semantics từng ô ("12 tháng 12, 24 tháng 10
âm, hoàng đạo, có lễ"). Đỏ son đồng thời dùng cho Chủ nhật, ngày lễ, nhấn
chính, hắc đạo(?) → một màu nhiều nghĩa.
*Sửa:* giảm dấu trong ô còn tối đa 2 (chấm hoàng/hắc + chấm lễ/sự kiện
gộp), chi tiết để thẻ tóm tắt; gán màu theo nghĩa cố định ghi trong
token; semantics đầy đủ cho từng ô; không dựa màu đơn độc (đã có trong
đặc tả, giữ).

**2.3 (CHẶN = C4) Số to ÂM hay DƯƠNG mâu thuẫn mẫu ↔ đặc tả.** Mẫu chi
tiết: "24" âm rất to đỏ son, dương ở dòng eyebrow. Đặc tả mục 7: "số
dương rất to". Hai đội code theo hai nguồn sẽ ra hai màn khác nhau.
*Sửa:* chốt C4 (đề xuất theo mẫu đã duyệt: âm to).

**2.4 (Cao) Mẫu chi tiết thiếu phần lớn nội dung đặc tả + có nút của đợt
sau.** Mẫu chỉ có: âm lịch/can chi/trực/sao, việc nên–tránh, giờ hoàng
đạo, nút "Đặt lịch báo cho ngày này" (đợt 2). Đặc tả còn: chip hoàng/hắc
ghi chữ (mẫu chỉ ngầm qua "Sao Thanh Long" — người dùng thường không biết
Thanh Long là hoàng đạo), tuổi xung, hướng xuất hành, tứ trụ, tiết khí +
đếm ngược, ngày kỵ, lễ, đếm ngược Tết, đổi âm↔dương. Nhồi đủ là màn cuộn
dài 2–3 màn hình; nút lịch báo đợt 1 chưa có chức năng → nút chết hoặc
phải ẩn.
*Sửa:* thiết kế chi tiết theo thứ tự ưu tiên cuộn: khối ngày + chip
hoàng/hắc chữ rõ → giờ hoàng đạo (giờ đang chạy tô đậm) → nên/tránh theo
trực → hướng + tuổi xung → kỵ/lễ/tiết khí/Tết → tứ trụ dòng phụ → đổi
âm↔dương. Nút lịch báo chỉ xuất hiện từ đợt 2; đợt 1 không vẽ nút chết.

**2.5 (Trung) "Việc nên làm / nên tránh" trong mẫu nghe như phán quyết
theo việc** (khai trương, động thổ…) trong khi xem ngày tốt theo việc là
đợt 4; đợt 1 chỉ có diễn giải nên/kiêng của 12 trực. Hiện như mẫu là hứa
quá dữ liệu có. *Sửa:* nhãn ghi rõ nguồn "Theo trực Kiến (tham khảo)" và
danh sách lấy từ diễn giải trực, không tự chế theo việc.

**2.6 (Trung) Đổi âm↔dương nhanh chưa có bố cục + ca biên:** tháng nhuận
(chọn tháng nhuận thế nào), ngày 30 tháng thiếu, năm ngoài 1900–2100,
nhập ngày dương không tồn tại (31/2). *Sửa:* form 2 chiều có chọn nhuận,
báo lỗi tại chỗ, kẹp phạm vi năm ghi rõ.

**2.7 (Thấp) Vuốt đổi tháng** chưa nhắc: vuốt ngang trên lưới dễ xung đột
cuộn dọc + chạm chọn ngày. *Sửa:* nút ‹ › + nút Hôm nay là chính; vuốt
là phụ, test không nuốt chạm.

## 3. Widget 4×2 + 2×2

**3.1 (Cao) Ảnh chụp dữ liệu 60–90 ngày hết hạn im lặng.** Widget đọc dữ
liệu Dart ghi sẵn; người dùng không mở app >90 ngày (hoặc đổi múi giờ, đi
nước ngoài) widget hiện "Mở Tinh Quẻ để cập nhật" — đúng thiết kế, nhưng
90 ngày là dài: lễ nghỉ bù, sự kiện thêm sau không vào widget; ngắn hơn
thì mau hết hạn. Chưa chốt: ghi lại khi nào (mỗi lần mở app? mỗi lần sửa
sự kiện?), dung lượng, định dạng có phiên bản để nâng cấp không vỡ.
*Sửa:* chốt chu kỳ ghi (mở app + sửa sự kiện + sau boot), schema có
version, 30 ngày là đủ cân bằng; ghi rõ trong thiết kế.

**3.2 (Cao) "Giờ hoàng đạo đang chạy" trên widget không khớp nhịp cập
nhật 30 phút.** Giờ chi đổi ở giờ lẻ (23,1,3…), cập nhật tối thiểu 30
phút của hệ thống không đảm bảo đúng mốc; ColorOS còn có thể trì hoãn
thêm. Widget tô đậm giờ tốt đã qua là sai thông tin.
*Sửa:* widget chỉ liệt kê giờ tốt trong ngày, không tô "đang chạy"; hoặc
đặt alarm riêng mốc đổi giờ chi (tốn pin/quyền). Đề xuất bỏ tô đậm trên
widget, giữ trong app.

**3.3 (Trung) Hai flavor test/prod + launcher realme.** App có bản test
và chính; widget provider khai trong manifest sẽ xuất hiện 2 widget giống
hệt tên khi cài cả hai — người dùng chọn nhầm bản test dữ liệu cũ. Kéo
giãn trên launcher ColorOS theo lưới ô riêng, 4×2 danh nghĩa có thể bị
cắt chữ. *Sửa:* tên widget phân biệt flavor khi debug/test; kiểm thật
realme 8 Pro cả 2 kích thước + nền tối của launcher (widget giấy dó sáng
trên hình nền tối vẫn phải đọc được — viền/nền thẻ riêng, không trong suốt
hoàn toàn).

**3.4 (Trung) Bấm widget mở chi tiết hôm nay:** cold start + FirstLaunchGate
+ ngày qua nửa đêm giữa lúc vẽ widget và lúc bấm. *Sửa:* extra mang ngày
của widget, app mở đúng ngày đó (không tự nhảy hôm nay mới) và ghi rõ.

## 4. Lịch báo ColorOS / realme

**4.1 (Cao) Alarm không chính xác có thể trễ nhiều giờ trong Doze** —
nghiên cứu đã đúng khi tránh exact alarm, nhưng hệ quả chưa nói thẳng với
người dùng: nhắc giỗ 7:00 có thể kêu 9–10:00 trên máy khóa qua đêm, nhất
là ColorOS đóng băng nền. Màn hướng dẫn "Để báo không bị trễ" là bắt
buộc, không phải phụ; và phải đo thật qua đêm trên realme 8 Pro trước khi
hứa tính năng (đã có trong nghiên cứu, nâng thành cổng nghiệm thu).
*Sửa:* cân nhắc `setAndAllowWhileIdle` không chính xác vẫn qua Doze tốt
hơn alarm thường mà không cần quyền exact; ghi độ trễ chấp nhận được
(vd ≤30 phút) làm tiêu chí test.

**4.2 (Cao) Quy ước lặp âm chưa chốt** (giỗ 30 gặp tháng 29; tháng nhuận
báo tháng thường/cả hai; rằm tháng thiếu) — phỏng vấn câu 5 chưa có đáp.
Code đặt báo trước khi chốt là làm lại logic sinh mốc.
*Sửa:* chốt cùng đợt phỏng vấn; mặc định đề xuất trong nghiên cứu là hợp lý.

**4.3 (Trung) Quyền + vòng đời:** POST_NOTIFICATIONS xin lúc tạo nhắc đầu
(đúng), nhưng từ chối rồi thì nhắc "đã đặt" mà không kêu — UI phải hiện
trạng thái quyền ngay trong danh sách báo. Boot receiver đặt lại mốc:
ColorOS chặn autostart thì boot receiver cũng không chạy nếu app chưa
được cấp tự khởi động — hướng dẫn phải gồm mục này. Đổi múi giờ/đồng hồ
hệ thống: mốc đã đặt lệch. *Sửa:* hiện trạng thái quyền + autostart trong
màn lịch báo; nghe TIMEZONE_CHANGED/TIME_SET đặt lại mốc.

**4.4 (Thấp) Nhắc trước 1 ngày + đúng ngày** sinh 2 mốc/sự kiện/năm, nhân
2–3 năm đặt sẵn = hàng trăm alarm nếu nhiều giỗ; AlarmManager chịu được
nhưng danh sách phải quản lý hủy/sửa đồng bộ DB. *Sửa:* chỉ đặt sẵn 12
tháng, bổ sung khi mở app (đủ cho giỗ hằng năm, nhẹ hơn 2–3 năm).

## 5. Tương phản giấy dó (đo lại 12/12/2026)

Số đo khớp tài liệu skill: nâu mực/nền 11,36:1, nâu/thẻ 12,70:1, đỏ
son/nền 4,89:1, đỏ son/thẻ 5,47:1, trắng/đỏ son 5,90:1 — đạt AA.
Vàng nghệ/nền 2,52:1, /thẻ 2,81:1 — chỉ trang trí, đã cấm chữ nhỏ.

**5.1 (Cao) Mẫu A vi phạm chính luật vàng nghệ:** dòng eyebrow "HÔM NAY —
THỨ BẢY 12/12/2026" và "THỨ BẢY · 12 THÁNG 12 NĂM 2026" trong mẫu là chữ
nhỏ màu vàng nghệ (~2,5:1). Đội code chép mẫu nguyên văn sẽ sinh lỗi
tương phản hàng loạt. *Sửa:* eyebrow đổi nâu mực hoặc đỏ son; vàng nghệ
chỉ đường kẻ/icon lớn/viền. Ghi vào token + test tương phản ghim cặp màu
được phép dùng cho chữ.

**5.2 (Cao) Màu chữ phụ và màu xanh "Ngày tốt" chưa có token.** Mẫu dùng
chữ phụ nâu xám (ước ~#7A6A55 → 4,33:1 trên nền, dưới AA cho chữ nhỏ;
nhạt hơn #8A7A63 → 3,45:1) và chip xanh lá (~#2E7D5B, trắng trên xanh
5,00:1 đạt, xanh trên thẻ 4,63:1 đạt) — cả hai không nằm trong bảng token
5 màu đã chốt. *Sửa:* bổ sung token chữ phụ đạt ≥4,5:1 trên cả nền và thẻ
(vd nâu phụ đậm hơn, đo ghim số) + token xanh tốt/xấu nếu giữ chip (phụ
thuộc C6); cấm lấy màu từ ảnh mẫu bằng mắt.

**5.3 (Trung) Chỉ báo tab chọn + viền thẻ:** indicator vàng nghệ alpha
thấp trên giấy gần như không thấy — affordance chọn tab dựa thêm vào màu
chữ/icon đỏ son (đạt 4,89:1) nên chấp nhận được nếu icon+nhãn cùng đổi
màu; viền thẻ nâu nhạt trên nền giấy tương phản thấp là trang trí, ok.
*Sửa:* indicator dùng đỏ son alpha hoặc vàng nghệ đậm hơn, kiểm bằng mắt
trên máy thật ngoài trời.

**5.4 (CHẶN = C3) Chế độ tối chưa quyết** (xem bảng chặn). Thêm: ảnh bộ
bài Tarot, lá số, bàn Kỳ Môn trên nền giấy sáng ổn; nhưng nếu giữ dark cũ
song song thì mọi màn Lịch mới phải có bản dark — gấp đôi kiểm tương phản.
Ép sáng đợt này rẻ và nhất quán với icon; rủi ro chói ban đêm ghi nhận,
phong cách B làm sau dùng chung bố cục.

## 6. Phông Noto offline

**6.1 (CHẶN = C7) Nguồn file + dung lượng.** Repo chỉ có Cormorant +
Inter (variable, tổng ~1,45 MB). Máy này có sẵn Noto Serif/Sans tĩnh ở
`/usr/share/fonts/truetype/noto/` — kiểm fontTools: Regular/Bold cả hai
họ **đủ glyph tiếng Việt** (ăâđêôơư + toàn bộ dấu thanh + ₫). Nhưng đó là
phông của máy ảo, không phải kho offline của dự án: lấy dùng phải kèm
giấy phép OFL + ghi Credits, và chốt ai cấp file chuẩn. Dung lượng tĩnh:
Serif Regular+SemiBold+Bold ≈1,82 MB, Sans ≈1,55 MB → +3,4 MB nếu giữ
cả Cormorant/Inter; thay hẳn thì net +~1,9 MB. Variable font Noto nhẹ
hơn nhưng máy không có sẵn bản variable.
*Sửa:* chốt: thay hẳn (bỏ Cormorant/Inter, cập nhật Credits + test glyph)
hay giữ song song; ưu tiên xin/cấp bản variable từ nguồn OFL chính thức
qua kênh duyệt, không tải tùy tiện; chỉ nạp weight thật dùng (Regular +
Bold, SemiBold nếu tiêu đề cần).

**6.2 (Cao) Đổi phông đổi mọi số đo bố cục đã ghim:** nhãn tab (1.6), ô
cung Tử Vi/Kỳ Môn chữ tự co (metric Noto Serif rộng hơn Cormorant), test
golden/glyph hiện tại ghim Cormorant+Inter. *Sửa:* đổi phông là một chuyến
riêng có test 320dp/1,3× toàn màn + đối chiếu lá số/bàn, không gộp im
lặng vào chuyến token màu.

**6.3 (Thấp)** Noto Sans cho số lịch: số tabular? Kiểm số 1–31 thẳng cột
trong lưới tháng; nếu số proportional, lưới lệch nhẹ. *Sửa:* bật
fontFeatures tabularFigures cho ô ngày nếu phông hỗ trợ.

## 7. Vùng cấm Tử Vi / Kỳ Môn

**7.1 (Cao) "Chỉ đổi nền/theme chung" không tự động an toàn.** Hardcode
màu còn 13 chỗ ở `la_so_page.dart`, 21 chỗ ở `o_cung_kymon.dart` (đếm
12/12). Nền giấy dó sáng gần tông vàng nhạt lá số nên ít rủi ro, nhưng:
chữ sao màu ngũ hành đo tương phản trên nền cũ chưa chắc đạt trên thẻ
`#FBF6E9`; ô cung Kỳ Môn có nền màu riêng đặt trên giấy có thể chói/lệch
tông; gradient nền cũ bỏ đi thì các màn dựa gradient phân tầng mất lớp.
*Sửa:* đợt token chỉ đổi theme, sau đó đối chiếu mắt + đo tương phản chữ
sao/ô cung trên nền mới, cổng đối chiếu web lá số/bàn giữ nguyên như cũ;
không sửa bố cục ô trong chuyến này (đúng vùng cấm).

**7.2 (Trung) Theme test ghim palette cũ** (`theme_test.dart` expect
`#0F0F23`, `#7C3AED`…) — đổi token phải sửa test cùng chuyến và bổ sung
test tương phản cặp token, tránh test xanh giả vì sửa expect theo code
mà không ghim số tương phản.

## 8. Rủi ro dữ liệu lịch

**8.1 (CHẶN = C5) Tháng âm vs tháng tiết cho hoàng/hắc đạo** — bất đồng
nguồn thật, khác nhau vài ngày quanh giao tiết, đôi khi đảo hoàng↔hắc.
Chưa chốt thì engine làn A và UI làn B có thể hiểu khác nhau, vector kiểm
không có chuẩn. *Sửa:* chốt C5 + ghi quy ước trong app (màn chi tiết dòng
nhỏ) + bộ vector ngày biên giao tiết đối chiếu nguồn đã chọn.

**8.2 (CHẶN = C6) Thuật toán chấm ngày chưa tồn tại** nhưng mẫu đã có chip
"Ngày tốt" và thẻ Hôm nay hứa "Giờ tốt: Thìn, Tỵ, Mùi". Trọng số hoàng
đạo/trực/sao tốt/xấu/ngày kỵ cộng trừ ra sao chưa định nghĩa; nhãn 3 mức
trong nghiên cứu cũng chưa map với chip mẫu. *Sửa:* định nghĩa bảng quy
tắc minh bạch (liệt kê lý do, không điểm số) trước khi vẽ chip; hoặc đợt
1 bỏ chip, chỉ hiện hoàng/hắc + giờ tốt + lý do.

**8.3 (Cao) Hai hệ can chi dễ gây hiểu lầm:** vạn niên (năm đổi Tết) vs tứ
trụ (năm đổi Lập Xuân) — quanh Tết/Lập Xuân hai dòng năm khác nhau, người
dùng tưởng app sai. Kỳ Môn đổi ngày 23:00, lịch đổi 0:00 — cùng một tối
23:30, tab Lịch và tab Kỳ Môn nói hai ngày khác nhau. *Sửa:* dòng phụ ghi
rõ mốc ("Tứ trụ — năm đổi Lập Xuân"), chi tiết ngày có ghi chú quy ước
0:00; test ca 23:00–24:00 đối chiếu hai module.

**8.4 (Cao) Dữ liệu lễ nghỉ bù lỗi thời theo năm:** lễ cố định tính được,
nghỉ bù do Chính phủ công bố từng năm — dữ liệu cứng trong app sẽ sai sau
1–2 năm mà không ai nhớ cập nhật. *Sửa:* tách nhãn "ngày lễ" (tính được,
bền) khỏi "ngày nghỉ" (dữ liệu theo năm, ghi năm cập nhật trong app, có
mốc rà soát hằng năm); hết dữ liệu năm nào thì ẩn nhãn nghỉ, không đoán.

**8.5 (Trung) Phạm vi 1900–2100 + quy ước UTC+7 trước 1968** phải hiện
trong UI khi tra năm xa (đổi âm↔dương, vuốt tháng vượt biên). vnlunar
đang dùng qua `LunarService` có sẵn quy ước Tý khuya 23:00 theo setting —
module Lịch phải nói rõ có theo setting đó không (đề xuất: lịch dân dụng
đổi 0:00 cố định, không theo setting Tý, tránh ngày âm nhảy lúc 23:00
khác lịch treo tường).

**8.6 (Trung) Nguồn bảng phụ lệch nhau:** Tài thần (lệch vài can), sao
tốt/xấu giới hạn, diễn giải trực tự viết — cần ghi nguồn/mức chắc chắn
trong dữ liệu + nhãn "tham khảo" như Kỳ Môn đã làm; tuổi xung chỉ xét chi
phải ghi rõ để không hứa quá. Đếm ngược Tết: định nghĩa theo ngày âm
1/1 năm tới, hiện cả ngày dương của Tết.

**8.7 (Thấp) Tiết khí từ `ephemeris_lite`** độ chính xác phút chưa có
vector đối chiếu trong tài liệu; hiện giờ giao tiết sai vài phút ít hậu
quả nhưng nên có vector kiểm như nghiên cứu đã đề xuất.

## 9. Thứ tự xử lý đề xuất

1. Chủ nhân/điều phối chốt 7 điểm CHẶN (C1–C7) — gom một lần kèm đề xuất
   ở bảng trên.
2. Cập nhật đặc tả theo quyết (sửa mục 7 số âm to, token bổ sung chữ
   phụ/xanh, eyebrow bỏ vàng nghệ, phạm vi biểu tượng góc phải).
3. Mới code theo làn: token+phông (chuyến riêng, test tương phản/glyph/
   320dp) → điều hướng 5 tab → màn tháng/chi tiết nối engine.
4. Widget + lịch báo giữ đợt 2/3 như nghiên cứu; cổng test thật realme
   8 Pro (qua đêm, boot, kéo giãn widget) trước khi hứa.
