import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/data/kymon_dien_giai_repository.dart';
import 'package:tinhque/kymon/data/kymon_thap_can_khac_ung.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/model/kymon_ten.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';
import 'package:tinhque/kymon/pages/cung_chi_tiet_page.dart';

/// Thập Can Khắc Ứng (quyết 12/12/2026): bảng 81 tổ hợp tên sách cổ,
/// phân loại 16 cát / 12 bình / 53 hung, bảng dưới bàn 10 dòng như
/// web chuẩn + chi tiết cung.
void main() {
  late KyMonDienGiai dienGiai;

  setUpAll(() async {
    dienGiai = KyMonDienGiai.fromJson(
      await rootBundle.loadString('assets/data/kymon/dien_giai.json'),
    );
    await KyMonCachCucRepository.load();
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('đủ 81 tổ hợp, không trùng cặp, đếm cát/bình/hung 16/12/53', () {
    final tatCa = tatCaThapCanKhacUng;
    expect(tatCa.length, 81);
    expect(tatCa.map((e) => (e.canThien, e.canDia)).toSet().length, 81);
    int dem(TinhKhacUng tinh) => tatCa.where((e) => e.tinh == tinh).length;
    expect(dem(TinhKhacUng.cat), 16);
    expect(dem(TinhKhacUng.binh), 12);
    expect(dem(TinhKhacUng.hung), 53);
    // Mọi tổ hợp có tên + ý chính tự viết; Giáp ẩn không có trong bảng.
    for (final e in tatCa) {
      expect(e.tenCach, isNotEmpty);
      expect(e.yChinh, isNotEmpty);
      expect(e.canThien, isNot(ThienCan.giap));
      expect(e.canDia, isNot(ThienCan.giap));
    }
    expect(thapCanKhacUng(ThienCan.giap, ThienCan.mau), isNull);
    expect(thapCanKhacUng(ThienCan.mau, ThienCan.giap), isNull);
  });

  test('3 cặp web đặt tên lệch: app theo hệ sách cổ', () {
    expect(
      thapCanKhacUng(ThienCan.nham, ThienCan.ky)!.tenCach,
      'Hung Xà Nhập Ngục',
    );
    expect(
      thapCanKhacUng(ThienCan.mau, ThienCan.at)!.tenCach,
      'Thanh Long Hợp Linh',
    );
    expect(
      thapCanKhacUng(ThienCan.canh, ThienCan.tan)!.tenCach,
      'Bạch Hổ Can Cách',
    );
  });

  test('Nhâm/Quý hiện Âm Dương Trọng Địa, tên cổ chỉ trong chi tiết', () {
    final e = thapCanKhacUng(ThienCan.nham, ThienCan.quy)!;
    expect(e.tenCach, 'Âm Dương Trọng Địa');
    expect(e.tenCo, 'Ấu Nữ Gian Dâm');
    expect(e.tinh, TinhKhacUng.hung);
  });

  test('bàn mẫu 07:15 12/12/2026: 10 dòng khớp cặp can web', () {
    final ban = KyMonEngine.lap(
      KyMonInput(thoiDiem: DateTime(2026, 12, 12, 7, 15)),
    );
    final dong = bangKhacUngCuaBan(
      ban,
      tenCungTheoSo: tenCung,
      tenCanViet: tenViet,
    );
    expect(dong.length, 10);
    // Cặp can khớp bảng web phongthuythanglong.vn (ket-qua-web mục 3);
    // tên cách theo sách cổ ở 3 cặp web đặt lệch + Quý/Bính.
    expect(
      [
        for (final d in dong)
          '${tenViet(d.toHop.canThien)} ${tenViet(d.toHop.canDia)}'
              ': ${d.toHop.tenCach}',
      ],
      [
        'Tân Đinh: Ngục Thần Đắc Kỳ',
        'Nhâm Kỷ: Hung Xà Nhập Ngục',
        'Mậu Ất: Thanh Long Hợp Linh',
        'Ất Bính: Kỳ Nghi Thuận Toại',
        'Quý Bính: Hoa Cái Bột Soái',
        'Canh Tân: Bạch Hổ Can Cách',
        'Kỷ Canh: Hình Cách Phản Danh',
        'Đinh Mậu: Thanh Long Chuyển Quang',
        'Bính Nhâm: Hỏa Nhập Thiên La',
        'Mậu Quý: Thanh Long Hoa Cái',
      ],
    );
    // Dòng Cầm chèn sau Chấn 3, dòng ký trung cung ở cuối.
    expect(dong[4].nhanViTri, 'Cầm Quý tại Chấn 3');
    expect(dong.last.nhanViTri, 'Trung cung ký Khôn 2');
  });

  testWidgets('bảng dưới bàn hiện đủ mục + nhãn cát/bình/hung', (tester) async {
    final ban = KyMonEngine.lap(
      KyMonInput(thoiDiem: DateTime(2026, 12, 12, 7, 15)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          kyMonDienGiaiProvider.overrideWith((ref) async => dienGiai),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: BanPage(ban: ban),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Thập Can Khắc Ứng'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Thập Can Khắc Ứng'), findsOneWidget);
    expect(find.text('Tân Đinh — Ngục Thần Đắc Kỳ'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Mậu Quý — Thanh Long Hoa Cái'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Mậu Quý — Thanh Long Hoa Cái'), findsOneWidget);
    expect(find.text('Cát'), findsWidgets);
    expect(find.text('Hung'), findsWidgets);
    // Tên cổ Nhâm/Quý không hiện ở bảng dưới bàn.
    expect(find.textContaining('Ấu Nữ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chi tiết cung Nhâm/Quý: tên mới + ý chính + tên cổ', (
    tester,
  ) async {
    const cung = CungKyMon(
      soCung: 1,
      canThienBan: ThienCan.nham,
      canDiaBan: ThienCan.quy,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          kyMonDienGiaiProvider.overrideWith((ref) async => dienGiai),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(body: CungChiTietSheet(cung: cung)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Nhâm Quý — Âm Dương Trọng Địa (Hung)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Nhâm Quý — Âm Dương Trọng Địa (Hung)'), findsOneWidget);
    expect(find.textContaining('Tên cổ: Ấu Nữ Gian Dâm'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
