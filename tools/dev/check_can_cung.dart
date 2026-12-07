// In can-chi 12 cung của app cho lá 1 (8/8/2008 10:30 nữ) và lá 2
// (5/12/2026 23:30 nam) để so với ảnh site (hệ theo năm) và fixture
// (hệ theo ngày) — chốt quy ước can 12 cung.
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';

String cc(int can, int chi) => '${tenCan[can]} ${tenChi[chi]}';

void in12(String ten, TuViChart chart) {
  final buf = StringBuffer('$ten:');
  for (final c in chart.cung) {
    buf.write('\n  ${c.chi.toString().padLeft(2)} ${cc(c.can, c.chi)}');
  }
  // ignore: avoid_print
  print(buf);
}

void main() {
  test('can chi 12 cung app', () {
    in12('LA 1 (8/8/2008 10:30 nu, ngay Canh Thin)',
        TuViEngine.lap(TuViInput(
          ngay: 8, thang: 8, nam: 2008, gio: 10, phut: 30,
          gioiTinh: GioiTinh.nu, namXem: 2026,
        )));
    in12('LA 2 (5/12/2026 23:30 nam, ngay Giap Dan)',
        TuViEngine.lap(TuViInput(
          ngay: 5, thang: 12, nam: 2026, gio: 23, phut: 30,
          gioiTinh: GioiTinh.nam, namXem: 2026,
        )));
  });
}
