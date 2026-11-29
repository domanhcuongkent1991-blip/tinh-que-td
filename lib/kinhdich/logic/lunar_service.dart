import 'package:vnlunar/vnlunar.dart';

/// Kết quả quy đổi âm lịch cho một thời điểm.
class LunarInfo {
  const LunarInfo({
    required this.yearChiIndex,
    required this.month,
    required this.day,
    required this.leapMonth,
  });

  /// Chi của năm âm lịch (Tý=1...Hợi=12) — mốc Tết (default) hoặc Lập Xuân.
  final int yearChiIndex;

  /// Tháng âm lịch (số tháng thường — tháng nhuận dùng số tháng thường, doc 7.20).
  final int month;

  /// Ngày âm lịch.
  final int day;

  /// 0 nếu ngày không thuộc tháng nhuận; = số tháng nhuận nếu thuộc (vd 8).
  final int leapMonth;
}

/// Âm lịch VN (múi +7, engine vnlunar — Hồ Ngọc Đức) + quy ước giờ chi + năm chi.
///
/// Quy ước đã chốt (doc mục 8):
/// - Tý khuya 23:00–24:00 dùng ngày âm của ngày hiện tại (default);
///   setting "Tý mở ngày mới" ([tyMoNgayMoi]) đảo sang ngày kế.
/// - Mốc năm chi: Tết âm lịch (default) hoặc Lập Xuân ([namChiMoc] = 'lapXuan')
///   với map mốc giao tiết thật ([lapXuanMap]) từ asset tiết khí (Task 6).
class LunarService {
  LunarService._();

  /// Giờ chi: Tý(23–1)=1, Sửu(1–3)=2 ... Hợi(21–23)=12.
  static int hourChiIndex(DateTime dt) => (((dt.hour + 1) ~/ 2) % 12) + 1;

  /// Quy đổi thời điểm dương lịch → âm lịch VN + năm chi.
  static LunarInfo toLunar(
    DateTime dt, {
    bool tyMoNgayMoi = false,
    String namChiMoc = 'tet',
    Map<int, DateTime>? lapXuanMap,
  }) {
    var solar = dt;
    if (tyMoNgayMoi && dt.hour >= 23) {
      solar = dt.add(const Duration(days: 1));
    }
    final lunar = convertSolar2Lunar(solar.day, solar.month, solar.year, 7);
    final day = lunar[0];
    final month = lunar[1];
    final lunarYear = lunar[2];
    final leapFlag = lunar[3];

    int yearChi;
    if (namChiMoc == 'lapXuan') {
      // Năm tiết khí mở đầu tại Lập Xuân mang chi của năm âm lịch kế tiếp
      // (Lập Xuân 2025-02-03 21:10 mở năm Bính Ngọ = chi âm lịch 2026).
      final m = lapXuanMap?[dt.year] ?? DateTime(dt.year, 2, 4);
      final namTietKhi = dt.isBefore(m) ? dt.year : dt.year + 1;
      yearChi = ((namTietKhi - 4) % 12) + 1;
    } else {
      yearChi = ((lunarYear - 4) % 12) + 1;
    }

    return LunarInfo(
      yearChiIndex: yearChi,
      month: month,
      day: day,
      leapMonth: leapFlag == 1 ? month : 0,
    );
  }
}
