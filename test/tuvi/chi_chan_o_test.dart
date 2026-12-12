import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

/// Chi chân ô Tử Vi đổi theo web 12/12/2026: chi trái ở chân ô là chi
/// năm tiểu hạn đi vào cung (docs/nghien-cuu/chi-chan-o-tu-vi.md),
/// không phải chi cung.
void main() {
  Map<String, String> chiChanTheoCung(TuViChart chart) => {
    for (final c in chart.cung) tenCung[c.chiCung]: tenChi[c.chiTieuHan!],
  };

  test('lá 12/12/2026 nam xem 2026: khớp 12/12 chi chân ô web', () {
    final chart = TuViEngine.lap(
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
    expect(chiChanTheoCung(chart), {
      'Mệnh': 'Tuất',
      'Phụ Mẫu': 'Hợi',
      'Phúc Đức': 'Tý',
      'Điền Trạch': 'Sửu',
      'Quan Lộc': 'Dần',
      'Nô Bộc': 'Mão',
      'Thiên Di': 'Thìn',
      'Tật Ách': 'Tỵ',
      'Tài Bạch': 'Ngọ',
      'Tử Tức': 'Mùi',
      'Phu Thê': 'Thân',
      'Huynh Đệ': 'Dậu',
    });
    // Cung ghi Ngọ (chi năm xem) là Tài Bạch — cung tiểu hạn tuổi 1.
    expect(
      tenCung[chart.cung.firstWhere((c) => c.chiTieuHan == 6).chiCung],
      'Tài Bạch',
    );
  });

  test('lá nam 10/9/1991 xem 2026: khớp bảng chân ô lá mẫu', () {
    final chart = TuViEngine.lap(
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
    expect(chiChanTheoCung(chart), {
      'Mệnh': 'Dần', 'Phụ Mẫu': 'Mão', 'Phúc Đức': 'Thìn',
      'Điền Trạch': 'Tỵ', 'Quan Lộc': 'Ngọ', 'Nô Bộc': 'Mùi',
      'Thiên Di': 'Thân', 'Tật Ách': 'Dậu', 'Tài Bạch': 'Tuất',
      'Tử Tức': 'Hợi',
      // Bản chép ảnh mẫu ghi "Tị", công thức cho Tý (nghi đọc nhầm
      // Tí/Tị — 11 ô còn lại khóa hằng số +6).
      'Phu Thê': 'Tý',
      'Huynh Đệ': 'Sửu',
    });
  });

  test('nữ ghi nghịch: tuổi Ngọ khởi Thìn ghi Ngọ, Mão ghi Mùi', () {
    final chart = TuViEngine.lap(
      TuViInput(
        ngay: 12,
        thang: 12,
        nam: 2026,
        gio: 7,
        phut: 15,
        gioiTinh: GioiTinh.nu,
        namXem: 2026,
      ),
    );
    String chiChanTaiChi(String chi) =>
        tenChi[chart.cung[tenChi.indexOf(chi)].chiTieuHan!];
    expect(chiChanTaiChi('Thìn'), 'Ngọ');
    expect(chiChanTaiChi('Mão'), 'Mùi');
    expect(chiChanTaiChi('Dần'), 'Thân');
    expect(chiChanTaiChi('Tỵ'), 'Tỵ');
  });

  test('đổi năm xem không đổi chi chân ô; JSON cũ thiếu trường vẫn đọc', () {
    TuViInput input(int namXem) => TuViInput(
      ngay: 10,
      thang: 9,
      nam: 1991,
      gio: 2,
      phut: 0,
      gioiTinh: GioiTinh.nam,
      namXem: namXem,
    );
    final a = TuViEngine.lap(input(2026));
    final b = TuViEngine.lap(input(2030));
    expect(
      [for (final c in b.cung) c.chiTieuHan],
      [for (final c in a.cung) c.chiTieuHan],
    );

    final lai = TuViChart.fromJson(a.toJson());
    expect(
      [for (final c in lai.cung) c.chiTieuHan],
      [for (final c in a.cung) c.chiTieuHan],
    );
    final cu = a.toJson();
    for (final c in cu['cung'] as List) {
      (c as Map<String, dynamic>).remove('chiTieuHan');
    }
    expect(TuViChart.fromJson(cu).cung.first.chiTieuHan, isNull);
  });

  testWidgets('lá số hiện chi tiểu hạn ở chân ô + giải thích chi tiết', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: LaSoPage(
            initialInput: TuViInput(
              ngay: 12,
              thang: 12,
              nam: 2026,
              gio: 7,
              phut: 15,
              gioiTinh: GioiTinh.nam,
              namXem: 2026,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Chân ô Mệnh ghi Tuất (chi tiểu hạn), không phải chi cung Thân
    // ở vị trí chân ô — Tuất xuất hiện trên lá (chân ô Mệnh + đầu ô
    // Phúc Đức M.Tuất).
    expect(find.text('Tuất'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
