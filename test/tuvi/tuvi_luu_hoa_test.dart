import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

void main() {
  testWidgets('lưu hóa năm xem hiện ký hiệu [L]/[Q]/[K]/[Kỵ] cạnh sao', (tester) async {
    final input = TuViInput(
      ngay: 12,
      thang: 5,
      nam: 1990,
      gio: 8,
      phut: 30,
      gioiTinh: GioiTinh.nam,
      hoTen: 'Trần Tử Vi',
      // namXem mặc định = năm hiện tại (2026 — Bính: Đồng Lộc, Cơ Quyền,
      // Xương Khoa, Liêm Kỵ).
    );
    final chart = TuViEngine.lap(input);
    expect(chart.tuHoaLuu, isNotEmpty,
        reason: 'năm xem khác năm sinh → phải có lưu hóa');

    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(home: LaSoPage(initialInput: input)),
    ));
    await tester.pumpAndSettle();

    bool saoLuu(String ten, String chu) => tester
        .widgetList<Text>(find.byType(Text))
        .any((t) => (t.data ?? '').contains(ten) && (t.data ?? '').contains('[$chu]'));

    expect(saoLuu('Thiên Đồng', 'L'), isTrue);
    expect(saoLuu('Thiên Cơ', 'Q'), isTrue);
    expect(saoLuu('Văn Xương', 'K'), isTrue);
    expect(saoLuu('Liêm Trinh', 'Kỵ'), isTrue);
  });
}
