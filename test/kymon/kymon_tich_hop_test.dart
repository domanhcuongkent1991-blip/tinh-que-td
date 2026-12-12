import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/data/kymon_dien_giai_repository.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';

import 'kymon_test_fixture.dart';

/// Test tích hợp cuối đợt 1 — BanPage tự tính dữ liệu thật từ bàn
/// (không truyền danh sách tường minh) và fixture B7 đồng bộ với
/// engine + chuẩn vàng.
void main() {
  late BanB7Mau mau;

  setUpAll(() async {
    mau = taiBanB7();
    // Nạp sẵn bảng cách cục (async thật) — xem ghi chú ở
    // ban_page_test về cache static + fake-async.
    await KyMonCachCucRepository.load();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget boc(BanPage page) => ProviderScope(
    child: MaterialApp(theme: AppTheme.light(), home: page),
  );

  /// Tìm đoạn văn trong RichText (tiêu đề gợi ý vẽ bằng RichText).
  String? richTextChua(String text) {
    final finder = find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText().contains(text),
    );
    if (finder.evaluate().isEmpty) return null;
    final w = finder.evaluate().single.widget as RichText;
    return w.text.toPlainText();
  }

  test('fixture B7: dauHieu khớp engine lập lại từ giờ B7', () {
    final banEngine = KyMonEngine.lap(
      KyMonInput(thoiDiem: DateTime(2026, 12, 11, 16, 51, 11)),
    );
    for (var so = 1; so <= 9; so++) {
      expect(
        mau.ban.cungTheoSo(so)!.dauHieu,
        banEngine.cungTheoSo(so)!.dauHieu,
        reason: 'dauHieu cung $so',
      );
    }
    // Chuẩn vàng: cung 4 dịch mã, cung 6 không vong.
    expect(mau.ban.cungTheoSo(4)!.dauHieu, ['dichMa']);
    expect(mau.ban.cungTheoSo(6)!.dauHieu, ['trucPhu', 'khongVong']);
  });

  test('fixture B7: goiY + cachCuc là dữ liệu thật đã tính', () {
    expect(
      [for (final g in mau.goiYHuong) g.tieuDe],
      ['Hướng Bắc (Khảm 1)', 'Hướng Tây (Đoài 7)', 'Hướng Tây Nam (Khôn 2)'],
    );
    expect(
      [for (final g in mau.goiYGio) g.tieuDe],
      [
        'Giờ Tý (23:00–01:00)',
        'Giờ Sửu (01:00–03:00)',
        'Giờ Dần (03:00–05:00)',
      ],
    );
    // Định nghĩa Phản Ngâm chuẩn (đổi 12/12/2026): B7 không có
    // Phục/Phản Ngâm — fixture cachCuc rỗng khớp phát hiện thật.
    expect(mau.cachCuc, isEmpty);
  });

  testWidgets('BanPage không truyền danh sách thì tự tính thật', (
    tester,
  ) async {
    // Chỉ truyền bàn — cách cục/gợi ý/khung giờ phải tự tính thật.
    await tester.pumpWidget(boc(BanPage(ban: mau.ban)));
    await tester.pumpAndSettle();

    // Gợi ý hướng thật (Khảm 1 +3, Đoài 7 +3, Khôn 2 +2).
    expect(richTextChua('Hướng Bắc (Khảm 1)'), isNotNull);
    expect(richTextChua('Hướng Tây (Đoài 7)'), isNotNull);
    expect(richTextChua('Hướng Tây Nam (Khôn 2)'), isNotNull);
    // Không hiện điểm số ra UI (thiết kế §4.5).
    final goiY = richTextChua('Hướng Bắc (Khảm 1)')!;
    expect(goiY, isNot(contains('(+')));
    expect(goiY, isNot(contains('(−')));
    // Khung giờ thật.
    expect(find.text('Khung giờ gợi ý'), findsOneWidget);
    expect(richTextChua('Giờ Tý (23:00–01:00)'), isNotNull);
    // Cách cục thật nạp từ cach_cuc.json: B7 không có Phục/Phản
    // Ngâm theo định nghĩa chuẩn → không hiện mục Cách cục, và
    // 4 cung can khắc không bị gọi là Phản Ngâm nữa.
    expect(find.textContaining('Phản Ngâm'), findsNothing);
    expect(find.text('Cách cục'), findsNothing);
    // Nhãn cảnh báo ca biên đã gỡ 12/12/2026 → không ghi chú nào.
    expect(find.textContaining('chưa kiểm chứng'), findsNothing);
  });

  testWidgets('BanPage bàn âm F=5 (V3) không còn ghi chú cảnh báo ca biên', (
    tester,
  ) async {
    final banV3 = KyMonEngine.lap(
      KyMonInput(thoiDiem: DateTime(2026, 11, 23, 6)),
    );
    expect(banV3.amDan, isTrue);
    expect(banV3.cungGio, 5);

    await tester.pumpWidget(boc(BanPage(ban: banV3)));
    await tester.pumpAndSettle();

    // Vector V6–V10 khớp 100% → chủ nhân chốt gỡ nhãn 12/12/2026:
    // bàn rơi ca biên cũ vẫn hiện bình thường, không cảnh báo.
    expect(find.textContaining('chưa kiểm chứng'), findsNothing);
    expect(find.byType(BanPage), findsOneWidget);
    expect(find.textContaining('Âm cục, F = 5'), findsNothing);
  });
}
