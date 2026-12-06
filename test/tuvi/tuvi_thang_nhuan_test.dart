import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Tháng nhuận — lối Việt: **an sao theo tháng TRƯỚC** (tháng nhuận = tháng
/// trước đó), tức `LeapMonthStrategy.asPrevious` trong `ziwei_core`.
///
/// Kỳ vọng lấy từ fixture `tuvi_nhatnguyet_12ca.json`:
/// - `nhuan-truoc-15`: 28/07/2025 06:00 nữ → ngày âm 4 tháng 6 **nhuận** 2025,
///   Mệnh Thìn (4), Tử Vi ở Dần (2), can năm Ất Tỵ.
/// - `nhuan-sau-15`: 16/08/2025 06:00 nữ → ngày âm 23 tháng 6 **nhuận** 2025,
///   Mệnh Thìn (4), Tử Vi ở Ngọ (6), can năm Ất Tỵ.
///
/// Cả hai lá cùng Mệnh Thìn / cùng cục 4 (Kim Tứ Cục) dù tháng dương khác
/// nhau — dấu hiệu tháng âm tính bằng nhau (cả hai đều là tháng nhuận 6).
void main() {
  TuViChart lap(int ngay, int thang) => TuViEngine.lap(TuViInput(
        ngay: ngay,
        thang: thang,
        nam: 2025,
        gio: 6,
        phut: 0,
        gioiTinh: GioiTinh.nu,
        namXem: 2026,
      ));

  int viTriTinh(String ten, TuViChart chart) {
    for (final c in chart.cung) {
      if (c.sao.any((s) => s.ten == ten)) return c.chi;
    }
    return -1;
  }

  test('28/07/2025 (nhuận trước 15): tháng âm 6 nhuận, Mệnh Thìn, Tử Vi Dần',
      () {
    final chart = lap(28, 7);
    expect(chart.thangAm, 6);
    expect(chart.thangNhuanAm, isTrue);
    expect(chart.ngayAm, 4);
    expect(chart.namAm, 2025);
    expect(chart.cungMenh, 4); // Thìn
    expect(chart.cungThan, 10); // Tuất
    expect(chart.cuc, 4);
    expect(chart.tenCuc, 'Kim Tứ Cục');
    expect(viTriTinh('Tử Vi', chart), 2); // Dần
    expect(chart.truNam.can, 1); // Ất
    expect(chart.truNam.chi, 5); // Tỵ
  });

  test('16/08/2025 (nhuận sau 15): tháng âm 6 nhuận, Mệnh Thìn, Tử Vi Ngọ',
      () {
    final chart = lap(16, 8);
    expect(chart.thangAm, 6);
    expect(chart.thangNhuanAm, isTrue);
    expect(chart.ngayAm, 23);
    expect(chart.namAm, 2025);
    expect(chart.cungMenh, 4); // Thìn
    expect(chart.cungThan, 10); // Tuất
    expect(chart.cuc, 4);
    expect(chart.tenCuc, 'Kim Tứ Cục');
    expect(viTriTinh('Tử Vi', chart), 6); // Ngọ
  });

  test('hai lá nhuận cùng cung Mệnh và cùng cục', () {
    final a = lap(28, 7);
    final b = lap(16, 8);
    expect(a.cungMenh, b.cungMenh);
    expect(a.cuc, b.cuc);
    expect(a.thangAm, b.thangAm);
    expect(a.thangNhuanAm, isTrue);
    expect(b.thangNhuanAm, isTrue);
  });
}
