import 'package:ziwei_core/ziwei_core.dart';

/// Engine Tử Vi — bọc `ziwei_core` (thuần Dart, MPL-2.0) bằng cấu hình lối
/// Việt đã kiểm trên 12 ca fixture của nhatnguyet (2026-12-05):
/// - giờ Tý (23:00–23:59) KHÔNG đổi sang ngày hôm sau  → `RatHourMode.currentDay`
/// - tháng nhuận tính như tháng trước                    → `LeapMonthStrategy.asPrevious`
/// - lịch Việt Nam, UTC+7                                 → `CalendarOptions(mode: localAstronomical, utcOffsetMinutes: 420)`
/// - tứ hóa theo lối Việt cho can Canh                   → `ZiweiRuleSelection(sihua: {'geng': 'option2'})`
///
/// Múi giờ cố định GMT+7 cho toàn app.
const int kMuiGioVi = 420; // phút

/// Tạo lá số từ `ziwei_core` theo lối Việt.
///
/// Tạm public tới Task 3, sau đó đổi thành private khi `QuyTacViet` và
/// `TuViEngine.lap` đã thay thế.
ZiweiChart lapZiweiCore(DateTime duong, {required bool nam}) {
  final zoned = ZonedTime(
    year: duong.year,
    month: duong.month,
    day: duong.day,
    hour: duong.hour,
    minute: duong.minute,
    second: 0,
    offsetMinutes: kMuiGioVi,
  );
  final options = ZiweiOptions(
    gender: nam ? ZiweiGender.male : ZiweiGender.female,
    ratHourMode: RatHourMode.currentDay,
    leapMonthStrategy: LeapMonthStrategy.asPrevious,
    calendarOptions: CalendarOptions(
      mode: CalendarMode.localAstronomical,
      utcOffsetMinutes: kMuiGioVi.toDouble(),
    ),
    rules: ZiweiRuleSelection(sihua: const {'geng': 'option2'}),
  );
  return ZiweiChart.fromZonedTime(zoned, options);
}
