import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/app.dart';

import '../helpers/history_test_helper.dart';

/// Task 10 — hành vi dialog AI khi chưa cấu hình key.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({}); // chưa có key
  });

  testWidgets('Bấm "Luận giải sâu" khi chưa có key → dialog hướng dẫn cấu hình',
      (WidgetTester tester) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [lichSuOverride(db)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kinh Dịch')); // app mở vào Lịch
    await tester.pumpAndSettle();

    await tester.tap(find.text('GIEO QUẺ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '17');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.text('Gieo theo số'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Luận giải sâu'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luận giải sâu'));
    await tester.pumpAndSettle();

    expect(find.text('Chưa cấu hình AI'), findsOneWidget);
    expect(find.textContaining('Cài đặt'), findsWidgets);
    // Nút đóng (đóng = hủy, không lưu)
    expect(find.text('Đóng'), findsOneWidget);
  });
}
