// Smoke test boot app: 5 tab hiển thị, mở app vào tab Lịch
// (thẻ Hôm nay đầu màn, không trang chủ riêng — quyết 12/12/2026).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/app.dart';

import 'helpers/history_test_helper.dart';

void main() {
  testWidgets('App boot — 5 tab + mở vào Lịch',
      (WidgetTester tester) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [lichSuOverride(db)],
      child: const App(),
    ));
    await tester.pumpAndSettle();

    // 5 tab bottom nav: Lịch | Kinh Dịch | Tarot | Tử Vi | Kỳ Môn
    for (final nhan in ['Lịch', 'Kinh Dịch', 'Tarot', 'Tử Vi', 'Kỳ Môn']) {
      expect(find.text(nhan), findsWidgets, reason: 'thiếu tab $nhan');
    }
    // Không còn tab Lịch sử; Lịch sử là biểu tượng góc phải appbar.
    expect(find.text('Lịch sử'), findsNothing);
    expect(find.byIcon(Icons.history), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);

    // Màn mặc định là Lịch tháng với thẻ Hôm nay.
    expect(find.textContaining('HÔM NAY'), findsOneWidget);
  });
}
