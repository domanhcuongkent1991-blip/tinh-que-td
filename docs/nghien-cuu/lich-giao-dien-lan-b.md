# Giao diện giấy dó + module Lịch — làn B (12/12/2026)

Căn cứ: mẫu A `giao-dien-moi/`, skill `tinh-que-giay-do`, phản biện
`phan-bien-thiet-ke-lich-giao-dien.md` (7 điểm chặn đã xử lý theo quyết
điều phối). Chưa commit.

## Quyết đã áp

- Bỏ trang chủ riêng: thẻ Hôm nay đầu màn Lịch tháng; thanh 5 tab
  Lịch | Kinh Dịch | Tarot | Tử Vi | Kỳ Môn, mở app vào Lịch.
- 2 biểu tượng góc phải (Lịch sử xem quẻ + Cài đặt) ở appbar 5 màn gốc;
  màn con giữ nguyên. Lịch sử/Cài đặt là route đẩy, back về tab đang đứng.
- Ép sáng giấy dó toàn app đợt này (`themeMode: light`, `AppTheme.dark()`
  tạm trả giấy dó sáng); phong cách B đêm chàm đợt sau.
- Chi tiết ngày: số ÂM to; chip 3 mức Tốt/Bình/Xấu kèm lý do + dòng
  tham khảo; không nút đặt lịch báo đợt này.
- Sửa vi phạm mẫu A: eyebrow bỏ vàng nghệ chữ nhỏ (nâu phụ #6B5636,
  5,78:1 nền / 6,47:1 thẻ), xanh tốt #256B4C (5,29/5,92:1); vàng nghệ
  chỉ đường kẻ/trang trí. Token ở `GiayDoColors` (ThemeExtension) +
  hằng số `AppTheme`, test tương phản ghim số đo.
- Ô tháng 320dp: cao cố định 54dp, kẹp textScaler 1,15 + FittedBox,
  tối đa 2 dấu/ô (●/○ hoàng-hắc + ★ lễ), semantics đủ dương/âm/
  hoàng-hắc/lễ/hôm nay; thẻ tóm tắt ngày chọn dính dưới lưới.
- Vùng cấm Tử Vi/Kỳ Môn: chỉ đổi màu khung qua theme, không sửa bố
  cục ô. Đo tương phản: lá số nền vàng nhạt riêng hợp giấy dó, chữ sao
  đỏ 5,32 / xanh dương 6,21 / xanh lá 4,65 đạt AA trên thẻ; cam
  #C26900 3,66, xám #6B7280 4,48, #9CA3AF 2,35 dưới AA chữ nhỏ (có sẵn
  trên nền lá số cũ, không do giấy dó — chờ mẫu duyệt riêng nếu sửa).
  Ô cung Kỳ Môn nền tối riêng, chữ sáng trên nền đó; khung ngoài giấy dó.

## Phông

Noto Serif + Noto Sans tĩnh Regular/SemiBold/Bold lấy từ phông hệ
thống trên máy (`/usr/share/fonts/truetype/noto`, fonts-noto-core),
OFL-1.1 (kiểm name table + copyright gói), đủ glyph tiếng Việt
(fontTools: ăâđêôơư + dấu chồng + ₫, không thiếu). Thay hẳn
Cormorant + Inter (file cũ vào thùng rác Muse, khôi phục 30 ngày).
Dung lượng: Noto 3.359.972 byte, cũ 1.449.468 byte, tăng ròng
~1,82 MiB. Credits giữ 15 mục, mục phông đổi sang Noto.

## Điểm nối engine

Engine làn A ở `lib/lich/lich.dart` (API `lich-api-lan-a.md`) — lưu ý
làn A đặt engine cùng cây `lib/lich/` chứ không phải `lib/features/lich/`
như brief ban đầu. Giao diện dùng model riêng
`lib/lich/model/lich_ngay.dart` (`LichNgay`/`LichEngine` hiển thị),
nối engine thật qua adapter duy nhất
`lib/lich/logic/lich_engine_lan_a.dart`. `LichEngineTam` (chỉ âm↔dương
vnlunar) còn làm fallback ô đệm ngoài 1900–2100 + test double.
Trường engine chưa cấp (nạp âm) để trống, giao diện tự ẩn mục.

Route: `/lich`, `/lich/ngay/:yyyy-MM-dd`, `/lichsu`, `/settings`.
