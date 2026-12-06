import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Giới tính là tham số bắt buộc: lá số NAM và NỮ lập khác nhau (nhắc của chủ
/// nhân 2026-12-05). Test luôn có cặp nam/nữ cùng ngày giờ.
void main() {
  test('nam và nữ cùng ngày giờ: đại vận ngược chiều', () {
    final nam = lapZiweiCore(DateTime(2008, 8, 8, 10, 30), nam: true)
        .timeline()
        .getDecades();
    final nu = lapZiweiCore(DateTime(2008, 8, 8, 10, 30), nam: false)
        .timeline()
        .getDecades();
    expect(nam.first.branch, nu.first.branch); // cùng khởi từ cung Mệnh (Mão = 3)
    expect(nam.first.branch, 3);
    expect(nam[1].branch, nu[11].branch); // chặng 2 của nam là chặng cuối của nữ
  });

  group('Hỏa Tinh / Linh Tinh đảo theo giới tính (08/08/2008 10:30)', () {
    // Kỳ vọng lấy từ fixture nhatnguyet: `anh-mau-nam` Hỏa=Tỵ? không —
    // Hỏa Mùi (7), Linh Tỵ (5); `anh-mau-nu` Hỏa Dậu (9), Linh Mão (3).
    TuViChart lap(GioiTinh gt) => TuViEngine.lap(TuViInput(
          ngay: 8,
          thang: 8,
          nam: 2008,
          gio: 10,
          phut: 30,
          gioiTinh: gt,
          namXem: 2026,
        ));

    test('nam (Dương Nam): Hỏa Tinh ở Mùi (7), Linh Tinh ở Tỵ (5)', () {
      final chart = lap(GioiTinh.nam);
      expect(chart.cung[7].sao.map((s) => s.ten), contains('Hỏa Tinh'));
      expect(chart.cung[5].sao.map((s) => s.ten), contains('Linh Tinh'));
    });

    test('nữ (Dương Nữ): Hỏa Tinh ở Dậu (9), Linh Tinh ở Mão (3)', () {
      final chart = lap(GioiTinh.nu);
      expect(chart.cung[9].sao.map((s) => s.ten), contains('Hỏa Tinh'));
      expect(chart.cung[3].sao.map((s) => s.ten), contains('Linh Tinh'));
    });
  });
}
