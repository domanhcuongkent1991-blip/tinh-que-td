// Kiểm chứng: âm lịch + 4 trụ cho 05/12/2026 ở nhiều giờ (quanh mốc 23h).
// Mục đích: xác định app có đổi ngày lúc 23h hay không, và ngày dương 05/12/2026
// ứng với âm lịch nào.
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

void main() {
  test('am lich + 4 tru quanh moc 23h ngay 05/12/2026', () {
    for (final h in [0, 12, 22, 23]) {
      final chart = TuViEngine.lap(TuViInput(
        ngay: 5,
        thang: 12,
        nam: 2026,
        gio: h,
        phut: 30,
        gioiTinh: GioiTinh.nam,
        namXem: 2026,
      ));
      // ignore: avoid_print
      print('gio $h:30 → âm ${chart.ngayAm}/${chart.thangAm}/${chart.namAm}'
          ' | trụ ngày ${tenCan[chart.truNgay.can]} ${tenChi[chart.truNgay.chi]}'
          ' | trụ giờ ${tenCan[chart.truGio.can]} ${tenChi[chart.truGio.chi]}'
          ' | Mệnh ${tenChi[chart.cungMenh]}'
          ' | Chủ Mệnh ${chart.chuMenh}');
    }
  });
}
