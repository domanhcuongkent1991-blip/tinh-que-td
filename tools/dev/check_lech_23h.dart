// Kiểm chứng giả thuyết: site đổi ngày lúc 23h (tức dùng ngày 06/12 cho
// 05/12/2026 23:30). Dựng app cho 06/12/2026 23:30 rồi in Mệnh/Thân + sao
// từng cung để đối chiếu với ảnh lá số của site.
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

void main() {
  test('app 06/12/2026 23:30 (gia thuyet nextDay)', () {
    final chart = TuViEngine.lap(TuViInput(
      ngay: 6,
      thang: 12,
      nam: 2026,
      gio: 23,
      phut: 30,
      gioiTinh: GioiTinh.nam,
      namXem: 2026,
    ));
    // ignore: avoid_print
    print('Mệnh ${tenChi[chart.cungMenh]} (${chart.chuMenh}) | '
        'Thân ${tenChi[chart.cungThan]} (${chart.chuThan}) | cục ${chart.cuc}');
    // ignore: avoid_print
    print('trụ ngày ${tenCan[chart.truNgay.can]} ${tenChi[chart.truNgay.chi]}'
        ' | trụ giờ ${tenCan[chart.truGio.can]} ${tenChi[chart.truGio.chi]}');
    for (final c in chart.cung) {
      // ignore: avoid_print
      print('${tenChi[c.chi]}: ${c.sao.map((s) => s.ten).join(", ")}');
    }
  });
}
