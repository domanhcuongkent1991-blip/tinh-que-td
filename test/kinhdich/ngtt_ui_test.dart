import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/data/ngtt_loader.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/que_chi_tiet_page.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';

/// Nạp trước dữ liệu ngoài fake-async zone.
///
/// `testWidgets` chạy trong fake-async zone: `await` một Future ĐÃ hoàn tất
/// (ví dụ Future đã cache trong `rootBundle`) sẽ không bao giờ được flush →
/// test treo. Vì vậy mọi lần đọc asset phải nằm ở `setUpAll`.
late List<Que> _ques;

Que _que(int kingWen) => _ques.firstWhere((q) => q.kingWen == kingWen);

Future<void> _moTrang(WidgetTester tester, Que que) async {
  await tester.pumpWidget(MaterialApp(home: QueChiTietPage(que: que)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    _ques = await QueDataLoader.loadAll();
    // Làm nóng cache loader Ngô Tất Tố cho các quẻ dùng trong test.
    for (final kw in [1, 2, 33]) {
      await NgttLoader.load(kw);
    }
  });

  testWidgets('có 4 tab: Lời quẻ / Lời hào / Tượng / Giải nghĩa', (tester) async {
    await _moTrang(tester, _que(33));

    expect(find.byType(TabBar), findsOneWidget);
    expect(find.text('Lời quẻ'), findsOneWidget);
    expect(find.text('Lời hào'), findsOneWidget);
    expect(find.text('Tượng'), findsOneWidget);
    expect(find.text('Giải nghĩa'), findsOneWidget);
  });

  testWidgets('tab Lời hào: quẻ 33 có 6 ExpansionTile (Hào 1..6)', (tester) async {
    await _moTrang(tester, _que(33));

    await tester.tap(find.text('Lời hào'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ExpansionTile, 'Hào 1'), findsOneWidget);
    expect(find.widgetWithText(ExpansionTile, 'Hào 6'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsNWidgets(6));
  });

  testWidgets('quẻ 1: nhãn "Dụng hào", KHÔNG vẽ glyph cho hào 7', (tester) async {
    await _moTrang(tester, _que(1));

    await tester.tap(find.text('Lời hào'));
    await tester.pumpAndSettle();

    expect(find.text('Dụng hào'), findsOneWidget);
    // Dụng hào (n=7) không thuộc 6 hào của quẻ → tile của nó không có glyph.
    expect(
      find.descendant(
        of: find.widgetWithText(ExpansionTile, 'Dụng hào'),
        matching: find.byType(HaoGlyph),
      ),
      findsNothing,
    );
    // 6 hào thật thì có glyph.
    expect(
      find.descendant(
        of: find.widgetWithText(ExpansionTile, 'Hào 1'),
        matching: find.byType(HaoGlyph),
      ),
      findsOneWidget,
    );
  });

  testWidgets('quẻ 2: nhãn "Dụng hào" cho hào n=8', (tester) async {
    await _moTrang(tester, _que(2));

    await tester.tap(find.text('Lời hào'));
    await tester.pumpAndSettle();

    expect(find.text('Dụng hào'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ExpansionTile, 'Dụng hào'),
        matching: find.byType(HaoGlyph),
      ),
      findsNothing,
    );
  });

  testWidgets('tab Lời quẻ hiện Thoán từ; tab Giải nghĩa hiện tầng', (tester) async {
    await _moTrang(tester, _que(33));

    expect(find.text('Thoán từ'), findsOneWidget);
    expect(find.text('Thoán truyện'), findsOneWidget);

    await tester.tap(find.text('Giải nghĩa'));
    await tester.pumpAndSettle();
    expect(find.text('Giải nghĩa Ngô Tất Tố'), findsOneWidget);
  });
}
