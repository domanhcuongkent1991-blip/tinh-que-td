// Smoke test boot app: 4 tab hiển thị, tab Kinh Dịch là màn mặc định.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/app.dart';

import 'helpers/history_test_helper.dart';

void main() {
  testWidgets('App boot — 4 tab + tab Kinh Dịch mặc định',
      (WidgetTester tester) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [lichSuOverride(db)],
      child: const App(),
    ));
    await tester.pumpAndSettle();

    // 4 tab bottom nav + card Tarot/Tử Vi trên home → findsWidgets
    expect(find.text('Kinh Dịch'), findsWidgets);
    expect(find.text('Tarot'), findsWidgets);
    expect(find.text('Tử Vi'), findsWidgets);
    expect(find.text('Lịch sử'), findsOneWidget);

    // Tab mặc định là Kinh Dịch (title appbar)
    expect(find.text('Tinh Quẻ'), findsOneWidget);
  });
}
