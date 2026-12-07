// Kiểm chứng trụ ngày khi vào input NGUYÊN 05/12/2026 23:30 (toggle
// tyMoNgayMoi=true là mặc định): app có đổi trụ can-chi ngày theo ngày +1
// (Ất Mão) hay giữ trụ ngày của dương lịch sinh (Giáp Dần) như
// tuvivietnam.vn?
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';

void main() {
  test('app 05/12/2026 23:30 (input gốc, tyMoNgayMoi mặc định)', () {
    final chart = TuViEngine.lap(TuViInput(
      ngay: 5,
      thang: 12,
      nam: 2026,
      gio: 23,
      phut: 30,
      gioiTinh: GioiTinh.nam,
      namXem: 2026,
    ));
    // ignore: avoid_print
    print('Mệnh ${tenChi[chart.cungMenh]} | Thân ${tenChi[chart.cungThan]}'
        ' | cục ${chart.cuc} (${chart.tenCuc})');
    // ignore: avoid_print
    print('trụ ngày ${tenCan[chart.truNgay.can]} ${tenChi[chart.truNgay.chi]}'
        ' | trụ giờ ${tenCan[chart.truGio.can]} ${tenChi[chart.truGio.chi]}');
    // ignore: avoid_print
    print('ngày âm ${chart.ngayAm}/${chart.thangAm}/${chart.namAm}');
  });
}
