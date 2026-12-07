// Tìm ngày dương lịch ứng với ngày âm nhuận (B3): tháng nhuận 2/2023,
// chọn ngày có giờ sinh phủ thêm nhánh (cục ≠ 3, Mệnh trùng Thân...).
// Chạy: flutter test tools/dev/tim_ngay_nhuan.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:vnlunar/vnlunar.dart';

void main() {
  test('đổi tháng nhuận 2/2023 sang dương lịch', () {
    // ignore: avoid_print
    for (var d = 1; d <= 29; d++) {
      final r = convertLunar2Solar(d, 2, 2023, true, 7);
      if (r[0] == 0) continue;
      // ignore: avoid_print
      print('NHUAN: âm ${d}/2 nhuận 2023 -> dương ${r[0]}/${r[1]}/${r[2]}');
    }
  });
}
