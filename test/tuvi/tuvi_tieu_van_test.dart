import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Tháng tiểu vận theo Tân Biên cách 1 (docs/nghien-cuu/tieu-van.md),
/// đối chiếu lá mẫu tuvivietnam.vn nam 10/9/1991 02:00, xem 2026.
void main() {
  test('lá 1991 xem 2026: Tháng 1 Phu Thê … Tháng 12 Tử Tức', () {
    final chart = TuViEngine.lap(TuViInput(
      ngay: 10, thang: 9, nam: 1991, gio: 2, phut: 0,
      gioiTinh: GioiTinh.nam, namXem: 2026,
    ));
    final theoThang = <int, String>{
      for (final c in chart.cung)
        c.thangTieuVan!: tenCung[c.chiCung],
    };
    expect(theoThang, {
      1: 'Phu Thê', 2: 'Huynh Đệ', 3: 'Mệnh', 4: 'Phụ Mẫu',
      5: 'Phúc Đức', 6: 'Điền Trạch', 7: 'Quan Lộc', 8: 'Nô Bộc',
      9: 'Thiên Di', 10: 'Tật Ách', 11: 'Tài Bạch', 12: 'Tử Tức',
    });
    // Tháng 1 ở Ngọ, Tháng 12 ở Tỵ như nhãn chân ô lá mẫu.
    expect(tenChi[chart.cung.firstWhere((c) => c.thangTieuVan == 1).chi],
        'Ngọ');
    expect(tenChi[chart.cung.firstWhere((c) => c.thangTieuVan == 12).chi],
        'Tỵ');
  });

  test('sinh tháng nhuận tính như tháng trước', () {
    TuViInput input(bool nhuan) => TuViInput(
          ngay: 4, thang: 6, nam: 2025, gio: 6, phut: 0,
          gioiTinh: GioiTinh.nu, laAmLich: true, thangNhuan: nhuan,
          namXem: 2026,
        );
    final thuong = TuViEngine.lap(input(false));
    final nhuan = TuViEngine.lap(input(true));
    expect(nhuan.thangNhuanAm, isTrue);
    expect(
      [for (final c in nhuan.cung) c.thangTieuVan],
      [for (final c in thuong.cung) c.thangTieuVan],
    );
  });

  test('JSON roundtrip giữ tháng tiểu vận, bản cũ thiếu trường vẫn đọc', () {
    final chart = TuViEngine.lap(TuViInput(
      ngay: 10, thang: 9, nam: 1991, gio: 2, phut: 0,
      gioiTinh: GioiTinh.nam, namXem: 2026,
    ));
    final lai = TuViChart.fromJson(chart.toJson());
    expect([for (final c in lai.cung) c.thangTieuVan],
        [for (final c in chart.cung) c.thangTieuVan]);
    final cu = chart.toJson();
    for (final c in cu['cung'] as List) {
      (c as Map<String, dynamic>).remove('thangTieuVan');
    }
    expect(TuViChart.fromJson(cu).cung.first.thangTieuVan, isNull);
  });
}
