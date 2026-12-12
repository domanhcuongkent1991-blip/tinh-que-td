import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';
import 'package:tinhque/kymon/pages/kymon_home_page.dart';

import '../helpers/history_test_helper.dart';
import 'kymon_test_fixture.dart';

/// Form nhập giờ xem Kỳ Môn: ngày + giờ mặc định now, 6 nhóm việc,
/// mô tả tối đa 500 ký tự, nút Lập bàn, giới hạn năm 1900–2199,
/// cảnh báo múi giờ VN trước 1976.
void main() {
  late HistoryRepository db;

  setUp(() async {
    db = await moLichSuInMemory();
    addTearDown(db.close);
  });

  /// KymonHomePage là ConsumerStatefulWidget nên mọi test phải bọc
  /// ProviderScope; override lịch sử về DB in-memory để controller
  /// lập bàn thật có chỗ lưu (không chạm DB thật).
  Widget wrap(Widget child) => ProviderScope(
        overrides: [lichSuOverride(db)],
        child: MaterialApp(theme: AppTheme.light(), home: child),
      );

  testWidgets('mặc định ngày + giờ hiện tại, có đủ 6 nhóm việc + ghi chú',
      (tester) async {
    await tester.pumpWidget(wrap(const KymonHomePage()));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final ngayHienTai = '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}';
    expect(find.text(ngayHienTai), findsOneWidget);
    expect(find.text('Lập bàn'), findsOneWidget);
    expect(find.text('Cách lập bàn này'), findsOneWidget);
    expect(
      find.text(
        'Bàn đổi mỗi 2 giờ; giờ xem là giờ đồng hồ Việt Nam (UTC+7), '
        'không hiệu chỉnh theo kinh độ.',
      ),
      findsOneWidget,
    );

    // Mở dropdown nhóm việc → đủ 6 nhóm.
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    for (final nhom in nhomViecHoi) {
      expect(find.text(nhom), findsOneWidget);
    }
  });

  testWidgets('mô tả tối đa 500 ký tự', (tester) async {
    await tester.pumpWidget(wrap(const KymonHomePage()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('moTaViec')), 'a' * 600);
    await tester.pump();
    final field =
        tester.widget<TextField>(find.byKey(const Key('moTaViec')));
    expect(field.controller?.text.length, 500);
  });

  testWidgets('năm ngoài 1900–2199 thì báo lỗi, không gọi lập bàn',
      (tester) async {
    var daGoi = false;
    await tester.pumpWidget(
      wrap(
        KymonHomePage(
          ngayGioBanDau: DateTime(1800, 1, 1, 10, 30),
          onLapBan: (input) async {
            daGoi = true;
            return taiBanB7().ban;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lập bàn'));
    await tester.tap(find.text('Lập bàn'));
    await tester.pumpAndSettle();
    expect(find.text('Chỉ hỗ trợ xem từ năm 1900 đến 2199.'), findsOneWidget);
    expect(daGoi, isFalse);
  });

  testWidgets('năm trước 1976 hiện cảnh báo múi giờ VN', (tester) async {
    await tester.pumpWidget(
      wrap(KymonHomePage(ngayGioBanDau: DateTime(1970, 5, 5, 10, 30))),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Múi giờ Việt Nam trước năm 1976'),
      findsOneWidget,
    );
  });

  testWidgets('năm 1976 trở đi không hiện cảnh báo múi giờ',
      (tester) async {
    await tester.pumpWidget(
      wrap(KymonHomePage(ngayGioBanDau: DateTime(2026, 12, 11, 16, 51))),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Múi giờ Việt Nam trước năm'), findsNothing);
  });

  testWidgets('Lập bàn gọi callback với đúng input đã nhập rồi sang trang bàn',
      (tester) async {
    KyMonInput? daNhan;
    final router = GoRouter(
      initialLocation: '/kymon',
      routes: [
        GoRoute(
          path: '/kymon',
          builder: (_, _) => KymonHomePage(
            ngayGioBanDau: DateTime(2026, 12, 11, 16, 51),
            onLapBan: (input) async {
              daNhan = input;
              return taiBanB7().ban;
            },
          ),
        ),
        GoRoute(
          path: '/kymon/ban',
          builder: (_, state) => BanPage(
            ban: state.extra is KyMonBan ? state.extra as KyMonBan : null,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [lichSuOverride(db)],
        child:
            MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Chọn nhóm việc Tài chính.
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tài chính').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('moTaViec')),
      'Có nên đổi việc không?',
    );

    await tester.ensureVisible(find.text('Lập bàn'));
    await tester.tap(find.text('Lập bàn'));
    await tester.pumpAndSettle();

    expect(daNhan, isNotNull);
    expect(daNhan!.thoiDiem, DateTime(2026, 12, 11, 16, 51));
    expect(daNhan!.nhomViec, 'Tài chính');
    expect(daNhan!.moTaViec, 'Có nên đổi việc không?');
    // Đã sang trang bàn.
    expect(find.text('Bàn Kỳ Môn'), findsOneWidget);
  });

  testWidgets('không truyền callback thì dùng engine thật qua controller',
      (tester) async {
    // Không có onLapBan: nút Lập bàn chạy KyMonEngine.lap qua
    // kyMonControllerProvider (tự lưu lịch sử) rồi sang trang bàn.
    final router = GoRouter(
      initialLocation: '/kymon',
      routes: [
        GoRoute(
          path: '/kymon',
          builder: (_, _) =>
              KymonHomePage(ngayGioBanDau: DateTime(2026, 12, 11, 16, 51)),
        ),
        GoRoute(
          path: '/kymon/ban',
          builder: (_, state) => BanPage(
            ban: state.extra is KyMonBan ? state.extra as KyMonBan : null,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [lichSuOverride(db)],
        child:
            MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lập bàn'));
    await tester.tap(find.text('Lập bàn'));
    await tester.pumpAndSettle();

    // Sang trang bàn thật, không còn báo "engine chưa sẵn sàng".
    expect(find.text('Bàn Kỳ Môn'), findsOneWidget);
    expect(find.textContaining('Engine lập bàn chưa sẵn sàng'), findsNothing);
    // Bàn B7 thật: Đại Tuyết, Âm độn 1 cục.
    // Tiết khí hiện 2 nơi sau làn B: khối thông tin bàn + dải phiếu
    // đầu bàn (cùng mẫu ban_page_test đã ghi findsWidgets).
    expect(find.textContaining('Đại Tuyết'), findsNWidgets(2));
    expect(find.text('Âm độn 1 cục · Hạ Nguyên'), findsOneWidget);
    // Controller đã lưu 1 bản ghi lịch sử.
    expect((await db.getAll(phanLoai: 'kymon')).length, 1);
  });

  testWidgets('nút Cách lập bàn này mở hộp thoại khẩu kính', (tester) async {
    await tester.pumpWidget(wrap(const KymonHomePage()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Cách lập bàn này'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cách lập bàn này'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Phương pháp: Chuyển Bàn – Sách Bổ.'),
        findsOneWidget);
    expect(find.textContaining('Đổi ngày lúc 23:00'), findsOneWidget);
  });
}
