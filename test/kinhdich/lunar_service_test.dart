import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kinhdich/logic/lunar_service.dart';

void main() {
  group('hourChiIndex', () {
    test('Tý khuya 23:15 và 00:45 đều là giờ chi 1', () {
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 28, 23, 15)), 1);
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 28, 23, 59, 59)), 1);
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 29, 0, 45)), 1);
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 29, 0, 59, 59)), 1);
    });

    test('Bảng Tý(23–1)=1...Hợi(21–23)=12', () {
      // 14:00 = giờ Mùi (13–15h) → chi 8
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 28, 14, 0)), 8);
      // 21:00 = giờ Hợi (21–23h) → chi 12
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 28, 21, 0)), 12);
      // 07:00 = giờ Thìn (7–9h) → chi 5
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 28, 7, 0)), 5);
      // 12:59 = cuối giờ Ngọ (11–13h) → chi 7; 13:00 đích xác = đầu giờ Mùi → 8
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 28, 12, 59)), 7);
      expect(LunarService.hourChiIndex(DateTime(2025, 1, 28, 13, 0)), 8);
    });
  });

  group('toLunar — fixtures oracle nhatnguyet (data_sources/test_fixtures.md)', () {
    test('Tý khuya default: dùng ngày âm của ngày hiện tại', () {
      // 2025-01-28 = 29/12 âm — Tý khuya 23:30 vẫn là 29/12
      final info = LunarService.toLunar(DateTime(2025, 1, 28, 23, 30));
      expect(info.day, 29);
      expect(info.month, 12);
      expect(info.yearChiIndex, 5); // Giáp Thìn → Thìn = 5
    });

    test('Tý khuya setting "Tý mở ngày mới": ngày âm +1', () {
      final info = LunarService.toLunar(DateTime(2025, 1, 28, 23, 30),
          tyMoNgayMoi: true);
      expect(info.day, 1);
      expect(info.month, 1);
      expect(info.yearChiIndex, 6); // đã qua mùng 1 → Ất Tỵ = 6
    });

    test('Mùng 1 Tết 2025 → năm chi Ất Tỵ (6)', () {
      final info = LunarService.toLunar(DateTime(2025, 1, 29, 12, 0));
      expect(info.day, 1);
      expect(info.month, 1);
      expect(info.yearChiIndex, 6);
    });

    test('29 Tết trước 2025 → năm chi Giáp Thìn (5)', () {
      final info = LunarService.toLunar(DateTime(2025, 1, 28, 12, 0));
      expect(info.day, 29);
      expect(info.month, 12);
      expect(info.yearChiIndex, 5);
    });

    test('Tháng nhuận: 1900-09-24 = 1/8 nhuận 1900', () {
      final info = LunarService.toLunar(DateTime(1900, 9, 24, 12, 0));
      expect(info.day, 1);
      expect(info.month, 8);
      expect(info.leapMonth, 8); // ngày đang nằm trong tháng nhuận 8
    });

    test('Ngày thường → leapMonth 0', () {
      final info = LunarService.toLunar(DateTime(2025, 1, 29, 12, 0));
      expect(info.leapMonth, 0);
    });

    test('namChiMoc lapXuan — giao 2025-02-03 21:10 (mốc oracle)', () {
      final map = {
        2025: DateTime(2025, 2, 3, 21, 10),
        2026: DateTime(2026, 2, 4, 3, 2),
      };
      // trước mốc → năm tiết khí trước → chi âm lịch 2025 = Tỵ (6)
      final truoc = LunarService.toLunar(DateTime(2025, 2, 3, 20, 59),
          namChiMoc: 'lapXuan', lapXuanMap: map);
      expect(truoc.yearChiIndex, 6);
      // sau mốc → năm tiết khí 2025 mở đầu → chi âm lịch 2026 = Ngọ (7)
      final sau = LunarService.toLunar(DateTime(2025, 2, 3, 21, 15),
          namChiMoc: 'lapXuan', lapXuanMap: map);
      expect(sau.yearChiIndex, 7);
      // giữa năm (sau cả 2 mốc) → chi âm lịch năm tiếp theo
      final giua = LunarService.toLunar(DateTime(2025, 6, 1, 12, 0),
          namChiMoc: 'lapXuan', lapXuanMap: map);
      expect(giua.yearChiIndex, 7);
    });
  });
}
