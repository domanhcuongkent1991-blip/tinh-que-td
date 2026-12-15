import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

void main() {
  testWidgets('chi tiết cung: mở tile sao → hiện nghĩa diễn giải offline', (
    tester,
  ) async {
    final input = TuViInput(
      ngay: 12,
      thang: 5,
      nam: 1990,
      gio: 8,
      phut: 30,
      gioiTinh: GioiTinh.nam,
      hoTen: 'Trần Tử Vi',
    );
    final chart = TuViEngine.lap(input);
    final chiTV = chart.cung.indexWhere(
      (c) => c.sao.any((s) => s.ten == 'Tử Vi'),
    );
    final c = chart.cung[chiTV];
    final tenO =
        'Cung ${tenCung[c.chiCung]} — ${tenCan[c.can]} ${tenChi[c.chi]}';

    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LaSoPage(initialInput: input)),
      ),
    );
    await tester.pumpAndSettle();

    // Tap ô cung có Tử Vi → sheet mở sau khi nền diễn giải tải xong
    // (rootBundle là async thật trong test — poll bằng runAsync).
    // Chuyến 2013: thẻ Luận nhanh trước bàn lá số, cuộn tới ô cung.
    await tester.ensureVisible(
      find.bySemanticsLabel(RegExp('sao chính.*Tử Vi')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('sao chính.*Tử Vi')));
    await tester.runAsync(() async {
      for (var i = 0; i < 100; i++) {
        if (find.text(tenO).evaluate().isNotEmpty) return;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    expect(find.text(tenO), findsOneWidget);

    // Tap tile sao Tử Vi trong sheet → nghĩa hiện.
    await tester.tap(find.textContaining('Tử Vi').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('đế vương'), findsOneWidget);
  });

  testWidgets('nhập âm lịch → ô giữa mẫu 4 ghi Âm Nam, ngày âm 3/8', (
    tester,
  ) async {
    final input = TuViInput(
      ngay: 3,
      thang: 8,
      nam: 1991,
      gio: 8,
      phut: 30,
      gioiTinh: GioiTinh.nam,
      hoTen: 'alo',
      laAmLich: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LaSoPage(initialInput: input)),
      ),
    );
    await tester.pumpAndSettle();

    // Ô giữa mẫu 4: Năm/Tháng/Ngày âm từng hàng + Âm Dương.
    expect(find.text('Âm Nam'), findsOneWidget);
    expect(find.text('Dương Nam'), findsNothing);
    expect(find.text('1991'), findsWidgets);
    expect(find.text('3'), findsWidgets);
  });
}
