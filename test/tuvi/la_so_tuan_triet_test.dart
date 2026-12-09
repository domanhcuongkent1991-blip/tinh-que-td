import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

// File riêng: cache loader diễn giải tĩnh không dính vùng async
// của test chi tiết cung khác trong cùng file.
void main() {
  testWidgets('chi tiết cung Tuần/Triệt: mở tile → hiện diễn giải', (
    tester,
  ) async {
    // Lá tham chiếu 10/9/1991 02:00 nam: Tuần Tuất/Hợi, Triệt Thìn/Tỵ.
    final input = TuViInput(
      ngay: 10,
      thang: 9,
      nam: 1991,
      gio: 2,
      phut: 0,
      gioiTinh: GioiTinh.nam,
      namXem: 2026,
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LaSoPage(initialInput: input)),
      ),
    );
    await tester.pumpAndSettle();

    // Bấm nhãn Tuần trên ô cung → sheet chi tiết mở.
    await tester.ensureVisible(find.text('Tuần').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tuần').first);
    await tester.runAsync(() async {
      for (var i = 0; i < 250; i++) {
        if (find.byType(ExpansionTile).evaluate().isNotEmpty) return;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    expect(find.byType(ExpansionTile), findsWidgets);
    // Tile đầu tiên trong sheet là Tuần (trước các sao của cung).
    final tileTuan = find.descendant(
      of: find.byType(ExpansionTile).first,
      matching: find.text('Tuần'),
    );
    expect(tileTuan, findsOneWidget);
    await tester.ensureVisible(tileTuan);
    await tester.pumpAndSettle();
    await tester.tap(tileTuan);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tuần Trung Không Vong'), findsOneWidget);
  });
}
