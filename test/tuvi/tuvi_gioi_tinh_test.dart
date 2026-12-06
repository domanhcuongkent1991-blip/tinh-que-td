import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';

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
}
