/// Test bố cục biên chuyến 12/12/2026: xoay màn (ngang), safe-area
/// ngang tai thỏ, cỡ chữ hệ thống > 1,3×, dialog Kỳ Môn cuộn được
/// ở màn thấp (S6 + mục nhỏ 5/6 báo cáo bug).
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/nav/main_shell.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';

import '../kymon/kymon_ban_mau.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Font Inter thật: font Ahem mặc định của test rộng 1em/ký tự,
    // gây tràn giả ở màn hẹp (cùng lý do ban_page_test nạp font).
    final loader = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter[opsz,wght].ttf'));
    await loader.load();
  });

  void datMan(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('thanh điều hướng: ngang 800×360 + safe-area + chữ 1,6×', (
    tester,
  ) async {
    datMan(tester, const Size(800, 360));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.6),
            padding: const EdgeInsets.only(left: 44, right: 44),
          ),
          child: child!,
        ),
        home: Scaffold(
          bottomNavigationBar: MainNavBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final nhan in ['Kinh Dịch', 'Tarot', 'Tử Vi', 'Kỳ Môn', 'Lịch sử']) {
      expect(find.text(nhan), findsOneWidget);
    }
    // Nhãn đầu/cuối không lấn vùng tai thỏ 44dp hai bên.
    expect(
      tester.getRect(find.text('Kinh Dịch')).left,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getRect(find.text('Lịch sử')).right,
      lessThanOrEqualTo(800 - 44),
    );
  });

  testWidgets('bàn Kỳ Môn xoay ngang 800×360 + chữ 1,6× không tràn', (
    tester,
  ) async {
    datMan(tester, const Size(800, 360));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
          home: BanPage(ban: banMau()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Thương Môn'), findsWidgets);
  });

  testWidgets('dialog cách cục dài cuộn được ở 320×360 + chữ 1,3× (S6)', (
    tester,
  ) async {
    datMan(tester, const Size(320, 360));
    final dai = 'Đoạn diễn giải dài. ' * 60; // ~1200 ký tự
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: BanPage(
            ban: banMau(),
            cachCuc: [
              KyMonCachCucHienThi(
                ten: 'Cách cục dài',
                soCung: 1,
                tomTat: 'Tóm tắt',
                catHung: 'Hung',
                dienGiai: dai,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cách cục dài'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cách cục dài'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Nội dung dialog nằm trong vùng cuộn và nút Đóng tới được.
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
    expect(find.text('Đóng'), findsOneWidget);
    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
