import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/quy_tac_viet.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// P0+P1 đối chiếu 12/12/2026 (docs/nghien-cuu/doi-chieu-2026-12-12.md
/// mục 2.3/2.4, mục 5):
/// - P0: an đủ 9 sao lưu kể cả năm xem = năm sinh.
/// - P1: độ sáng tứ hóa theo web ở 8 ô đã quan sát (bảng một phần —
///   docs/nghien-cuu/bang-do-sang-tu-hoa.md).
void main() {
  // Lá đối chiếu: nam sinh 12/12/2026 07:15, năm xem 2026 (= năm sinh).
  // Bát tự Bính Ngọ / Canh Tý / Canh Thân / Canh Thìn.
  final chart2026 = TuViEngine.lap(
    TuViInput(
      ngay: 12,
      thang: 12,
      nam: 2026,
      gio: 7,
      phut: 15,
      gioiTinh: GioiTinh.nam,
      namXem: 2026,
    ),
  );

  String cungChucNangCuaSaoLuu(TuViChart chart, String ten) =>
      tenCung[chart.cung.firstWhere((c) => c.saoLuu.contains(ten)).chiCung];

  DoSong? doSongTuHoaCua(TuViChart chart, TuHoa hoa) {
    for (final c in chart.cung) {
      for (final s in c.sao) {
        if (s.tuHoa.contains(hoa)) return s.doSongTuHoa[hoa];
      }
    }
    return null;
  }

  group('P0 — sao lưu khi năm xem = năm sinh (lá 12/12/2026)', () {
    test('đủ 9 sao lưu, đúng cung chức năng như web', () {
      expect(chart2026.tuoi, 1);
      final tongSaoLuu = chart2026.cung.fold<int>(
        0,
        (n, c) => n + c.saoLuu.length,
      );
      expect(tongSaoLuu, 9);
      expect(cungChucNangCuaSaoLuu(chart2026, 'Lộc Tồn'), 'Tử Tức');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Thái Tuế'), 'Phu Thê');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Kình Dương'), 'Phu Thê');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Thiên Mã'), 'Mệnh');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Tang Môn'), 'Mệnh');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Đà La'), 'Tài Bạch');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Bạch Hổ'), 'Thiên Di');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Thiên Khốc'), 'Quan Lộc');
      expect(cungChucNangCuaSaoLuu(chart2026, 'Thiên Hư'), 'Quan Lộc');
    });

    test('tứ hóa lưu vẫn để trống khi năm xem = năm sinh (giữ logic cũ)', () {
      expect(chart2026.tuHoaLuu, isEmpty);
    });
  });

  group('P1 — độ sáng tứ hóa theo web (ô đã quan sát)', () {
    test('lá 12/12/2026: Kỵ (H) Thân, Quyền (V) Mão, Lộc (H) Hợi, '
        'Khoa (Đ) Ngọ', () {
      expect(doSongTuHoaCua(chart2026, TuHoa.ky), DoSong.ham);
      expect(doSongTuHoaCua(chart2026, TuHoa.quyen), DoSong.vuong);
      expect(doSongTuHoaCua(chart2026, TuHoa.loc), DoSong.ham);
      expect(doSongTuHoaCua(chart2026, TuHoa.khoa), DoSong.dac);
    });

    test('lá mẫu 10/9/1991: Lộc (Đ) Thân, Quyền (Đ) Thân, Khoa (Đ) Tỵ, '
        'Kỵ (H) Dậu', () {
      final chart1991 = TuViEngine.lap(
        TuViInput(
          ngay: 10,
          thang: 9,
          nam: 1991,
          gio: 2,
          phut: 0,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
      );
      expect(doSongTuHoaCua(chart1991, TuHoa.loc), DoSong.dac);
      expect(doSongTuHoaCua(chart1991, TuHoa.quyen), DoSong.dac);
      expect(doSongTuHoaCua(chart1991, TuHoa.khoa), DoSong.dac);
      expect(doSongTuHoaCua(chart1991, TuHoa.ky), DoSong.ham);
    });

    test('bảng một phần: đúng 8 ô đã biết, ô khác trả null (không bịa)', () {
      var soO = 0;
      for (final hoa in TuHoa.values) {
        for (var chi = 0; chi < 12; chi++) {
          if (QuyTacViet.doSongTuHoaDaBiet(hoa, chi) != null) soO++;
        }
      }
      expect(soO, 8);
      // Ví dụ ô chưa quan sát: Lộc Tý, Kỵ Ngọ.
      expect(QuyTacViet.doSongTuHoaDaBiet(TuHoa.loc, 0), isNull);
      expect(QuyTacViet.doSongTuHoaDaBiet(TuHoa.ky, 6), isNull);
    });
  });
}
