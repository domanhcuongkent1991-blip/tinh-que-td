import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/disclaimer/first_launch_gate.dart';

void main() {
  testWidgets('lần đầu: hiện màn chào, chưa cho vào app', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MaterialApp(
        home: FirstLaunchGate(child: Text('NOI_DUNG_APP')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NOI_DUNG_APP'), findsNothing);
    expect(find.text('Tinh Quẻ'), findsOneWidget);
    expect(find.text('Đồng ý và bắt đầu'), findsOneWidget);
    expect(find.textContaining('Miễn trừ trách nhiệm'), findsOneWidget);
  });

  testWidgets('bấm đồng ý → vào app và ghi cờ', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MaterialApp(
        home: FirstLaunchGate(child: Text('NOI_DUNG_APP')),
      ),
    );
    await tester.pumpAndSettle();

    // Màn chào dài hơn viewport test: cuộn tới nút trước khi bấm.
    await tester.ensureVisible(find.text('Đồng ý và bắt đầu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đồng ý và bắt đầu'));
    await tester.pumpAndSettle();

    expect(find.text('NOI_DUNG_APP'), findsOneWidget);
    expect(find.text('Đồng ý và bắt đầu'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kDaDongYMienTruTrachNhiem), isTrue);
  });

  testWidgets('đã đồng ý trước → vào app thẳng, không hiện màn chào', (tester) async {
    SharedPreferences.setMockInitialValues({
      kDaDongYMienTruTrachNhiem: true,
    });
    await tester.pumpWidget(
      const MaterialApp(
        home: FirstLaunchGate(child: Text('NOI_DUNG_APP')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NOI_DUNG_APP'), findsOneWidget);
    expect(find.text('Đồng ý và bắt đầu'), findsNothing);
  });
}
