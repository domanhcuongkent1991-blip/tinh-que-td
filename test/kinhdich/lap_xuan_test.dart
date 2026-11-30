import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kinhdich/data/lap_xuan_loader.dart';
import 'package:tinhque/kinhdich/logic/lunar_service.dart';

/// Task 10 — asset mốc Lập Xuân (tiết khí kinh độ 315).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('asset Lập Xuân nạp được, có mốc năm 2025 + 2026', () async {
    final map = await LapXuanLoader.load();
    expect(map, isNotNull);
    expect(map!.containsKey(2025), isTrue);
    expect(map.containsKey(2026), isTrue);
  });

  test('mốc 2025 = 03/02 21:10 (khớp oracle dataset)', () async {
    final map = await LapXuanLoader.load();
    final moc = map![2025]!;
    expect(moc.year, 2025);
    expect(moc.month, 2);
    expect(moc.day, 3);
    expect(moc.hour, 21);
    expect(moc.minute, 10);
  });

  test('mốc 2026 = 04/02 03:02 (khớp oracle dataset)', () async {
    final map = await LapXuanLoader.load();
    final moc = map![2026]!;
    expect(moc.month, 2);
    expect(moc.day, 4);
    expect(moc.hour, 3);
    expect(moc.minute, 2);
  });

  test('LunarService với map thật → đổi năm chi tại đúng mốc', () async {
    final map = await LapXuanLoader.load();
    // Trước mốc Lập Xuân 2025 (21:10) → vẫn năm chi Tỵ (6)
    final truoc = LunarService.toLunar(
      DateTime(2025, 2, 3, 20, 59),
      namChiMoc: 'lapXuan',
      lapXuanMap: map,
    );
    expect(truoc.yearChiIndex, 6);

    // Sau mốc → năm chi Ngọ (7)
    final sau = LunarService.toLunar(
      DateTime(2025, 2, 3, 21, 15),
      namChiMoc: 'lapXuan',
      lapXuanMap: map,
    );
    expect(sau.yearChiIndex, 7);
  });

  test('mặc định Tết: đổi năm chi tại mùng 1 Tết (29/01/2025)', () {
    // Oracle nhatnguyet: 28/01/2025 = 29/12 âm năm 2024 (Giáp Thìn = 5)
    final truoc = LunarService.toLunar(DateTime(2025, 1, 28, 12, 0));
    expect(truoc.yearChiIndex, 5);
    // Oracle: 29/01/2025 = 1/1 âm năm 2025 (Ất Tỵ = 6)
    final sau = LunarService.toLunar(DateTime(2025, 1, 29, 12, 0));
    expect(sau.yearChiIndex, 6);
    // 03/02/2025 đã qua Tết → vẫn năm 2025 (Ất Tỵ = 6)
    expect(LunarService.toLunar(DateTime(2025, 2, 3, 12, 0)).yearChiIndex, 6);
  });

  test('map phủ nhiều năm — >= 1900 và tới ít nhất 2030', () async {
    final map = await LapXuanLoader.load();
    expect(map!.length, greaterThanOrEqualTo(100));
    expect(map.containsKey(1900), isTrue);
    expect(map.containsKey(2030), isTrue);
  });
}
