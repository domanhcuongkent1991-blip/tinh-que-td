import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

void main() {
  testWidgets('lưu hóa năm xem hiện sao riêng L.Hóa... xám', (tester) async {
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
    expect(
      chart.tuHoaLuu,
      isNotEmpty,
      reason: 'năm xem khác năm sinh → phải có lưu hóa',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LaSoPage(initialInput: input)),
      ),
    );
    await tester.pumpAndSettle();

    bool coChu(String chu) => tester
        .widgetList<Text>(find.byType(Text))
        .any((t) => (t.data ?? '').contains(chu));

    expect(coChu('L.Hóa Lộc'), isTrue);
    expect(coChu('L.Hóa Quyền'), isTrue);
    expect(coChu('L.Hóa Khoa'), isTrue);
    expect(coChu('L.Hóa Kỵ'), isTrue);
    expect(coChu('[L]'), isFalse);
  });
}
