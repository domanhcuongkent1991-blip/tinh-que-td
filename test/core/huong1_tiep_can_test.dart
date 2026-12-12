// Kiểm tiếp cận Hướng 1 cho hai lát cắt sâu: khổ màn, phóng chữ,
// vùng chạm và semantics tiếng Việt.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/core/nav/main_shell.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kinhdich/data/ngtt_loader.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';
import 'package:tinhque/lich/pages/lich_thang_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Que kyTe;
  late Que truan;

  setUpAll(() async {
    Future<void> nap(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load(file));
      }
      await loader.load();
    }

    await nap('Noto Serif', const [
      'assets/fonts/NotoSerif-Regular.ttf',
      'assets/fonts/NotoSerif-SemiBold.ttf',
      'assets/fonts/NotoSerif-Bold.ttf',
    ]);
    await nap('Noto Sans', const [
      'assets/fonts/NotoSans-Regular.ttf',
      'assets/fonts/NotoSans-SemiBold.ttf',
      'assets/fonts/NotoSans-Bold.ttf',
    ]);
    final all64 = await QueDataLoader.loadAll();
    kyTe = all64.firstWhere((q) => q.kingWen == 63);
    truan = all64.firstWhere((q) => q.kingWen == 3);
    await NgttLoader.load(63);
    await NgttLoader.load(3);
  });

  Future<void> bom(
    WidgetTester tester,
    Widget man, {
    required Size size,
    double tiLeChu = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => PaperBackground(
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(tiLeChu)),
              child: child!,
            ),
          ),
          home: man,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget manLich() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: LichThangPage(homNay: DateTime(2026, 12, 12)),
    ),
    bottomNavigationBar: MainNavBar(
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
  );

  for (final rong in [320.0, 360.0, 390.0]) {
    testWidgets('Lịch ${rong.toInt()}dp không tràn, nút header đủ 48dp', (
      tester,
    ) async {
      await bom(tester, manLich(), size: Size(rong, 844));
      expect(tester.takeException(), isNull);
      for (final nhan in ['Nhắc việc & giỗ', 'Lịch sử', 'Cài đặt']) {
        final nut = find.byTooltip(nhan);
        expect(nut, findsOneWidget, reason: nhan);
        expect(tester.getSize(nut).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(nut).height, greaterThanOrEqualTo(48));
      }
      expect(find.text('Giờ hoàng đạo'), findsOneWidget);
      expect(find.textContaining('Giờ tốt'), findsNothing);
    });
  }

  testWidgets('Lịch phóng chữ 2,0× cuộn được, chọn ngày khác có thẻ gọn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await bom(tester, manLich(), size: const Size(320, 844), tiLeChu: 2);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.bySemanticsLabel(RegExp('13 tháng 12 năm 2026')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('13 tháng 12 năm 2026')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Chi tiết'), findsOneWidget);
    expect(find.textContaining('Chủ nhật 13/12/2026'), findsWidgets);
    handle.dispose();
  });

  testWidgets('Kết quả Kinh Dịch 320dp phóng chữ 2,0× không tràn', (
    tester,
  ) async {
    await bom(
      tester,
      KetQuaPage(
        historyId: 1,
        ketQua: KetQuaGieo(
          queGoc: kyTe,
          queBien: truan,
          haoDong: 3,
          thoiDiem: DateTime(2026, 12, 12, 19, 5),
          cheDo: 'maiHoa',
        ),
      ),
      size: const Size(320, 844),
      tiLeChu: 2,
    );
    expect(tester.takeException(), isNull);
    expect(
      find.text('Đã lưu vào lịch sử', skipOffstage: false),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Hiểu nhanh'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Hiểu nhanh'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Câu hỏi của bạn (không bắt buộc)'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Hỏi AI luận giải'), findsWidgets);
  });
}
