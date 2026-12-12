import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/data_credits/data_credits_page.dart';
import 'package:tinhque/core/history/history_page.dart';
import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/core/settings/settings_page.dart';
import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kymon/pages/kymon_home_page.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

import '../helpers/history_test_helper.dart';

/// Làn C Hướng 1: Cài đặt/Credits/Lịch sử/form Kỳ Môn/form Tử Vi ở
/// 320dp + phóng chữ 1,3× và 2,0× — không tràn, nhãn Việt trước,
/// nút chính đủ vùng chạm.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HistoryRepository db;

  setUp(() async {
    db = await moLichSuInMemory();
    addTearDown(db.close);
  });

  Widget wrap(Widget child, double textScale) => ProviderScope(
    overrides: [lichSuOverride(db)],
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: PaperBackground(child: child!),
      ),
      home: child,
    ),
  );

  Future<void> pump320(WidgetTester tester, Widget child, double scale) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(child, scale));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final scale in [1.3, 2.0]) {
    testWidgets('Cài đặt 320dp phóng chữ $scale: nhãn Việt, không tràn', (
      tester,
    ) async {
      await pump320(
        tester,
        const SettingsPage(
          initial: AppSettings(
            aiApiKey: '',
            aiBaseUrl: '',
            aiModel: '',
            namChiMoc: 'tet',
            tyMoNgayMoi: false,
          ),
        ),
        scale,
      );
      expect(find.text('Khóa API (API key)'), findsOneWidget);
      expect(find.text('Địa chỉ API (Base URL)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Tên mô hình (model)'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Tên mô hình (model)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lưu cài đặt'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lưu cài đặt'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Credits 320dp phóng chữ $scale: giấy phép rõ, không tràn', (
      tester,
    ) async {
      await pump320(tester, const DataCreditsPage(), scale);
      expect(find.text('Nguồn dữ liệu'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Giấy phép: CC BY 4.0'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Giấy phép: CC BY 4.0'), findsWidgets);
      expect(find.textContaining('fixture'), findsNothing);
      expect(find.textContaining('phase'), findsNothing);
      await tester.scrollUntilVisible(
        find.textContaining('phạm vi công cộng'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('phạm vi công cộng'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Lịch sử rỗng 320dp phóng chữ $scale', (tester) async {
      await pump320(tester, const HistoryPage(), scale);
      expect(find.text('Chưa có bản ghi'), findsOneWidget);
      expect(
        find.text('Chưa có lượt gieo nào.\nGieo quẻ xong sẽ tự lưu ở đây.'),
        findsOneWidget,
      );
      // Chip lọc đủ vùng chạm 48dp.
      final chip = tester.getSize(find.byType(ChoiceChip).first);
      expect(chip.height, greaterThanOrEqualTo(48));
    });

    testWidgets('Form Kỳ Môn 320dp phóng chữ $scale', (tester) async {
      await pump320(tester, const KymonHomePage(), scale);
      expect(find.text('Kỳ Môn Độn Giáp'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lập bàn'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lập bàn'), findsOneWidget);
      expect(find.textContaining('đồng hồ VN'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Form Tử Vi 320dp phóng chữ $scale', (tester) async {
      await pump320(tester, const LaSoPage(), scale);
      expect(find.text('Thông tin sinh'), findsOneWidget);
      expect(find.text('Dương lịch'), findsOneWidget);
      expect(find.text('Âm lịch'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lập lá số'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lập lá số'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
