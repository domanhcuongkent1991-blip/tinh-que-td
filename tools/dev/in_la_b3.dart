// In lá app cho các lá B3 mới (B4: nữ 22/3/2023 09:30; B5: nam 1/1/2021 13:30)
// để đối chiếu với ảnh tuvivietnam.vn.
// Chạy: flutter test tools/dev/in_la_b3.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

const chiTen = [
  'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ', 'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
];

void inLa(String tag, TuViInput i) {
  final c = TuViEngine.lap(i);
  // ignore: avoid_print
  print('== $tag');
  // ignore: avoid_print
  print(
    '   ngày âm ${c.ngayAm}/${c.thangAm}${c.thangNhuanAm ? ' (nhuận)' : ''}, '
    'cục ${c.cuc} ${c.tenCuc}, Mệnh ${chiTen[c.cungMenh]}, '
    'Thân ${chiTen[c.cungThan]}, chủ Mệnh ${c.chuMenh}, chủ Thân ${c.chuThan}, '
    'nạp âm Mệnh ${c.napAmBanMenh}',
  );
  for (final cung in c.cung) {
    final sao = cung.sao.map((s) {
      final mv = s.doSong == null ? '' : '(${s.doSong})';
      final th = s.tuHoa.isEmpty ? '' : '[${s.tuHoa}]';
      return '${s.ten}$mv$th';
    }).join(', ');
    // ignore: avoid_print
    print(
      '   ${chiTen[cung.chi]} (can ${cung.can})${cung.laThan ? ' <THÂN>' : ''}'
      '${cung.tuanTrung ? ' [Tuần]' : ''}${cung.trietLo ? ' [Triệt]' : ''}: $sao',
    );
  }
}

void main() {
  test('in lá B3', () {
    inLa(
      'B4 nữ 22/3/2023 09:30 (dương)',
      TuViInput(
        ngay: 22,
        thang: 3,
        nam: 2023,
        gio: 9,
        phut: 30,
        gioiTinh: GioiTinh.nu,
        namXem: 2026,
      ),
    );
    inLa(
      'B5 nam 1/1/2021 13:30 (dương)',
      TuViInput(
        ngay: 1,
        thang: 1,
        nam: 2021,
        gio: 13,
        phut: 30,
        gioiTinh: GioiTinh.nam,
        namXem: 2026,
      ),
    );
  });
}
