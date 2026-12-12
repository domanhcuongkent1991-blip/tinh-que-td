import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/app.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';

import '../helpers/history_test_helper.dart';

void main() {
  testWidgets(
    'Trang chủ Kinh Dịch: thẻ Gieo quẻ + 2 thẻ module + quẻ gần nhất',
    (WidgetTester tester) async {
      final db = await moLichSuInMemory();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kinh Dịch')); // app mở vào Lịch
      await tester.pumpAndSettle();

      expect(find.text('Gieo quẻ'), findsOneWidget);
      expect(find.text('Tarot'), findsWidgets); // card + tab
      expect(find.text('Tử Vi'), findsWidgets); // card + tab
      expect(find.text('Rút bài, đọc nghĩa'), findsOneWidget);
      expect(find.text('Lập lá số 12 cung'), findsOneWidget);
      expect(find.text('Đang phát triển'), findsNothing);
      expect(find.text('Quẻ gần nhất'), findsOneWidget);
      expect(find.text('Chưa có quẻ nào'), findsOneWidget);
    },
  );

  testWidgets('Bấm Gieo quẻ → màn gieo có 2 nút chế độ cao ≥48dp', (
    WidgetTester tester,
  ) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kinh Dịch')); // app mở vào Lịch
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gieo quẻ'));
    await tester.pumpAndSettle();

    expect(find.text('Gieo quẻ'), findsOneWidget); // appbar
    expect(find.text('Gieo theo giờ hiện tại'), findsOneWidget);
    expect(find.text('Gieo theo số'), findsOneWidget);
    expect(find.text('Mai Hoa — theo giờ hiện tại'), findsOneWidget);
    expect(find.text('Gieo theo 2 số tùy hứng'), findsOneWidget);
    // Nút chính giấy dó — vùng chạm cao tối thiểu 48dp.
    final nut = find.ancestor(
      of: find.text('Gieo theo giờ hiện tại'),
      matching: find.byType(GiayDoPrimaryButton),
    );
    expect(nut, findsOneWidget);
    expect(tester.getSize(nut).height, greaterThanOrEqualTo(48));
  });

  testWidgets('Validation: 0 / abc / rỗng → SnackBar lỗi, KHÔNG navigate', (
    WidgetTester tester,
  ) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kinh Dịch')); // app mở vào Lịch
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gieo quẻ'));
    await tester.pumpAndSettle();

    Future<void> thu(String v1, String v2) async {
      await tester.enterText(find.byType(TextField).at(0), v1);
      await tester.enterText(find.byType(TextField).at(1), v2);
      await tester.tap(find.text('Gieo theo số'));
      await tester.pump(); // SnackBar hiện
      expect(
        find.text('Nhập 2 số nguyên từ 1 trở lên, ví dụ 17 và 8.'),
        findsOneWidget,
      );
      // vẫn ở GieoPage
      expect(find.text('Gieo theo 2 số tùy hứng'), findsOneWidget);
      // đóng SnackBar để vòng tiếp theo sạch
      await tester.pump(const Duration(seconds: 4));
    }

    await thu('0', '8');
    await thu('-1', '8');
    await thu('abc', '8');
    await thu('3.5', '8');
    await thu('17', '');
  });

  testWidgets('Gieo 17/8 → KetQuaPage hiện tên quẻ + Hào N động + quẻ biến', (
    WidgetTester tester,
  ) async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kinh Dịch')); // app mở vào Lịch
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gieo quẻ'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '17');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.text('Gieo theo số'));
    await tester.pumpAndSettle();

    // KetQuaPage: nhãn hào động (theo giờ) + nhãn quẻ biến
    expect(find.textContaining('Hào'), findsWidgets);
    expect(find.text('Quẻ biến'), findsOneWidget);
    // Tự lưu lịch sử: hiện trạng thái, không nút lưu giả.
    expect(find.text('Đã lưu vào lịch sử'), findsOneWidget);
    // ListView lazy — cuộn tới cuối để dựng các mục dưới màn hình.
    await tester.scrollUntilVisible(
      find.text('Câu hỏi của bạn (không bắt buộc)'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    // Tiêu đề mục + nút cùng chữ; đã lưu lịch sử tự động, không nút lưu giả.
    expect(find.text('Hỏi AI luận giải'), findsNWidgets(2));
    expect(find.text('Chi tiết quẻ gốc'), findsOneWidget);
    expect(find.text('Chi tiết quẻ biến'), findsOneWidget);
    expect(find.text('Luận giải sâu'), findsNothing);
    expect(find.text('Đoán giải'), findsNothing);
  });
}
