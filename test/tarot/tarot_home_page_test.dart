import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';
import 'package:tinhque/tarot/pages/deck_picker_page.dart';
import 'package:tinhque/tarot/pages/la_chi_tiet_page.dart';
import 'package:tinhque/tarot/pages/tarot_home_page.dart';
import 'package:tinhque/tarot/pages/widgets/tarot_card_widget.dart';
import 'package:tinhque/tarot/tarot_controller.dart';

/// Màn Tarot — rút bài, lật lá, đọc nghĩa, chặn số lá quá lớn.
///
/// BẪY (2 tầng) — đã xác minh bằng probe:
/// 1. `rootBundle.loadString` cache `Future` SUỐT VÌNH ỨNG DỤNG → Future orphan
///    giữa các test → `await` treo vô hạn. Fix: `rootBundle.clear()` trong
///    `setUp` (xem `test/helpers/history_test_helper.dart`).
/// 2. [TarotDeckRepository] là singleton có `_cache` tĩnh → `invalidate()` buộc
///    phải nạp lại. MÀ `load()` chạm I/O thật (`Directory.exists`) — I/O thật
///    KHÔNG hoàn tất trong fake-async zone của `testWidgets` → treo vô hạn
///    (biểu hiện: spinner quay mãi, `pumpAndSettle` timeout 10 phút).
///    Fix: `invalidate()` rồi nạp lại trong `setUp` — `setUp` chạy NGOÀI
///    fake-async zone nên load thật, không treo.
/// Thu thập id các lá đang hiển thị (mỗi lá đã lật là một [TarotCardWidget]).
///
/// Không quét `Text` toàn trang: phần "Nghĩa các lá" cũng là `Text` và đổi
/// theo chiều lá (thuận/ngược) → không so sánh được giữa 2 lần trộn.
Set<int> _idLaHienThi(WidgetTester tester) => {
  for (final w in tester.widgetList<TarotCardWidget>(
    find.byType(TarotCardWidget),
  ))
    w.cardInDeck.card.id,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Nạp trước 78 lá nghĩa + bộ bài (ngoài fake-async zone).
    await TarotCardRepository.instance.load();
    await TarotDeckRepository.instance.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    TarotDeckRepository.instance.invalidate();
    // Nạp lại NGOÀI fake-async zone (xem bẫy #2 ở trên).
    await TarotDeckRepository.instance.load();
  });

  Widget wrap() =>
      ProviderScope(child: const MaterialApp(home: TarotHomePage()));

  /// Bấm nút theo nhãn hiển thị rồi chờ ổn định.
  Future<void> bamNut(WidgetTester tester, String nhan) async {
    await tester.tap(find.text(nhan));
    await tester.pumpAndSettle();
  }

  group('Tiêu đề bộ bài', () {
    testWidgets('hiện tên bộ "Waite–Smith 1910" + giấy phép', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      expect(find.text('Waite–Smith 1910'), findsOneWidget);
      expect(find.textContaining('Public domain'), findsOneWidget);
      expect(find.textContaining('Pamela Colman Smith'), findsOneWidget);
    });

    testWidgets('chưa rút bài → hiện màn trống', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      expect(find.text('Rút bài để bắt đầu'), findsOneWidget);
      expect(find.text('Lá đã rút (3)'), findsNothing);
    });

    testWidgets('bấm icon "Chọn bộ bài" → mở màn chọn bộ', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Chọn bộ bài'));
      await tester.pumpAndSettle();

      expect(find.byType(DeckPickerPage), findsOneWidget);
      expect(find.text('Bộ bài'), findsOneWidget);
    });
  });

  group('Rút bài', () {
    testWidgets('rút 3 lá → hiện "Lá đã rút (3)"', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');

      expect(find.text('Lá đã rút (3)'), findsOneWidget);
    });

    testWidgets('trước khi lật: tên lá hiển thị "—"', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');

      expect(find.text('—'), findsNWidgets(3));
      expect(find.text('Nghĩa các lá'), findsNothing);
    });

    testWidgets('đổi số lá qua ô "Số lá" → rút đúng số đó', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '5');
      await tester.pumpAndSettle();
      await bamNut(tester, 'Rút bài');

      expect(find.text('Lá đã rút (5)'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(5));
    });
  });

  group('Lật lá', () {
    testWidgets('bấm "Lật lá" → hiện tên lá thật + mục "Nghĩa các lá"', (
      tester,
    ) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      expect(find.text('—'), findsNWidgets(3));

      await bamNut(tester, 'Lật lá');

      expect(find.text('Nghĩa các lá'), findsOneWidget);
      // Tên lá thật hiện thay cho "—".
      expect(find.text('—'), findsNothing);

      // Có tên lá thật trong danh sách (tên lá nằm trong dữ liệu 78 lá).
      expect(find.byType(TarotCardWidget), findsNWidgets(3));
      final tenLa = tester
          .widgetList<TarotCardWidget>(find.byType(TarotCardWidget))
          .map((w) => w.cardInDeck.card.ten)
          .toSet();
      expect(tenLa.length, 3);
      expect(tenLa.any((t) => t.contains('Lá')), isFalse);
    });

    testWidgets('nút "Lật lá" disabled khi chưa rút bài', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      final nut = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Lật lá'),
      );
      expect(nut.onPressed, isNull);
    });

    testWidgets('nút "Lật lá" enabled sau khi rút bài', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');

      final nut = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Lật lá'),
      );
      expect(nut.onPressed, isNotNull);
    });
  });

  group('Xem chi tiết lá', () {
    /// Màn test mặc định chỉ cao 600px → nội dung dưới bị ListView lazy-build
    /// và `find.text` không thấy. Set kích thước như điện thoại thật.
    void setManHinhDienThoai(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('bấm vào lá đã lật → mở trang chi tiết có nghĩa lá', (
      tester,
    ) async {
      setManHinhDienThoai(tester);
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      await bamNut(tester, 'Lật lá');

      // Bấm lá đầu tiên.
      await tester.tap(find.byType(TarotCardWidget).first);
      await tester.pumpAndSettle();

      // Trang chi tiết: tiêu đề "Nghĩa lá" + tên lá ở AppBar.
      expect(find.byType(LaChiTietPage), findsOneWidget);
      expect(find.text('Nghĩa lá'), findsOneWidget);
      expect(find.textContaining('mang tính tham khảo'), findsOneWidget);
    });

    testWidgets('bấm tên lá cũng mở được trang chi tiết', (tester) async {
      setManHinhDienThoai(tester);
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      await bamNut(tester, 'Lật lá');

      final tenDau = tester
          .widgetList<TarotCardWidget>(find.byType(TarotCardWidget))
          .first
          .cardInDeck
          .card
          .ten;
      // Bấm vào chữ tên lá (không phải ảnh) — dùng finder chính xác.
      await tester.tap(find.text(tenDau).first);
      await tester.pumpAndSettle();

      expect(find.byType(LaChiTietPage), findsOneWidget);
    });

    testWidgets('chưa lật thì bấm lá không mở chi tiết', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      // Chưa lật → chưa có TarotCardWidget (chỉ có mặt lưng).
      expect(find.byType(TarotCardWidget), findsNothing);
      expect(find.byType(LaChiTietPage), findsNothing);
    });

    testWidgets('trang chi tiết hiện tên lá và từ khóa', (tester) async {
      setManHinhDienThoai(tester);
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      await bamNut(tester, 'Lật lá');

      final w = tester.widget<TarotCardWidget>(
        find.byType(TarotCardWidget).first,
      );
      final card = w.cardInDeck.card;

      await tester.tap(find.byType(TarotCardWidget).first);
      await tester.pumpAndSettle();

      expect(find.text(card.ten), findsWidgets);
      if (card.tuKhoa.isNotEmpty) {
        expect(find.text(card.tuKhoa.first), findsWidgets);
      }
    });
  });

  group('Chặn số lá quá lớn', () {
    testWidgets('nhập 999 → SnackBar "Mỗi lần chỉ rút tối đa 10 lá."', (
      tester,
    ) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '999');
      await tester.pumpAndSettle();
      await bamNut(tester, 'Rút bài');

      expect(
        find.textContaining('Mỗi lần chỉ rút tối đa 10 lá'),
        findsOneWidget,
      );
      // Vẫn rút được (bị kẹp về 10), không crash.
      expect(find.text('Lá đã rút (10)'), findsOneWidget);
    });
  });

  group('Trộn lại', () {
    testWidgets('"Trộn lại" sau khi lật vẫn giữ số lá', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      await bamNut(tester, 'Lật lá');
      expect(find.text('Lá đã rút (3)'), findsOneWidget);

      await bamNut(tester, 'Trộn lại');

      expect(find.text('Lá đã rút (3)'), findsOneWidget);
      expect(find.text('Nghĩa các lá'), findsOneWidget);
    });

    testWidgets('"Trộn lại" giữ nguyên tập lá', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      await bamNut(tester, 'Lật lá');

      final idTruoc = _idLaHienThi(tester);
      await bamNut(tester, 'Trộn lại');
      final idSau = _idLaHienThi(tester);

      expect(idSau, idTruoc);
    });
  });

  group('Trải bài có vị trí', () {
    void setManHinhDienThoai(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets(
      'chọn Ba lá hành động → rút 3 lá có nhãn vị trí + nghĩa theo vị trí',
      (tester) async {
        setManHinhDienThoai(tester);
        await tester.pumpWidget(wrap());
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Mở cách trải bài'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Ba lá hành động (3 lá)'));
        await tester.tap(find.text('Ba lá hành động (3 lá)'));
        await tester.pumpAndSettle();
        // Trải cố định số lá → ẩn ô nhập số lá.
        expect(find.byType(TextField), findsNothing);

        await bamNut(tester, 'Rút bài');
        expect(find.text('Lá đã rút (3)'), findsOneWidget);
        expect(find.text('Trải bài: Ba lá hành động'), findsOneWidget);
        expect(find.text('1. Tình huống'), findsOneWidget);
        expect(find.text('2. Trở ngại'), findsOneWidget);
        expect(find.text('3. Lời khuyên'), findsOneWidget);

        await bamNut(tester, 'Lật lá');
        expect(find.byType(TarotCardWidget), findsNWidgets(3));
        // Thẻ nghĩa gắn vị trí + câu hỏi của vị trí.
        expect(find.textContaining('1. Tình huống —'), findsOneWidget);
        expect(
          find.text('Điều gì đang cản hoặc làm khó việc này?'),
          findsOneWidget,
        );
      },
    );

    testWidgets('chọn Thập tự Celtic → rút đúng 10 lá không trùng vị trí', (
      tester,
    ) async {
      setManHinhDienThoai(tester);
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Mở cách trải bài'));
      await tester.pumpAndSettle();
      // Lần đầu trong màn chọn trải: tên đầy đủ kèm tên Anh gốc.
      await tester.ensureVisible(
        find.text('Thập tự Celtic (Celtic Cross) (10 lá)'),
      );
      await tester.tap(find.text('Thập tự Celtic (Celtic Cross) (10 lá)'));
      await tester.pumpAndSettle();
      // Sau đó chỉ dùng tên Việt ngắn.
      expect(
        find.text('Cách trải bài: Thập tự Celtic (10 lá)'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();

      await bamNut(tester, 'Rút bài');
      expect(find.text('Lá đã rút (10)'), findsOneWidget);
      expect(find.text('1. Hiện tại'), findsOneWidget);
      expect(find.text('10. Kết quả hướng tới'), findsOneWidget);
    });

    testWidgets('mặc định vẫn rút tự do có ô số lá, chọn trải thu gọn', (
      tester,
    ) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();
      // Thu gọn: chỉ hiện hàng tóm tắt, chưa hiện các chip lựa chọn.
      expect(find.text('Cách trải bài: Rút tự do'), findsOneWidget);
      expect(find.text('Ba lá hành động (3 lá)'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      // Bấm nút mở → hiện lựa chọn; chọn xong tự thu gọn lại.
      await tester.tap(find.byTooltip('Mở cách trải bài'));
      await tester.pumpAndSettle();
      expect(find.text('Ba lá hành động (3 lá)'), findsOneWidget);
      await tester.tap(find.text('Ba lá hành động (3 lá)'));
      await tester.pumpAndSettle();
      expect(
        find.text('Cách trải bài: Ba lá hành động (3 lá)'),
        findsOneWidget,
      );
      expect(find.text('Thập tự Celtic (Celtic Cross) (10 lá)'), findsNothing);
    });
  });

  group('Trạng thái lỗi', () {
    testWidgets('lỗi nạp bộ bài → hiện thông báo, không crash', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tarotDeckProvider.overrideWithBuild(
              (ref, notifier) => throw StateError('LỖI MÔ PHỎNG'),
            ),
          ],
          child: const MaterialApp(home: TarotHomePage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không nạp được bộ bài'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      // Lỗi thô không lộ ra giao diện.
      expect(find.textContaining('LỖI MÔ PHỎNG'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('không có bộ bài nào → hiện "Chưa có bộ bài nào."', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tarotDeckProvider.overrideWithBuild((ref, notifier) => null),
          ],
          child: const MaterialApp(home: TarotHomePage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có bộ bài nào.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('TarotDrawController', () {
    test('draw() → clear() → danh sách lá rỗng', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Bộ đã nạp sẵn trong `setUp` (ngoài fake-async zone).
      await container.read(tarotDeckProvider.future);
      await container.read(tarotDrawProvider.notifier).draw(3);

      expect(container.read(tarotDrawProvider).length, 3);

      container.read(tarotDrawProvider.notifier).clear();

      expect(container.read(tarotDrawProvider), isEmpty);
    });

    test('draw() với bộ rỗng → không rút được lá nào', () async {
      final container = ProviderContainer(
        overrides: [
          tarotDeckProvider.overrideWithBuild((ref, notifier) => null),
        ],
      );
      addTearDown(container.dispose);

      await container.read(tarotDrawProvider.notifier).draw(3);

      expect(container.read(tarotDrawProvider), isEmpty);
    });
  });
}
