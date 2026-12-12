// Ảnh chụp Cổng 1 Hướng 1: Lịch + Kết quả Kinh Dịch ở 390dp, 320dp
// và phóng chữ. Dữ liệu lịch/quẻ là dữ liệu thật của app, ngày ghim cố định.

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

  Future<void> chup(
    WidgetTester tester,
    Widget man, {
    required Size size,
    required String tenFile,
    double tiLeChu = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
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
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$tenFile'),
    );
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

  Widget manKetQua() => KetQuaPage(
    historyId: 1,
    ketQua: KetQuaGieo(
      queGoc: kyTe,
      queBien: truan,
      haoDong: 3,
      thoiDiem: DateTime(2026, 12, 12, 19, 5),
      cheDo: 'maiHoa',
    ),
  );

  testWidgets('Hướng 1 Lịch 390×844', (tester) async {
    await chup(
      tester,
      manLich(),
      size: const Size(390, 844),
      tenFile: 'huong1_lich_390.png',
    );
  });

  testWidgets('Hướng 1 Lịch 320dp', (tester) async {
    await chup(
      tester,
      manLich(),
      size: const Size(320, 844),
      tenFile: 'huong1_lich_320.png',
    );
  });

  testWidgets('Hướng 1 Lịch 320dp phóng chữ 1,3×', (tester) async {
    await chup(
      tester,
      manLich(),
      size: const Size(320, 844),
      tenFile: 'huong1_lich_320_13x.png',
      tiLeChu: 1.3,
    );
  });

  testWidgets('Hướng 1 Kết quả Kinh Dịch 390×844', (tester) async {
    await chup(
      tester,
      manKetQua(),
      size: const Size(390, 844),
      tenFile: 'huong1_kinhdich_390.png',
    );
  });

  testWidgets('Hướng 1 Kết quả Kinh Dịch 320dp', (tester) async {
    await chup(
      tester,
      manKetQua(),
      size: const Size(320, 844),
      tenFile: 'huong1_kinhdich_320.png',
    );
  });
}
