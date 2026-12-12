// Hồi quy lỗi máy thật 12/12/2026: 6 khung Giờ hoàng đạo ở Chi tiết
// ngày xếp Wrap nên bề ngang theo chữ, hai cột lệch dọc không thẳng
// hàng. Lưới mới: 2 cột bằng nhau (phóng chữ >1,6× thì 1 cột).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/lich/logic/lich_engine_lan_a.dart';
import 'package:tinhque/lich/pages/lich_chi_tiet_page.dart';

void main() {
  Future<List<Rect>> doKhungGio(
    WidgetTester tester, {
    required double rong,
    required double tiLeChu,
  }) async {
    tester.view.physicalSize = Size(rong, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(rong, 2400),
            textScaler: TextScaler.linear(tiLeChu),
          ),
          child: LichChiTietPage(
            ngayDuong: DateTime(2026, 12, 12),
            bayGio: DateTime(2026, 12, 12, 18, 55),
          ),
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Giờ hoàng đạo'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    // Cuộn tới khung giờ cuối để cả lưới vào vùng dựng/hiện.
    final gioCuoi = const LichEngineLanA()
        .ngay(DateTime(2026, 12, 12))
        .gioHoangDao
        .last;
    await tester.scrollUntilVisible(
      find.textContaining('${gioCuoi.chi} ${gioCuoi.khungGio}'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    // Kéo ngược lên một đoạn để khung đầu lưới không bị hủy dựng
    // ở phóng chữ lớn (lưới cao hơn vùng đệm của ListView).
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final cacGio = const LichEngineLanA()
        .ngay(DateTime(2026, 12, 12))
        .gioHoangDao;
    expect(cacGio, hasLength(6));
    return [
      for (final gio in cacGio)
        tester.getRect(
          find
              .ancestor(
                of: find.textContaining('${gio.chi} ${gio.khungGio}'),
                matching: find.byType(Container),
              )
              .first,
        ),
    ];
  }

  for (final (rong, tiLe) in [
    (390.0, 1.0),
    (360.0, 1.0),
    (320.0, 1.0),
    (320.0, 1.3),
  ]) {
    testWidgets('lưới giờ 2 cột bằng nhau ở ${rong}dp phóng chữ $tiLe×', (
      tester,
    ) async {
      final o = await doKhungGio(tester, rong: rong, tiLeChu: tiLe);
      // Cột trái mép trái thẳng, cột phải mép trái thẳng, bề ngang mọi
      // khung bằng nhau, hai khung cùng hàng cao bằng nhau.
      for (var hang = 0; hang < 3; hang++) {
        final trai = o[hang * 2];
        final phai = o[hang * 2 + 1];
        expect(trai.left, closeTo(o[0].left, 0.5));
        expect(phai.left, closeTo(o[1].left, 0.5));
        expect(trai.width, closeTo(phai.width, 0.5));
        expect(trai.height, closeTo(phai.height, 0.5));
        expect(trai.top, closeTo(phai.top, 0.5));
      }
      expect(o[0].width, closeTo(o[5].width, 0.5));
    });
  }

  testWidgets('phóng chữ 2,0× ở 320dp: 1 cột, không tràn/cắt', (tester) async {
    final o = await doKhungGio(tester, rong: 320, tiLeChu: 2.0);
    for (final rect in o) {
      expect(rect.left, closeTo(o[0].left, 0.5));
      expect(rect.width, closeTo(o[0].width, 0.5));
    }
  });
}
