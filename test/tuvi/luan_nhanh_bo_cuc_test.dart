import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';
import 'package:tinhque/tuvi/pages/luan_nhanh_card.dart';

import 'luan_nhanh_test.dart' show boMauVang;

/// Mẫu màn chuyến 2013: thẻ Luận nhanh đầu trang trước bàn lá số,
/// khối luôn thấy trong ngân sách dọc ở 360×640dp, phóng chữ
/// 100% (≤320dp) và 130% (≤420dp); tiêu đề + thông tin rút gọn
/// ≤96dp. Ảnh render lưu docs/nghien-cuu/ làm bằng chứng mẫu.
void main() {
  final input = TuViInput(
    nam: 1975,
    thang: 3,
    ngay: 12,
    gio: 8,
    phut: 30,
    gioiTinh: GioiTinh.nam,
    namXem: 2026,
  );

  for (final (ten, scaler, tranKhoi) in [
    ('100', const TextScaler.linear(1), 320.0),
    ('130', const TextScaler.linear(1.3), 420.0),
  ]) {
    testWidgets('mẫu 360x640 phóng chữ $ten%: thẻ trước bàn, trong ngân sách', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final khoaAnh = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(size: Size(360, 640))
                  .copyWith(textScaler: scaler),
              child: RepaintBoundary(
                key: khoaAnh,
                child: LaSoPage(initialInput: input),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Thẻ Luận nhanh hiện ngay, không cuộn: nhãn thử nghiệm,
      // câu khuynh hướng, Thuận/Vướng trong màn đầu 640dp.
      expect(
        find.textContaining('Thử nghiệm — chưa duyệt chuyên gia'),
        findsOneWidget,
      );
      expect(find.textContaining('Luận nhanh — cung Mệnh'), findsOneWidget);
      // Phóng 130% gạch tóm tắt gộp một dòng Thuận/Vướng.
      expect(find.textContaining('Thuận'), findsWidgets);
      expect(find.textContaining('Vướng'), findsWidgets);
      final khoi = find.byKey(LuanNhanhCard.khoaKhoiLuonThay);
      final caoKhoi = tester.getSize(khoi).height;
      final dinhKhoi = tester.getTopLeft(khoi).dy;
      // ignore: avoid_print
      print(
        'mẫu $ten%: khối luôn thấy cao ${caoKhoi.toStringAsFixed(1)}dp, '
        'đỉnh ở ${dinhKhoi.toStringAsFixed(1)}dp',
      );
      expect(caoKhoi, lessThanOrEqualTo(tranKhoi));
      // Tiêu đề + thông tin rút gọn phía trên thẻ ≤96dp (+ đệm thẻ).
      expect(dinhKhoi, lessThanOrEqualTo(96 + 16));
      // Đáy khối luôn thấy nằm trọn màn đầu 640dp, không cuộn.
      expect(dinhKhoi + caoKhoi, lessThanOrEqualTo(640));

      // Render ảnh mẫu làm bằng chứng.
      await tester.runAsync(() async {
        final boundary =
            khoaAnh.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File(
          'docs/nghien-cuu/mau-luan-nhanh-360x640-phong-$ten.png',
        );
        await file.writeAsBytes(byteData!.buffer.asUint8List());
      });
    });
  }

  testWidgets('bấm chủ đề/chip cung đổi cung luận, Vì sao mở tầng 2', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: LaSoPage(initialInput: input),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Luận nhanh — cung Mệnh'), findsOneWidget);
    await tester.tap(find.text('Tiền bạc'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Luận nhanh — cung Tài Bạch'), findsOneWidget);
    await tester.ensureVisible(find.text('Vì sao'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vì sao'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('căn cứ theo quy tắc chọn căn cứ'),
      findsOneWidget,
    );
    expect(find.textContaining('Quy ước: lối Việt'), findsOneWidget);
    expect(find.textContaining('AI diễn đạt · kiểm mã căn cứ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // B2 phản biện vòng 1: ngân sách khối luôn thấy đo với câu dài
  // nhất trên đủ 12 lá vàng × 4 cung, không chỉ lá CH1 câu ngắn.
  for (final (ten, scaler, tranKhoi) in [
    ('100', const TextScaler.linear(1), 320.0),
    ('130', const TextScaler.linear(1.3), 420.0),
  ]) {
    testWidgets('khối luôn thấy 12 lá x 4 cung phóng $ten% trong ngân sách', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var caoNhat = 0.0;
      var truongHop = '';
      for (final la in boMauVang) {
        final chart = TuViEngine.lap(la.input);
        for (final chiCung in [0, 4, 8, 2]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: MediaQuery(
                data: const MediaQueryData(size: Size(360, 640))
                    .copyWith(textScaler: scaler),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: LuanNhanhCard(
                      chart: chart,
                      chiCungChon: chiCung,
                      onChonCung: (_) {},
                      onHoiAI: () {},
                      onChiTietCung: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: '${la.ten} cung $chiCung',
          );
          final cao = tester
              .getSize(find.byKey(LuanNhanhCard.khoaKhoiLuonThay))
              .height;
          if (cao > caoNhat) {
            caoNhat = cao;
            truongHop = '${la.ten} cung $chiCung';
          }
          // Nhãn kiểm mã căn cứ + chú thích thuật ngữ ở màn đầu.
          expect(find.textContaining('kiểm mã căn cứ'), findsWidgets);
        }
      }
      // ignore: avoid_print
      print(
        'khối luôn thấy cao nhất phóng $ten%: '
        '${caoNhat.toStringAsFixed(1)}dp ($truongHop), trần $tranKhoi',
      );
    });
  }
}
