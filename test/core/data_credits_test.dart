import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/app.dart';
import 'package:tinhque/core/data_credits/data_credits_page.dart';

import '../helpers/history_test_helper.dart';
import '../helpers/ngtt_preload.dart';

/// Task 12 — màn "Nguồn dữ liệu" (credits) + disclaimer.

/// Vùng cuộn của trang hiện tại.
///
/// Trang dài dùng `ListView` (lazy). Màn chi tiết quẻ (Phase 2B) dùng
/// `TabBarView` + `SingleChildScrollView` → không có `ListView`.
/// Trả về `null` nếu trang không có vùng cuộn nào (nội dung đã hiện hết).
Finder? _vungCuon(WidgetTester tester) {
  if (find.byType(ListView).evaluate().isNotEmpty) {
    return find.byType(ListView).last;
  }
  if (find.byType(Scrollable).evaluate().isNotEmpty) {
    return find.byType(Scrollable).last;
  }
  return null;
}

/// ListView là lazy → widget ở dưới fold chưa được build.
/// Cuộn ListView cho tới khi `finder` có kết quả (hoặc hết trang).
Future<void> cuonDen(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 12; i++) {
    if (finder.evaluate().isNotEmpty) return;
    final vung = _vungCuon(tester);
    if (vung == null) return;
    await tester.drag(vung, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
}

/// Cuộn cho tới khi `finder` CÓ và nằm trong viewport (để tap được).
Future<void> cuonDenTrongViewport(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 12; i++) {
    final els = finder.evaluate();
    if (els.isNotEmpty) {
      final box = tester.getRect(finder.first);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      if (box.top >= 0 && box.bottom <= screen.height) return;
    }
    final vung = _vungCuon(tester);
    if (vung == null) return;
    await tester.drag(vung, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
}

/// Cuộn hết ListView và gom MỌI text đã hiện ra (kể cả phần đã build rồi bị
/// thay thế) — dùng để kiểm nội dung của trang dài có lazy build.
Future<String> thuThapToanBoText(WidgetTester tester) async {
  final buf = StringBuffer();
  for (var i = 0; i < 12; i++) {
    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      final d = t.data;
      if (d != null) {
        buf.write(d);
        buf.write('\n');
      }
    }
    final vung = _vungCuon(tester);
    if (vung == null) break;
    await tester.drag(vung, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  return buf.toString();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Nội dung Ngô Tất Tố phải nạp ngoài fake-async zone (xem helpers/ngtt_preload.dart).
  setUpAll(preloadNgtt);

  testWidgets('Màn nguồn dữ liệu liệt kê ĐÚNG 15 mục', (
    WidgetTester tester,
  ) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
    );
    await tester.pumpAndSettle();

    // Mở từ Cài đặt → "Nguồn dữ liệu"
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    await cuonDen(tester, find.text('Nguồn dữ liệu'));
    await tester.tap(find.text('Nguồn dữ liệu'));
    await tester.pumpAndSettle();

    expect(find.byType(DataCreditsPage), findsOneWidget);

    final toanBoText = await thuThapToanBoText(tester);
    for (final tenNguon in const [
      'Nhat Nguyệt',
      'opencosmos-ai/iching',
      'vnlunar',
      'Noto Serif',
      'Ngô Tất Tố',
      'ziwei_core',
    ]) {
      expect(toanBoText, contains(tenNguon), reason: 'thiếu nguồn "$tenNguon"');
    }
  });

  testWidgets('Credits ghi đúng license thực tế của từng nguồn', (
    WidgetTester tester,
  ) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    await cuonDen(tester, find.text('Nguồn dữ liệu'));
    await tester.tap(find.text('Nguồn dữ liệu'));
    await tester.pumpAndSettle();

    final credit = DataCreditsPage.credits;

    expect(credit.length, 15, reason: 'phải đúng 15 mục');

    // CC BY 4.0
    expect(
      credit.firstWhere((c) => c.ten.contains('Nhat Nguyệt')).license,
      contains('CC BY 4.0'),
    );
    // tinix/Wilhelm không còn trong asset → không khai nữa
    expect(credit.any((c) => c.ten.contains('tinix')), isFalse);
    expect(credit.any((c) => c.ten.contains('wilhelm')), isFalse);
    expect(
      credit.firstWhere((c) => c.ten.contains('ziwei_core')).license,
      contains('MPL-2.0'),
    );
    // opencosmos CC0
    expect(
      credit.firstWhere((c) => c.ten.contains('opencosmos')).license,
      contains('CC0'),
    );
    // vnlunar BSD-3
    expect(
      credit.firstWhere((c) => c.ten.contains('vnlunar')).license,
      contains('BSD-3'),
    );
    // Dữ liệu nghĩa sao Tử Vi — CC BY-NC (chốt phương án A: NC làm nền)
    expect(
      credit.firstWhere((c) => c.ten.contains('ziwei-knowledge')).license,
      contains('CC BY-NC'),
    );
    // Quy tắc lập lá số gốc từ package nhatnguyet — MIT cho phần mã
    expect(
      credit.firstWhere((c) => c.ten.contains('nhatnguyet 0.4.0')).license,
      contains('MIT'),
    );
    // ziwei-knowledge: diễn giải nguyên văn 2.016 mục, KHÔNG ghi "nền đối chiếu"
    final ziwei = credit.firstWhere((c) => c.ten.contains('ziwei-knowledge'));
    expect(ziwei.dungCho, contains('2.016'));
    expect(ziwei.dungCho, contains('nguyên văn'));
    expect(credit.any((c) => c.dungCho.contains('nền đối chiếu')), isFalse);
    // Bộ Waite–Smith 1910: public domain, tên mới
    final waite = credit.firstWhere((c) => c.ten.contains('Waite–Smith'));
    expect(waite.license, contains('phạm vi công cộng'));
    // 2 bộ Việt + Con đường Tơ lụa: ảnh do AI tạo, không ghi "tự thiết kế"
    for (final tenBo in ['Sơ Khai', 'Hàng Trống Thăng Long', 'Silk Road']) {
      final bo = credit.firstWhere((c) => c.ten.contains(tenBo));
      expect(bo.license, contains('AI tạo'), reason: tenBo);
      expect(
        bo.license.toLowerCase(),
        isNot(contains('tự thiết kế')),
        reason: tenBo,
      );
    }
    // Nghĩa Tarot + diễn giải tự viết; Font Awesome CC BY 4.0 (ngựa Dịch Mã)
    expect(
      credit.firstWhere((c) => c.ten.contains('Nghĩa Tarot')).license,
      contains('Tự viết'),
    );
    expect(
      credit.firstWhere((c) => c.ten.contains('Font Awesome')).license,
      contains('CC BY 4.0'),
    );
    // Ngô Tất Tố: quyền nhân thân
    expect(
      credit.firstWhere((c) => c.ten.contains('Ngô Tất Tố')).dungCho,
      contains('Quyền nhân thân'),
    );
  });

  testWidgets('Không còn banner cảnh báo ở trang kết quả gieo', (
    WidgetTester tester,
  ) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
    );
    await tester.pumpAndSettle();

    // App mở vào Lịch; sang tab Kinh Dịch trước.
    await tester.tap(find.text('Kinh Dịch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gieo quẻ'));
    await tester.pumpAndSettle();
    // Ô nhập số nằm dưới fold → cuộn tới trước khi nhập.
    await cuonDen(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField).at(0), '17');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.text('Gieo theo số'));
    await tester.pumpAndSettle();

    // Cuộn hết trang rồi thu text để chắc banner không còn ở dưới fold.
    final toanBoText = await thuThapToanBoText(tester);
    expect(toanBoText, isNot(contains('tham khảo tinh thần')));
    expect(toanBoText, isNot(contains('không phải lời khuyên')));
  });

  testWidgets('Không còn banner cảnh báo ở màn chi tiết quẻ', (
    WidgetTester tester,
  ) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
    );
    await tester.pumpAndSettle();

    // App mở vào Lịch; sang tab Kinh Dịch trước.
    await tester.tap(find.text('Kinh Dịch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gieo quẻ'));
    await tester.pumpAndSettle();
    // Ô nhập số nằm dưới fold → cuộn tới trước khi nhập.
    await cuonDen(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField).at(0), '17');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.text('Gieo theo số'));
    await tester.pumpAndSettle();

    await cuonDenTrongViewport(tester, find.text('Chi tiết quẻ gốc'));
    await tester.tap(find.text('Chi tiết quẻ gốc'));
    await tester.pumpAndSettle();

    // Cuộn hết trang rồi thu text để chắc banner không còn ở dưới fold.
    final toanBoText = await thuThapToanBoText(tester);
    expect(toanBoText, isNot(contains('tham khảo tinh thần')));
  });
}
