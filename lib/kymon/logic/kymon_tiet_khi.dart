/// Tiết khí qua `ephemeris_lite` — wrapper mỏng, không tự tính thiên văn.
///
/// CẦN KHAI BÁO TRỰC TIẾP (làn tích hợp kiểm): `ephemeris_lite: ^1.1.0`
/// trong `pubspec.yaml` (đã duyệt phỏng vấn 11/12/2026 câu 8). Trước đây
/// package này chỉ có dạng bắc cầu qua `ziwei_core`, mà `ziwei_core`
/// KHÔNG export `findSolarTerm` / `getPreviousSolarTerm` /
/// `getSpecificSolarTerm`, nên wrapper này import `ephemeris_lite`
/// trực tiếp — nếu thiếu khai báo trực tiếp, `flutter pub get` vẫn
/// giữ package (phụ thuộc bắc cầu) nhưng đó là dựa vào may rủi.
///
/// Giờ giao tiết trả về là GIỜ ĐỒNG HỒ VN (UTC+7, DateTime thường,
/// không kèm múi giờ): lấy từ các trường năm/tháng/ngày/giờ/phút/giây
/// của `ZonedTime`, KHÔNG dùng `ZonedTime.toDateTime()` (hàm đó trả
/// về thời điểm UTC, lệch −7 giờ so với giờ đồng hồ VN).
library;

import 'package:ephemeris_lite/ephemeris_lite.dart';

import '../model/kymon_model.dart';

abstract final class KyMonTietKhi {
  /// Múi giờ VN cố định cho toàn app (phút).
  static const int utcOffsetMinutes = 420;

  static CalendarOptions get _options =>
      CalendarOptions(utcOffsetMinutes: utcOffsetMinutes.toDouble());

  /// Tiết khí đang chạy tại [dt] (giờ đồng hồ VN) + giờ giao tiết đó.
  ///
  /// Giờ giao trả về làm tròn xuống giây (xem `_gioDiaPhuong`), nên
  /// đúng tại giây giao đó có thể còn < 1 giây trước khoảnh khắc thật;
  /// thực tế dùng ±1 giây quanh giờ giao là đủ.
  static ({TietKhi tiet, DateTime giao}) hienHanh(DateTime dt) {
    final jd = ZonedTime(
      year: dt.year,
      month: dt.month,
      day: dt.day,
      hour: dt.hour,
      minute: dt.minute,
      second: dt.second.toDouble() + dt.millisecond / 1000.0,
      offsetMinutes: utcOffsetMinutes,
    ).toJulianTime().jdUT1;
    final term = getPreviousSolarTerm(jd, options: _options);
    return (
      tiet: TietKhi.values[term.indexFromWinterSolstice],
      giao: _gioDiaPhuong(term.time),
    );
  }

  /// Giờ giao của tiết [tiet] trong năm dương lịch [nam].
  ///
  /// Lưu ý: Tiểu hàn / Đại hàn của "mùa đông năm [nam]" nằm vào
  /// tháng 1–2 của năm dương [nam] (vd Tiểu hàn 2027 giao
  /// 05/01/2027) — truyền đúng năm dương chứa tháng 1–2 đó.
  static DateTime gioGiao(TietKhi tiet, int nam) {
    // Chỉ số tiết tính từ Xuân phân (0 = Xuân phân … 18 = Đông chí,
    // 19 = Tiểu hàn, 20 = Đại hàn, 21 = Lập xuân, 22 = Vũ thủy,
    // 23 = Kinh trập) theo quy ước của `getSpecificSolarTerm`.
    final chiSo = (tiet.index - 6 + 24) % 24;
    final term = getSpecificSolarTerm(nam, chiSo, options: _options);
    return _gioDiaPhuong(term.time);
  }

  /// Đổi thời điểm thiên văn sang giờ đồng hồ VN (lấy theo trường
  /// lịch của `ZonedTime`, không qua UTC).
  static DateTime _gioDiaPhuong(JulianTime time) {
    final z = ZonedTime.fromJulianTime(
      time,
      offsetMinutes: utcOffsetMinutes,
    );
    return DateTime(
      z.year,
      z.month,
      z.day,
      z.hour,
      z.minute,
      z.second.truncate(),
    );
  }
}
