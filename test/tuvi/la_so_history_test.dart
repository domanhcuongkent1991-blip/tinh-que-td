import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

import '../helpers/history_test_helper.dart';

void main() {
  testWidgets('Lập lá số → tự lưu lịch sử phanLoai "tuvi"', (tester) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);

    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [lichSuOverride(db)],
      child: const MaterialApp(home: LaSoPage()),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Họ tên (tùy chọn)'), 'Trần Tử Vi');
    await tester.enterText(find.widgetWithText(TextField, 'Ngày'), '12');
    await tester.enterText(find.widgetWithText(TextField, 'Tháng'), '5');
    await tester.enterText(find.widgetWithText(TextField, 'Năm'), '1990');
    await tester.enterText(find.widgetWithText(TextField, 'Giờ (0–23)'), '8');
    await tester.enterText(find.widgetWithText(TextField, 'Phút'), '30');

    await tester.tap(find.text('Nam'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lập lá số'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lập lá số'));
    await tester.pumpAndSettle();

    // Lá số hiện ra.
    expect(find.text('Lá số — Trần Tử Vi'), findsOneWidget);

    // Lịch sử đã lưu đúng loại và đủ dữ liệu để mở lại.
    final all = await db.getAll();
    expect(all, hasLength(1));
    expect(all.single.phanLoai, 'tuvi');

    final input = TuViInput.fromJson(all.single.inputJson);
    expect(input.hoTen, 'Trần Tử Vi');
    expect(input.nam, 1990);
    expect(input.gioiTinh, GioiTinh.nam);

    final chart = TuViEngine.lap(input);
    expect(all.single.ketQuaJson['tenCuc'], chart.tenCuc);
    expect(all.single.ketQuaJson['napAmBanMenh'], chart.napAmBanMenh);
  });
}
