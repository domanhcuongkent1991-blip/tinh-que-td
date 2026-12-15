import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 không export `Override` ra public API của `flutter_riverpod.dart`
// → phải import riêng từ `misc.dart` (xem `test/helpers/history_test_helper.dart`).
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/tarot/data/tarot_deck_preference.dart';
import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';
import 'package:tinhque/tarot/pages/deck_picker_page.dart';
import 'package:tinhque/tarot/tarot_controller.dart';

/// Màn chọn bộ bài — danh sách bộ, bộ đang chọn, lưu lựa chọn.
///
/// BẪY (2 tầng) — đã xác minh bằng probe (xem `tarot_home_page_test.dart`):
/// 1. `rootBundle.clear()` trong `setUp` để không dùng Future orphan của
///    `CachingAssetBundle._stringCache`.
/// 2. [TarotDeckRepository] là singleton có `_cache` tĩnh; `load()` chạm I/O
///    thật → KHÔNG hoàn tất trong fake-async zone của `testWidgets` → treo.
///    Fix: `invalidate()` rồi nạp lại trong `setUp` (ngoài fake-async zone).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/path_provider');

  late Directory tempRoot;

  setUpAll(() async {
    await TarotCardRepository.instance.load();
    await TarotDeckRepository.instance.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    TarotDeckRepository.instance.invalidate();

    tempRoot = Directory(
      '${Directory.systemTemp.path}/tinhque_picker_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    tempRoot.createSync(recursive: true);

    // Trỏ `path_provider` về thư mục tạm (bộ người dùng thêm nằm ở đó).
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'getApplicationDocumentsDirectory':
            case 'getApplicationSupportDirectory':
            case 'getTemporaryDirectory':
              return tempRoot.path;
            default:
              return null;
          }
        });

    // Tạo sẵn một bộ người dùng thêm (ảnh thật) để test nhánh `Image.file`.
    final dir = Directory('${tempRoot.path}/tarot/decks/bo_user');
    dir.createSync(recursive: true);
    final f = File('${dir.path}/cards/0.webp');
    f.parent.createSync(recursive: true);
    // Copy ảnh thật của bộ mặc định để `Image.file` đọc được.
    File('assets/tarot/decks/rws_1910/cards/00_the_fool.webp').copySync(f.path);
    File('assets/tarot/decks/rws_1910/back.webp')
        .copySync('${dir.path}/back.webp');
    File('${dir.path}/manifest.json').writeAsStringSync(
      '{"id":"bo_user","ten":"Bo cua toi",'
      '"anhLung":"back.webp",'
      '"la":[{"id":0,"file":"cards/0.webp"}]}',
    );

    // Nạp lại NGOÀI fake-async zone (xem bẫy #2 ở trên).
    await TarotDeckRepository.instance.load();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TarotDeckRepository.instance.invalidate();
    rootBundle.clear();
    if (tempRoot.existsSync()) {
      tempRoot.deleteSync(recursive: true);
    }
  });

  Widget wrap({List<Override> overrides = const []}) => ProviderScope(
    overrides: overrides,
    child: const MaterialApp(home: DeckPickerPage()),
  );

  group('Danh sách bộ bài', () {
    testWidgets('hiện bộ mặc định trong danh sách', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      expect(find.text('Waite–Smith 1910'), findsOneWidget);
      expect(find.text('Bộ bài'), findsOneWidget);
    });

    testWidgets('hiện mục hướng dẫn thêm bộ', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();
      // 4 bộ đóng gói + bộ user đẩy mục hướng dẫn xuống dưới màn hình.
      await tester.scrollUntilVisible(find.text('Thêm bộ bài của bạn'), 200);
      await tester.pumpAndSettle();

      expect(find.text('Thêm bộ bài của bạn'), findsOneWidget);
      // Hướng dẫn hiện thư mục THẬT code đọc (thư mục tạm trong test),
      // không lộ tên tệp/thư mục nội bộ hay đường dẫn tài liệu.
      final duongDan = tester.widget<SelectableText>(
        find.byType(SelectableText),
      );
      expect(duongDan.data, contains('${tempRoot.path}/tarot/decks'));
      expect(find.textContaining('manifest'), findsNothing);
      expect(find.textContaining('docs/'), findsNothing);
      expect(find.textContaining('<ten-bo>'), findsNothing);
    });

    testWidgets('bộ vừa chép vào sau khi đã nạp cache → mở màn là thấy ngay', (
      tester,
    ) async {
      // Cache đã nạp trong setUp (chưa có bo_moi). Chép thêm bộ mới.
      final dir = Directory('${tempRoot.path}/tarot/decks/bo_moi');
      dir.createSync(recursive: true);
      final f = File('${dir.path}/cards/0.webp');
      f.parent.createSync(recursive: true);
      File('assets/tarot/decks/rws_1910/cards/00_the_fool.webp')
          .copySync(f.path);
      File('assets/tarot/decks/rws_1910/back.webp')
          .copySync('${dir.path}/back.webp');
      File('${dir.path}/manifest.json').writeAsStringSync(
        '{"id":"bo_moi","ten":"Bo moi chep",'
        '"anhLung":"back.webp",'
        '"la":[{"id":0,"file":"cards/0.webp"}]}',
      );

      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Bo moi chep'), 200);
      await tester.pumpAndSettle();

      expect(find.text('Bo moi chep'), findsOneWidget);
    });

    testWidgets('mỗi bộ có nhãn "Có sẵn trong ứng dụng" + giấy phép', (
      tester,
    ) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      // Hiện có 4 bộ đóng gói sẵn: RWS 1910 + Sơ Khai + Hàng Trống
      // Thăng Long + Con đường Tơ lụa. Kiểm tile đầu trước khi cuộn
      // (cuộn xuống ListView hủy tile ngoài màn hình).
      expect(find.text('Public domain'), findsOneWidget);
      expect(find.text('Có sẵn trong ứng dụng'), findsWidgets);
      await tester.scrollUntilVisible(find.text('Con đường Tơ lụa'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Con đường Tơ lụa'), findsOneWidget);
      // MT-07: thẻ bộ bài không hiện "Ảnh do AI tạo" (trước đây lặp ở
      // dòng tác giả + nhãn giấy phép); ghi công giữ ở màn Credits,
      // kiểm riêng trong data_credits_test.
      expect(find.text('Ảnh do AI tạo'), findsNothing);
    });

    testWidgets('bộ người dùng thêm xuất hiện, ảnh đọc từ file trên đĩa', (
      tester,
    ) async {
      // Bộ `bo_user` đã được tạo sẵn trong `setUp` (ngoài fake-async zone).
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Bo cua toi'), 200);
      await tester.pumpAndSettle();

      expect(find.text('Bo cua toi'), findsOneWidget);
      expect(find.text('Bạn tự thêm'), findsOneWidget);
      // Ảnh mặt lưng của bộ user đọc bằng Image.file → không lỗi.
      expect(find.byIcon(Icons.broken_image_outlined), findsNothing);
    });

    testWidgets('ảnh hỏng → hiện icon lỗi, không crash', (tester) async {
      // Bộ "ảnh hỏng": isBundled = true nhưng file ảnh KHÔNG tồn tại trong
      // assets → `Image.asset` gọi `errorBuilder` → hiện icon lỗi.
      final card = (await TarotCardRepository.instance.load()).first;
      final deckHong = TarotDeck(
        id: 'bo_anh_hong',
        ten: 'Bo anh hong',
        tacGia: '',
        nguon: '',
        license: '',
        tieuLe: '',
        anhLung: 'khong_ton_tai.webp',
        kichThuocRong: 480,
        kichThuocCao: 822,
        cards: [TarotCardInDeck(card: card, file: 'khong_ton_tai.webp')],
        isBundled: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            // Danh sách bộ đến từ `tarotDecksProvider` → override provider này.
            tarotDecksProvider.overrideWith((ref) async => [deckHong]),
            tarotDeckProvider.overrideWithBuild((ref, notifier) => deckHong),
          ],
          child: const MaterialApp(home: DeckPickerPage()),
        ),
      );
      await tester.pumpAndSettle();

      // Không crash; ảnh lỗi được xử lý bằng `errorBuilder` (icon style).
      expect(tester.takeException(), isNull);
      expect(find.byType(DeckPickerPage), findsOneWidget);
      expect(find.byIcon(Icons.style_outlined), findsWidgets);
    });
  });

  group('Bộ đang chọn', () {
    testWidgets('bộ đang chọn có nhãn Đang dùng', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      expect(find.text('Đang dùng'), findsOneWidget);
    });

    testWidgets('chưa lưu lựa chọn nào → bộ mặc định được đánh dấu', (
      tester,
    ) async {
      expect(await TarotDeckPreference.load(), isNull);

      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      expect(find.text('Đang dùng'), findsOneWidget);
    });

    testWidgets(
      'lựa chọn đã lưu không còn trong danh sách → dùng bộ mặc định',
      (tester) async {
        // Lưu id của bộ KHÔNG tồn tại → controller phải fallback về bộ đầu.
        await TarotDeckPreference.save('bo_da_xoa');

        await tester.pumpWidget(wrap());
        await tester.pumpAndSettle();

        expect(find.text('Đang dùng'), findsOneWidget);
        expect(find.text('Waite–Smith 1910'), findsOneWidget);
      },
    );
  });

  group('Chọn bộ bài', () {
    testWidgets('bấm vào bộ → lưu đúng id vào preference', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Waite–Smith 1910'));
      await tester.pumpAndSettle();

      expect(await TarotDeckPreference.load(), kDeckMacDinh);
    });

    testWidgets('bấm vào bộ → trang pop khỏi Navigator', (tester) async {
      // Đẩy trang lên Navigator thật để quan sát việc pop.
      final navigatorKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            navigatorKey: navigatorKey,
            home: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DeckPickerPage(),
                    ),
                  );
                },
                child: const Text('mo'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('mo'));
      await tester.pumpAndSettle();
      expect(find.byType(DeckPickerPage), findsOneWidget);
      expect(navigatorKey.currentState!.canPop(), isTrue);

      await tester.tap(find.text('Waite–Smith 1910'));
      await tester.pumpAndSettle();

      // Route đã pop → không còn widget DeckPickerPage trong cây.
      expect(find.byType(DeckPickerPage), findsNothing);
      // Trở lại trang trước, không còn route để pop.
      expect(find.text('mo'), findsOneWidget);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });
  });

  group('Trạng thái lỗi', () {
    testWidgets('lỗi nạp danh sách → hiện thông báo, không crash', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          overrides: [
            tarotDecksProvider.overrideWith(
              (ref) async => throw StateError('LỖI MÔ PHỎNG'),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không nạp được danh sách bộ bài'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      // Lỗi thô không lộ ra giao diện.
      expect(find.textContaining('LỖI MÔ PHỎNG'), findsNothing);
    });

    testWidgets('lỗi nạp bộ đang chọn → không crash', (tester) async {
      await tester.pumpWidget(
        wrap(
          overrides: [
            tarotDeckProvider.overrideWithBuild(
              (ref, notifier) => throw StateError('LỖI BỘ'),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Bộ đang chọn lỗi → phần header đơn vị; trang vẫn dựng được.
      expect(tester.takeException(), isNull);
      expect(find.byType(DeckPickerPage), findsOneWidget);
    });
  });
}
