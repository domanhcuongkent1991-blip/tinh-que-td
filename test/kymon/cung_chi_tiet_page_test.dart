import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter/services.dart' show rootBundle;

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/data/kymon_dien_giai_repository.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/cung_chi_tiet_page.dart';

import 'kymon_test_fixture.dart';

/// Bottom sheet chi tiết cung (§4.3): tiêu đề, bảng 4 tầng, dấu hiệu,
/// ngũ hành, diễn giải từng thành phần (nối 12/12/2026) — không chấm
/// điểm theo mùa.
void main() {
  late BanB7Mau mau;
  late KyMonDienGiai dienGiai;

  setUpAll(() async {
    mau = taiBanB7();
    // Nạp sẵn asset diễn giải (async thật) rồi override provider:
    // trong testWidgets (fake async) rootBundle không tự hoàn tất,
    // vòng quay "Đang nạp diễn giải…" sẽ làm pumpAndSettle treo.
    dienGiai = KyMonDienGiai.fromJson(
      await rootBundle.loadString('assets/data/kymon/dien_giai.json'),
    );
  });

  /// Host có nút mở sheet để test bottom sheet qua showModalBottomSheet.
  /// Bọc ProviderScope vì sheet đọc diễn giải qua
  /// kyMonDienGiaiProvider. [textScale] mô phỏng cỡ chữ hệ thống.
  Widget host(
    CungKyMon cung, {
    String? nhomViec,
    String? moTaViec,
    double textScale = 1,
  }) => ProviderScope(
    overrides: [kyMonDienGiaiProvider.overrideWith((ref) async => dienGiai)],
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showCungChiTietSheet(
                context,
                cung,
                nhomViec: nhomViec,
                moTaViec: moTaViec,
              ),
              child: const Text('Mở chi tiết'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> moSheet(
    WidgetTester tester,
    CungKyMon cung, {
    String? nhomViec,
    String? moTaViec,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      host(cung, nhomViec: nhomViec, moTaViec: moTaViec, textScale: textScale),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở chi tiết'));
    await tester.pumpAndSettle();
  }

  testWidgets('tiêu đề đủ tên cung + quẻ + phương + hành + số', (tester) async {
    await moSheet(tester, mau.ban.cungTheoSo(9)!);
    expect(find.text('Ly 9 · ☲ · Nam · Hỏa'), findsOneWidget);
  });

  testWidgets('bảng 4 tầng đủ thần / môn / tinh / can thiên / can địa', (
    tester,
  ) async {
    await moSheet(tester, mau.ban.cungTheoSo(9)!);
    // Ly 9 (B7): Lục Hợp · Khai Môn · Ất · Thiên Nhuế · Kỷ · Thiên Anh · Cảnh.
    expect(find.text('Lục Hợp'), findsOneWidget);
    expect(find.text('Khai Môn'), findsOneWidget);
    expect(find.text('Ất'), findsOneWidget);
    expect(find.text('Thiên Nhuế'), findsOneWidget);
    expect(find.text('Kỷ'), findsOneWidget);
    expect(find.text('Thiên Anh'), findsOneWidget);
    expect(find.text('Cảnh Môn'), findsOneWidget);
    // Dòng "Cầm Quý" — Ly 9 nhận gửi can giữa.
    expect(find.text('Cầm Quý'), findsOneWidget);
  });

  testWidgets('dấu hiệu trong cung hiện dạng chip', (tester) async {
    // Càn 6 mang dấu trực phù (phiếu đầu B7).
    await moSheet(tester, mau.ban.cungTheoSo(6)!);
    expect(find.text('Trực phù'), findsOneWidget);
  });

  testWidgets('cung không dấu hiệu thì ghi rõ không có', (tester) async {
    await moSheet(tester, mau.ban.cungTheoSo(3)!);
    expect(find.text('Không có dấu hiệu đặc biệt.'), findsOneWidget);
  });

  testWidgets('ngũ hành + quan hệ can, không chấm điểm theo mùa', (
    tester,
  ) async {
    await moSheet(tester, mau.ban.cungTheoSo(9)!);
    expect(find.text('Hành của cung'), findsOneWidget);
    expect(find.text('Hành can thiên'), findsOneWidget);
    expect(find.text('Hành can địa'), findsOneWidget);
    // Ly 9: can thiên Ất (Mộc) khắc can địa Kỷ (Thổ).
    expect(find.text('Can thiên khắc can địa'), findsOneWidget);
    // Đợt 1 không chấm điểm theo mùa — không xuất hiện chữ này.
    expect(find.textContaining('Vượng'), findsNothing);
    expect(find.textContaining('Suy'), findsNothing);
  });

  testWidgets('trung cung chỉ ghi can địa bàn, không bảng tầng', (
    tester,
  ) async {
    await moSheet(tester, mau.ban.cungTheoSo(5)!);
    expect(find.text('Trung cung 5 · Thổ'), findsOneWidget);
    expect(
      find.textContaining('Trung cung chỉ có can địa bàn Quý'),
      findsOneWidget,
    );
    expect(find.text('Bát thần'), findsNothing);
  });

  testWidgets('có việc hỏi thì có nút xem theo việc, không thì không', (
    tester,
  ) async {
    await moSheet(
      tester,
      mau.ban.cungTheoSo(9)!,
      nhomViec: 'Tài chính',
      moTaViec: 'Có nên đổi việc không?',
    );
    expect(find.text('Xem cung này theo việc đã chọn'), findsOneWidget);

    await tester.ensureVisible(find.text('Xem cung này theo việc đã chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem cung này theo việc đã chọn'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nhóm việc: Tài chính'), findsOneWidget);
  });

  testWidgets('diễn giải thần/môn/tinh/can của cung hiện trong sheet', (
    tester,
  ) async {
    // Ly 9 (B7): Lục Hợp · Khai Môn · Thiên Nhuế · Ất (thiên) ·
    // Kỷ (địa) · Cầm Quý (Thiên Cầm gửi tới).
    await moSheet(tester, mau.ban.cungTheoSo(9)!);
    expect(
      find.text('Diễn giải từng thành phần (tự viết — tham khảo)'),
      findsOneWidget,
    );
    for (final nhan in [
      'Bát thần — Lục Hợp',
      'Bát môn — Khai Môn',
      'Cửu tinh — Thiên Nhuế',
      'Cửu tinh — Thiên Cầm (gửi tới cung này)',
      'Thiên can — Ất',
      'Can địa bàn — Kỷ',
      'Can giữa gửi tới — Cầm Quý',
    ]) {
      expect(find.text(nhan), findsOneWidget, reason: nhan);
    }
    // Nội dung nguyên văn từ asset (không sửa chữ ở tầng UI).
    expect(find.textContaining('Lục Hợp chủ hòa hợp'), findsOneWidget);
    expect(
      find.textContaining('Khai Môn là một trong tam cát môn'),
      findsOneWidget,
    );
    // Câu chờ duyệt cũ đã gỡ.
    expect(
      find.textContaining('sẽ bổ sung sau khi dữ liệu được duyệt'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('thuật ngữ + Giáp ẩn mở được ở cuối sheet', (tester) async {
    await moSheet(tester, mau.ban.cungTheoSo(9)!);
    final tile = find.textContaining('Thuật ngữ & can Giáp ẩn');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    for (final nhan in [
      'Thuật ngữ — Cục',
      'Thuật ngữ — Nguyên',
      'Thuật ngữ — Trực phù',
      'Thuật ngữ — Trực sử',
      'Thuật ngữ — Không vong',
      'Thiên can — Giáp (ẩn)',
    ]) {
      expect(find.text(nhan), findsOneWidget, reason: nhan);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('cỡ chữ 1.3 + màn 320dp: diễn giải không cắt/tràn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await moSheet(tester, mau.ban.cungTheoSo(9)!, textScale: 1.3);
    expect(find.text('Bát thần — Lục Hợp'), findsOneWidget);
    // Cuộn hết sheet vẫn không lỗi tràn.
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -1200),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Thuật ngữ & can Giáp ẩn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('không có việc hỏi thì không có nút xem theo việc', (
    tester,
  ) async {
    await moSheet(tester, mau.ban.cungTheoSo(9)!);
    expect(find.text('Xem cung này theo việc đã chọn'), findsNothing);
  });
}
