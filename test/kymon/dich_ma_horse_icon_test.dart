import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/pages/widgets/dich_ma_horse_icon.dart';
import 'package:tinhque/kymon/pages/widgets/o_cung_kymon.dart';

import 'kymon_test_fixture.dart';

/// Hình ngựa vàng thay ký hiệu ➤ cho Dịch Mã (chủ nhân chốt
/// 12/12/2026): ngựa hiện đúng ô có Dịch Mã, không hiện ở ô khác,
/// không còn ký tự ➤ nào trên bàn, không tràn/vỡ bố cục.
void main() {
  late BanB7Mau mau;

  setUpAll(() async {
    // Nạp font Noto Sans thật như o_cung_kymon_test — không nạp thì test
    // dùng font Ahem (mỗi ký tự rộng 1em) và ô tràn giả ở dưới.
    final inter = FontLoader('Noto Sans')
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await inter.load();
    mau = taiBanB7();
  });

  /// Golden để soi bằng mắt: ngựa lớn trên nền tối (đúng nền ô cung)
  /// + ngựa cỡ huy hiệu 13dp cạnh các ký tự ★◆○.
  testWidgets('hình ngựa vàng — soi bằng mắt (golden)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          backgroundColor: const Color(0xFF16281C),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const DichMaHorseIcon(kichThuoc: 96),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('★◆○ ',
                        style: TextStyle(fontSize: 13, color: Colors.white)),
                    const DichMaHorseIcon(kichThuoc: 13),
                    const Text(' Dịch mã',
                        style: TextStyle(fontSize: 11, color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/dich_ma_horse.png'),
    );
  });

  testWidgets('ngựa chỉ hiện ở ô có Dịch Mã (B7: cung 4)', (tester) async {
    final cungCoDichMa = mau.ban.cungTheoSo(4)!;
    expect(cungCoDichMa.dauHieu, contains('dichMa'));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 105,
              height: 132,
              child: OCungKyMon(cung: cungCoDichMa),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DichMaHorseIcon), findsOneWidget);
    expect(find.textContaining('➤'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ô không có Dịch Mã thì không có ngựa (B7: cung 9)',
      (tester) async {
    final cungKhongDichMa = mau.ban.cungTheoSo(9)!;
    expect(cungKhongDichMa.dauHieu, isNot(contains('dichMa')));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 105,
              height: 132,
              child: OCungKyMon(cung: cungKhongDichMa),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DichMaHorseIcon), findsNothing);
    expect(find.textContaining('➤'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
