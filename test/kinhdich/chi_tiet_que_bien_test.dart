import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';
import 'package:tinhque/kinhdich/pages/que_chi_tiet_page.dart';

import '../helpers/ngtt_preload.dart';

/// Hồi quy vấn đề test đợt 2 mục 1: từ màn kết quả chỉ xem được
/// chi tiết quẻ gốc, không xem được quẻ biến.
/// Ca thật: Ly (30) hào 3 động → Hỏa Lôi Phệ Hạp (21).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Que ly;
  late Que pheHap;

  setUpAll(() async {
    final all64 = await QueDataLoader.loadAll();
    ly = all64.firstWhere((q) => q.kingWen == 30);
    pheHap = all64.firstWhere((q) => q.kingWen == 21);
    await preloadNgtt();
  });

  Widget wrap() => ProviderScope(
        child: MaterialApp(
          home: KetQuaPage(
            ketQua: KetQuaGieo(
              queGoc: ly,
              queBien: pheHap,
              haoDong: 3,
              thoiDiem: DateTime(2026, 12, 9, 13, 15),
              cheDo: 'maiHoa',
            ),
          ),
        ),
      );

  testWidgets('nút Chi tiết quẻ biến mở đúng quẻ biến, giữ hào động',
      (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    final nut = find.text('Chi tiết quẻ biến');
    await tester.scrollUntilVisible(nut, 300);
    await tester.pumpAndSettle();
    await tester.tap(nut);
    await tester.pumpAndSettle();

    expect(find.byType(QueChiTietPage), findsOneWidget);
    final page = tester.widget<QueChiTietPage>(find.byType(QueChiTietPage));
    expect(page.que.kingWen, 21);
    expect(page.vaiTro, 'Quẻ biến');
    expect(page.haoDong, 3);
    expect(find.textContaining('Quẻ biến • Hào 3 động'), findsOneWidget);
  });

  testWidgets('trong chi tiết quẻ biến chuyển được sang quẻ gốc',
      (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    final nut = find.text('Chi tiết quẻ biến');
    await tester.scrollUntilVisible(nut, 300);
    await tester.pumpAndSettle();
    await tester.tap(nut);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Xem chi tiết quẻ gốc:'));
    await tester.pumpAndSettle();

    final page = tester.widget<QueChiTietPage>(find.byType(QueChiTietPage));
    expect(page.que.kingWen, 30);
    expect(page.vaiTro, 'Quẻ gốc');
    expect(page.haoDong, 3);
  });
}
