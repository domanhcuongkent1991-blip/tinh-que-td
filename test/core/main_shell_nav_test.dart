// Thanh điều hướng dưới 5 mục — nhãn không bị cắt ở màn hẹp + cỡ chữ
// hệ thống lớn (lỗi D3 đối chiếu 12/12/2026: "Lịch sử" cắt mép phải).
//
// Số đo font Inter thật (nạp FontLoader trong setUpAll — không nạp thì
// test dùng font Ahem, mỗi ký tự rộng 1em, nhãn nào cũng "tràn" giả):
// nhãn dài nhất "Kinh Dịch" đậm 12sp rộng 55,6dp ở cỡ chữ 1,0 và
// 72,2dp ở 1,3; ô một mục ở màn 320dp chỉ 64dp, màn 360dp là 72dp.
// MainNavBar phải tự co cỡ chữ nhãn để cả 5 nhãn lọt ô, hiện đủ 1 dòng.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/nav/main_shell.dart';
import 'package:tinhque/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const nhan = ['Kinh Dịch', 'Tarot', 'Tử Vi', 'Kỳ Môn', 'Lịch sử'];

  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter[opsz,wght].ttf'));
    await inter.load();
  });

  Future<void> bomThanh(
    WidgetTester tester, {
    required double beNgang,
    required double tiLeChu,
    int mucChon = 4,
    ValueChanged<int>? khiChon,
  }) async {
    tester.view.physicalSize = Size(beNgang, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(tiLeChu)),
          child: child!,
        ),
        home: Scaffold(
          bottomNavigationBar: MainNavBar(
            selectedIndex: mucChon,
            onDestinationSelected: khiChon ?? (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void kiemNhanVuaMan(WidgetTester tester, double beNgang) {
    expect(tester.takeException(), isNull, reason: 'không tràn bố cục');
    final beNgangO = beNgang / nhan.length;
    for (var i = 0; i < nhan.length; i++) {
      final tim = find.text(nhan[i]);
      expect(tim, findsOneWidget, reason: 'nhãn "${nhan[i]}" hiện đủ');
      final rect = tester.getRect(tim);
      // Nhãn nằm trọn trong ô của nó (không lấn ô bên, không cắt mép màn).
      expect(
        rect.left,
        greaterThanOrEqualTo(beNgangO * i),
        reason: '"${nhan[i]}" không lấn trái ô',
      );
      expect(
        rect.right,
        lessThanOrEqualTo(beNgangO * (i + 1)),
        reason: '"${nhan[i]}" không lấn phải ô / cắt mép phải',
      );
      // Một dòng: cao nhãn < 2 dòng chữ (12sp × 1,3 ≈ 19dp/dòng).
      expect(
        rect.height,
        lessThan(28),
        reason: '"${nhan[i]}" không ngắt thành 2 dòng',
      );
    }
    // Riêng "Lịch sử" ở ô cuối: mép phải phải cách mép màn hình.
    expect(tester.getRect(find.text('Lịch sử')).right, lessThan(beNgang));
  }

  testWidgets('320dp + cỡ chữ 1,3: 5 nhãn vừa ô, "Lịch sử" hiện đủ', (
    tester,
  ) async {
    await bomThanh(tester, beNgang: 320, tiLeChu: 1.3);
    kiemNhanVuaMan(tester, 320);
    // Cỡ chữ nhãn đã co dưới 12sp gốc để vừa ô 64dp.
    final chu = tester.widget<Text>(find.text('Lịch sử'));
    expect(chu.style!.fontSize, lessThan(12));
    expect(chu.style!.fontSize, greaterThanOrEqualTo(8.5));
  });

  testWidgets('360dp + cỡ chữ 1,3: 5 nhãn vừa ô, "Lịch sử" hiện đủ', (
    tester,
  ) async {
    await bomThanh(tester, beNgang: 360, tiLeChu: 1.3);
    kiemNhanVuaMan(tester, 360);
  });

  testWidgets('360dp + cỡ chữ 1,0: giữ nguyên 12sp của theme, không co oan', (
    tester,
  ) async {
    await bomThanh(tester, beNgang: 360, tiLeChu: 1.0);
    kiemNhanVuaMan(tester, 360);
    final chu = tester.widget<Text>(find.text('Lịch sử'));
    expect(chu.style!.fontSize, 12);
  });

  testWidgets('bấm "Lịch sử" gọi đúng mục 4', (tester) async {
    int? daChon;
    await bomThanh(
      tester,
      beNgang: 320,
      tiLeChu: 1.3,
      mucChon: 0,
      khiChon: (i) => daChon = i,
    );
    await tester.tap(find.text('Lịch sử'));
    await tester.pumpAndSettle();
    expect(daChon, 4);
  });
}
