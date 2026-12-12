import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/disclaimer/first_launch_gate.dart';

void main() {
  testWidgets('lần đầu: hiện màn chào, chưa cho vào app', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MaterialApp(home: FirstLaunchGate(child: Text('NOI_DUNG_APP'))),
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
      const MaterialApp(home: FirstLaunchGate(child: Text('NOI_DUNG_APP'))),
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

  testWidgets('đã đồng ý trước → vào app thẳng, không hiện màn chào', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({kDaDongYMienTruTrachNhiem: true});
    await tester.pumpWidget(
      const MaterialApp(home: FirstLaunchGate(child: Text('NOI_DUNG_APP'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('NOI_DUNG_APP'), findsOneWidget);
    expect(find.text('Đồng ý và bắt đầu'), findsNothing);
  });

  for (final tiLe in [1.3, 2.0]) {
    testWidgets('màn chào 320dp phóng chữ $tiLe× không tràn ngang', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(tiLe)),
            child: child!,
          ),
          home: const FirstLaunchGate(child: Text('NOI_DUNG_APP')),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Cuộn hết màn chào: mọi khung thông tin đều dựng được.
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
