// Quét tổ hợp ngày sinh tìm lá phủ nhánh chưa kiểm chứng (B3):
// tháng nhuận, âm nam/âm nữ, cục ≠ Mộc Tam, Mệnh trùng Thân, Tuần/Triệt.
// Chạy: flutter test tools/dev/tim_la_phu_nhanh.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

const chiTen = [
  'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ', 'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
];

void main() {
  test('quét lá tháng nhuận 2/2023 tìm lá phủ nhiều nhánh', () {
    // Tháng nhuận 2/2023 = dương 22/3–19/4.
    final ketQua = <String>[];
    for (var d = 22; d <= 31; d++) {
      for (final h in const [1, 3, 7, 9, 13, 15, 21]) {
        for (final nam in const [true, false]) {
          final c = TuViEngine.lap(TuViInput(
            ngay: d,
            thang: 3,
            nam: 2023,
            gio: h,
            phut: 30,
            gioiTinh: nam ? GioiTinh.nam : GioiTinh.nu,
            namXem: 2026,
          ));
          final cuc = c.cuc;
          final tenCuc = c.tenCuc;
          final flags = <String>[
            if (c.thangNhuanAm) 'NHUAN',
            if (cuc != 3) 'CUC$cuc',
            if (c.cungMenh == c.cungThan) 'MENH=THAN',
            if (c.cung.any((x) => x.tuanTrung)) 'TUAN',
            if (c.cung.any((x) => x.trietLo)) 'TRIET',
            if (!nam) 'AMNU' else 'AMNAM', // 2023 (Quý Mão) năm lẻ: nam=âm nam, nữ=âm nữ
          ];
          if (flags.length >= 2) {
            ketQua.add(
              'nhuận: $d/3/2023 ${h}:30 ${nam ? 'nam' : 'nữ'} → '
              'cục $cuc $tenCuc, Mệnh ${chiTen[c.cungMenh]}, '
              'Thân ${chiTen[c.cungThan]}, âm ${c.ngayAm}/${c.thangAm}'
              '${c.thangNhuanAm ? ' (NHUẬN)' : ''} [${flags.join(',')}]',
            );
          }
        }
      }
    }
    // ignore: avoid_print
    for (final s in ketQua.take(60)) {
      // ignore: avoid_print
      print('PHU: $s');
    }
    // ignore: avoid_print
    print('PHU: tổng ${ketQua.length} lá phủ ≥2 nhánh');
    expect(ketQua, isNotEmpty);
  });
}
