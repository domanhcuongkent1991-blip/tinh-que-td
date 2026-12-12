import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/data/ngtt_loader.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';

/// Nạp trước dữ liệu ngoài fake-async zone (xem giải thích ở ngtt_ui_test.dart).
late List<Que> _ques;

Que _que(int kingWen) => _ques.firstWhere((q) => q.kingWen == kingWen);

void main() {
  setUpAll(() async {
    _ques = await QueDataLoader.loadAll();
    for (final kw in [33, 44]) {
      await NgttLoader.load(kw);
    }
  });

  testWidgets('màn kết quả có 2 khối Lời hào: quẻ gốc + quẻ biến',
      (tester) async {
    final kq = KetQuaGieo(
      queGoc: _que(33),
      queBien: _que(44),
      haoDong: 5,
      thoiDiem: DateTime(2025, 1, 1),
      cheDo: 'soNgauNhien',
    );

    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(home: KetQuaPage(ketQua: kq))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lời hào quẻ gốc'), findsOneWidget);
    expect(find.text('Lời hào quẻ biến'), findsOneWidget);
  });
}
