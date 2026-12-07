// Kiểm chứng: RatHourMode.nextDay với 05/12/2026 23:30 có cho ra ĐÚNG lá
// số giống currentDay với 06/12/2026 23:30 không?
// Đây là điều kiện tiên quyết để đổi quy ước giờ Tý của module Tử Vi.
import 'package:flutter_test/flutter_test.dart';
import 'package:ziwei_core/ziwei_core.dart';

ZiweiChart lap(DateTime dt, RatHourMode mode, {required bool nam}) {
  final zoned = ZonedTime(
    year: dt.year,
    month: dt.month,
    day: dt.day,
    hour: dt.hour,
    minute: dt.minute,
    second: 0,
    offsetMinutes: 420,
  );
  return ZiweiChart.fromZonedTime(
    zoned,
    ZiweiOptions(
      gender: nam ? ZiweiGender.male : ZiweiGender.female,
      ratHourMode: mode,
      leapMonthStrategy: LeapMonthStrategy.asPrevious,
      calendarOptions: CalendarOptions(
        mode: CalendarMode.localAstronomical,
        utcOffsetMinutes: 420,
      ),
      rules: ZiweiRuleSelection(sihua: const {'geng': 'option2'}),
    ),
  );
}

void main() {
  test('nextDay(05/12 23:30) == currentDay(06/12 23:30)?', () {
    final a = lap(DateTime(2026, 12, 5, 23, 30), RatHourMode.nextDay, nam: true);
    final b = lap(DateTime(2026, 12, 6, 23, 30), RatHourMode.currentDay, nam: true);
    // ignore: avoid_print
    print('A nextDay 05/12 23:30 → âm ${a.facts.lunarDate.day}/'
        '${a.facts.lunarDate.month}/${a.facts.lunarDate.year} '
        '| trụ ngày ${a.facts.lunarPillars.day} | trụ giờ ${a.facts.lunarPillars.hour} '
        '| Mệnh ${a.anchors.palacePositions[0]} | Thân ${a.bodyPalace} '
        '| cục ${a.anchors.bureau.index}');
    // ignore: avoid_print
    print('B currentDay 06/12 23:30 → âm ${b.facts.lunarDate.day}/'
        '${b.facts.lunarDate.month}/${b.facts.lunarDate.year} '
        '| trụ ngày ${b.facts.lunarPillars.day} | trụ giờ ${b.facts.lunarPillars.hour} '
        '| Mệnh ${b.anchors.palacePositions[0]} | Thân ${b.bodyPalace} '
        '| cục ${b.anchors.bureau.index}');

    expect(a.facts.lunarDate.day, b.facts.lunarDate.day);
    expect(a.facts.lunarDate.month, b.facts.lunarDate.month);
    expect(a.facts.lunarDate.year, b.facts.lunarDate.year);
    expect(a.facts.lunarPillars.day, b.facts.lunarPillars.day);
    expect(a.facts.lunarPillars.hour, b.facts.lunarPillars.hour);
    expect(a.anchors.palacePositions[0], b.anchors.palacePositions[0]);
    expect(a.bodyPalace, b.bodyPalace);
    expect(a.anchors.bureau.index, b.anchors.bureau.index);

    // Vị trí sao từng cung cũng phải giống.
    for (var i = 0; i < 12; i++) {
      final sa = a.getStarsAtBranch(i).map((s) => s.key).toSet();
      final sb = b.getStarsAtBranch(i).map((s) => s.key).toSet();
      expect(sa, sb, reason: 'sao tại chi $i');
    }
  });
}
