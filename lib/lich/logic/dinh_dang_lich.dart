/// Định dạng chữ ngày tháng tiếng Việt cho module Lịch.
library;

const _thuDayDu = [
  'thứ Hai',
  'thứ Ba',
  'thứ Tư',
  'thứ Năm',
  'thứ Sáu',
  'thứ Bảy',
  'Chủ nhật',
];

/// "thứ Bảy" / "Chủ nhật" (sentence case đã duyệt) từ [DateTime.weekday] (T2=1..CN=7).
String tenThu(DateTime d) => _thuDayDu[d.weekday - 1];

/// Hoa chữ đầu khi [tenThu] đứng đầu câu/tiêu đề ("Thứ Bảy…",
/// "Chủ nhật…"); giữa câu giữ nguyên dạng thường.
String hoaChuDau(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Nhãn cột tuần bắt đầu thứ Hai.
const nhanCotThu = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

/// "12 tháng 12 năm 2026".
String ngayDuongDayDu(DateTime d) => '${d.day} tháng ${d.month} năm ${d.year}';

/// "12/12/2026".
String ngayDuongNgan(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Phạm vi năm hiển thị đã chốt.
const namToiThieu = 1900;
const namToiDa = 2100;
